//
//  OnboardingView.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//


import SwiftUI

struct OnboardingView: View {
    
    // Состояние для отслеживания текущей страницы
    @Environment(\.dismiss) var dismiss
    @State private var selectedTab: Int = 0
    
    // Коллекция страниц онбординга
    private let onboardingSteps = [
        OnboardingStep(
            imageName: "onboarding_icon_choose",
            title: "Choose Your Training",
            description: "Select a workout like gym, running, or boxing to get a ready-made list of essential items."
        ),
        OnboardingStep(
            imageName: "onboarding_icon_pack",
            title: "Pack Your Bag",
            description: "Follow the checklist to pack your bag. Add or remove items to create your perfect set."
        ),
        OnboardingStep(
            imageName: "onboarding_icon_ready",
            title: "Never Forget a Thing",
            description: "With your bag packed and ready, you can focus on your training. Let's start!"
        )
    ]
    
    // Состояние для интерактивного последнего шага
    @State private var packedItems: Set<Int> = []
    
    // Обработчик для закрытия онбординга
    
    
    var body: some View {
        ZStack {
            Color("appBackground").ignoresSafeArea()
            
            // Фоновый градиент, который меняется в зависимости от шага
            RadialGradient(
                gradient: Gradient(colors: [Color("glowYellow").opacity(0.3), .clear]),
                center: selectedTab == 0 ? .topLeading : (selectedTab == 1 ? .top : .topTrailing),
                startRadius: 20,
                endRadius: 450
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.8), value: selectedTab)
            
            VStack {
                // Основной контент страниц
                TabView(selection: $selectedTab) {
                    
                    // Шаг 1: Обычный информационный
                    OnboardingPageView(step: onboardingSteps[0]).tag(0)
                    
                    // Шаг 2: Обычный информационный
                    OnboardingPageView(step: onboardingSteps[1]).tag(1)
                    
                    // Шаг 3: Интерактивный
                    InteractiveOnboardingStepView(
                        step: onboardingSteps[2],
                        packedItems: $packedItems
                    ).tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never)) // Скрываем стандартные точки
                
                // Кастомный индикатор страниц
                HStack(spacing: 12) {
                    ForEach(0..<onboardingSteps.count, id: \.self) { index in
                        Capsule()
                            .fill(selectedTab == index ? Color("glowYellow") : .gray.opacity(0.5))
                            .frame(width: selectedTab == index ? 30 : 10, height: 10)
                    }
                }
                .padding(.bottom, 20)
                .animation(.easeInOut, value: selectedTab)
                
                // Кнопка "Далее" / "Начать"
                Button(action: handleNextButton) {
                    Text(selectedTab == onboardingSteps.count - 1 ? "Get Started" : "Next")
                        .font(.headline.weight(.bold))
                        .foregroundColor(Color("appBackground"))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color("glowYellow"))
                        .cornerRadius(15)
                        .padding(.horizontal, 20)
                }
                .padding(.bottom, 40)
            }
        }
    }
    
    private func handleNextButton() {
        if selectedTab < onboardingSteps.count - 1 {
            withAnimation {
                selectedTab += 1
            }
        } else {
            // Завершение онбординга
            dismiss()
        }
    }
}

// Модель для данных одного шага
struct OnboardingStep {
    let imageName: String
    let title: String
    let description: String
}

// MARK: - Preview
struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}

import SwiftUI

struct OnboardingPageView: View {
    let step: OnboardingStep
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(step.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 250, height: 250)
                .shadow(color: Color("glowYellow").opacity(0.3), radius: 20)
            
            VStack(spacing: 15) {
                Text(step.title)
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                
                Text(step.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .frame(height: 100)
            }
            
            Spacer()
            Spacer() // Два Spacer'а для смещения контента вверх
        }
    }
}


struct InteractiveOnboardingStepView: View {
    
    let step: OnboardingStep
    @Binding var packedItems: Set<Int>
    
    private let sampleItems = [
        (name: "Uniform", icon: "item_sport_uniform"),
        (name: "Towel", icon: "item_towel"),
        (name: "Bottle", icon: "item_water_bottle"),
        (name: "Headphones", icon: "item_headphones")
    ]
    
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        VStack(spacing: 20) {
            
            VStack(spacing: 0) {
                Text(step.title)
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .frame(height: 100)
                
                Text(step.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .frame(height: 60)
            }
            .padding(.horizontal, 30)
            .padding(.top, 40)
            
            Text("Tap to pack your first bag!")
                .font(.headline)
                .foregroundColor(Color("glowYellow"))
            
            // Интерактивная сетка
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(0..<sampleItems.count, id: \.self) { index in
                    let item = sampleItems[index]
                    let isPacked = packedItems.contains(index)
                    
                    VStack {
                        Image(item.icon)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                        Text(item.name)
                            .font(.caption.bold())
                            .foregroundColor(.white)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .background(Color("itemCardBackground"))
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(isPacked ? Color.yellow : Color.clear, lineWidth: 1)
                    )
                    .scaleEffect(isPacked ? 1.05 : 1.0)
                    .onTapGesture {
                        withAnimation(.spring()) {
                            if isPacked {
                                packedItems.remove(index)
                            } else {
                                packedItems.insert(index)
                            }
                        }
                        print(packedItems.count)
                    }
                }
            }
            .padding(20)
            .overlay {
                if packedItems.count == 4 {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .foregroundStyle(Color.cardBackground)
                            .padding(10)
                        
                        VStack {
                            Image("icon_sportbag")
                                .resizable()
                                .frame(width: 100, height: 100)
                            
                            Text("Your bag is packed!")
                                .foregroundStyle(.white)
                                .bold()
                                .padding(.top)
                            
                        }
                    }
                }
            }
            
            Spacer()
        }
    }
}

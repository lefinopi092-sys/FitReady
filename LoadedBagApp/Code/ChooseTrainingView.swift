//
//  ChooseTrainingView.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import Foundation
import SwiftUI

struct ChooseTrainingView: View {
    
    @StateObject private var viewModel = ChooseTrainingViewModel()
    @Environment(\.dismiss) private var dismiss // Для кнопки "назад"
    
    var body: some View {
        ZStack {
            // MARK: - Background
            Color("appBackground").ignoresSafeArea()
            
            RadialGradient(
                gradient: Gradient(colors: [Color.yellow.opacity(0.3), Color.clear]),
                center: .bottom,
                startRadius: 50,
                endRadius: 500
            )
            .ignoresSafeArea()
            
            // MARK: - Main Content
            VStack(spacing: 20) {
                topNavBar
                
                trainingList
                
                Spacer()
            }
            .padding(.horizontal, 20)
        }
        // Скрываем стандартную навигационную панель, т.к. у нас своя
        .toolbar(.hidden, for: .navigationBar)
    }
    
    // MARK: - UI Components
    
    private var topNavBar: some View {
        HStack {
            Button(action: {
                dismiss() // Действие для кнопки "назад"
            }) {
                Image(systemName: "arrow.left")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text("Choose training")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            // Эффект свечения для текста
                .shadow(color: Color("glowYellow").opacity(0.5), radius: 10)
            
            Spacer()
            
            // Пустой элемент для выравнивания заголовка по центру
            Circle().frame(width: 44, height: 44).opacity(0)
        }
        .padding(.top, 10)
    }
    
    private var trainingList: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(viewModel.trainingOptions) { option in
                    // ЗАМЕНЯЕМ BUTTON НА NAVIGATIONLINK
                    NavigationLink(destination: TrainingBagView(trainingOption: option)) {
                        TrainingRow(iconName: option.iconName, title: option.title)
                    }
                }
            }
        }
    }
}

// MARK: - Reusable Training Row

struct TrainingRow: View {
    let iconName: String
    let title: String
    
    var body: some View {
        HStack(spacing: 20) {
            Image(iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
            
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.headline)
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 15)
        .background(Color("cardBackground"))
        .cornerRadius(20)
    }
}

// MARK: - Preview

struct ChooseTrainingView_Previews: PreviewProvider {
    static var previews: some View {
        // Для превью можно обернуть в NavigationStack, чтобы видеть, как это будет в приложении
        NavigationStack {
            ChooseTrainingView()
        }
    }
}

//
//  HomeView.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//




import SwiftUI

extension View {
    func size() -> CGSize {
        guard let window = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return .zero
        }
        return window.screen.bounds.size
    }
}



struct MainView: View {
    
    @State private var isOnboardingShown = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // MARK: - Background
                Color("appBackground").ignoresSafeArea()
                
                RadialGradient(
                    gradient: Gradient(colors: [Color("appBackground"), Color("appBackground")]),
                    center: .top,
                    startRadius: 20,
                    endRadius: 400
                )
                .ignoresSafeArea()
                
                
                Circle()
                    .foregroundStyle(.yellow)
                    .blur(radius: 50)
                    .opacity(0.6)
                    .offset(y: -170)
                    .frame(width: size().width, height: 300)
                
                // MARK: - Main Content
                VStack(spacing: 24) {
                    logo
                    
                    mainCard
                    
                    secondaryButtons
                    
                    Spacer() // Выталкивает кнопку настроек вниз
                    
                    
                    settingsButton
                        .padding(.bottom, 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 20)
            }
        }
        .onAppear {
            if !UserDefaults.standard.bool(forKey: "onb") {
                isOnboardingShown.toggle()
                UserDefaults.standard.set(true, forKey: "onb")
            }
        }
        .fullScreenCover(isPresented: $isOnboardingShown) {
            OnboardingView()
        }
    }
    
    // MARK: - UI Components
    
    private var logo: some View {
        Text("Welcome!")
            .foregroundStyle(.white)
            .font(.system(size: 44, weight: .black, design: .default))
        
    }
    
    private var mainCard: some View {
        // ЗАМЕНЯЕМ BUTTON НА NAVIGATIONLINK
        NavigationLink(destination: CurrentBagView()) {
            VStack(spacing: 16) {
                Image("icon_sportbag")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 150)
                
                Text("Your Sportbag")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(Color("cardBackground"))
            .cornerRadius(20)
        }
    }
    
    private var secondaryButtons: some View {
        HStack(spacing: 16) {
            NavigationLink(destination: SavedBagsView()) {
                        MenuCardButton(iconName: "icon_star", text: "Saved Bags", action: {})
                    }
            
            NavigationLink(destination: ChooseTrainingView()) {
                MenuCardButton(
                    iconName: "icon_dumbbell",
                    text: "Choose Training",
                    action: {} // action теперь пустой, т.к. навигация обрабатывается NavigationLink
                )
            }
        }
    }
    
    private var settingsButton: some View {
        NavigationLink(destination: SettingsView()) {
               HStack(spacing: 12) {
                   Image("icon_settings_gear")
                       .resizable()
                       .scaledToFit()
                       .frame(width: 28, height: 28)
                   
                   Text("Settings")
                       .font(.system(size: 18, weight: .semibold))
                       .foregroundColor(.white)
               }
               .frame(maxWidth: .infinity, alignment: .leading)
               .padding()
               .background(Color("settingsBackground"))
               .cornerRadius(15)
           }
    }
}

// MARK: - Reusable Menu Card Button

struct MenuCardButton: View {
    let iconName: String
    let text: String
    let action: () -> Void
    
    var body: some View {
        
        ZStack {
            // Эффект свечения
            Color.yellow
                .blur(radius: 20)
                .opacity(0.6)
                .offset(y: -10)
                .frame(width: 50, height: 50)
            
            VStack(spacing: 12) {
                Image(iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                
                Text(text)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .frame(height: 150)
        .frame(maxWidth: .infinity)
        .background(Color("cardBackground"))
        .cornerRadius(20)
        
    }
}


// MARK: - Preview

struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
    }
}

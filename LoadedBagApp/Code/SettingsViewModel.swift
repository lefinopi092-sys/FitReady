//
//  SettingsView.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import SwiftUI
import StoreKit // Для Rate App

@MainActor
class SettingsViewModel: ObservableObject {
    
    @Published var isShowingDeleteAlert = false
    
    /// Запрашивает у пользователя оценку приложения (появится системный поп-ап).
    func rateApp() {
        if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            SKStoreReviewController.requestReview(in: scene)
        }
    }
    
    /// Показывает системный экран "Поделиться".
    func shareApp() {
        // Замените URL на реальную ссылку на ваше приложение в App Store, когда оно будет опубликовано
        let appURL = URL(string: "https://apps.apple.com/app/idYOUR_APP_ID")!
        let textToShare = "Check out Melbetter - the best app to pack your sport bag!"
        
        let activityViewController = UIActivityViewController(activityItems: [textToShare, appURL], applicationActivities: nil)
        
        // Находим текущее окно, чтобы показать на нем UIActivityViewController
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else { return }
        
        // Для iPad нужно указать anchor
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceView = rootViewController.view
            popover.sourceRect = CGRect(x: rootViewController.view.bounds.midX, y: rootViewController.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        rootViewController.present(activityViewController, animated: true, completion: nil)
    }
    
    /// Удаляет все данные из Realm.
    func deleteAllData() {
        RealmManager.shared.deleteAllData()
        // Здесь можно добавить логику для уведомления других частей приложения,
        // что данные удалены, если это необходимо.
    }
}

import SwiftUI

struct SettingsView: View {
    
    @StateObject private var viewModel = SettingsViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var isOnboardingShown = false

    var body: some View {
        ZStack {
            Color("appBackground").ignoresSafeArea()
            
            VStack(spacing: 20) {
                topNavBar
                
                VStack(spacing: 16) {
                    SettingsButton(iconName: "star.fill", title: "Rate App", action: viewModel.rateApp)
                    SettingsButton(iconName: "square.and.arrow.up.fill", title: "Share App", action: viewModel.shareApp)
                    
                    // Кнопка "How To Use" пока без действия
                    NavigationLink(destination: Text("How To Use Screen (Placeholder)")) {
                        SettingsButton(iconName: "book.fill", title: "How To Use", action: {
                            isOnboardingShown.toggle()
                        })
                    }
                    
                    // Кнопка удаления данных
                    SettingsButton(iconName: "trash.fill", title: "Delete All Data", isDestructive: true) {
                        viewModel.isShowingDeleteAlert = true
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .alert("Are you sure?", isPresented: $viewModel.isShowingDeleteAlert) {
            Button("Delete", role: .destructive) {
                viewModel.deleteAllData()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all your saved bags. This action cannot be undone.")
        }
        .fullScreenCover(isPresented: $isOnboardingShown) {
            OnboardingView()
        }
    }
    
    // MARK: - UI Components
    
    private var topNavBar: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "arrow.left")
                    .font(.title2).foregroundColor(.white)
                    .padding(10).background(Color.white.opacity(0.1)).clipShape(Circle())
            }
            Spacer()
            Text("Settings").font(.title2.bold()).foregroundColor(.white)
            Spacer()
            Circle().frame(width: 44, height: 44).opacity(0)
        }
        .padding(.top, 10).padding(.horizontal, 20).padding(.bottom, 20)
    }
}

// MARK: - Reusable Settings Button
struct SettingsButton: View {
    let iconName: String
    let title: String
    var isDestructive: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: iconName)
                    .font(.title2)
                    .foregroundColor(isDestructive ? .red : Color("glowYellow"))
                    .frame(width: 30)
                
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding()
            .background(Color("cardBackground"))
            .cornerRadius(15)
        }
    }
}


// MARK: - Preview
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        // Для превью можно обернуть в NavigationStack
        NavigationStack {
            SettingsView()
        }
    }
}

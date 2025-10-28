//
//  SavedBagsView.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import SwiftUI
import RealmSwift

struct SavedBagsView: View {
    @StateObject private var viewModel = SavedBagsViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color("appBackground").ignoresSafeArea()
            
            RadialGradient(
                gradient: Gradient(colors: [Color("glowYellow").opacity(0.3), .clear]),
                center: .bottom, startRadius: 50, endRadius: 500
            ).ignoresSafeArea()
            
            VStack(spacing: 0) {
                topNavBar
                
                if viewModel.savedBags.isEmpty {
                    noBagsInfoView
                } else {
                    bagsList
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
    
    private var topNavBar: some View {
        // ... (скопируйте topNavBar из ChooseTrainingView и измените заголовок) ...
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "arrow.left")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            Spacer()
            Text("Saved bags").font(.title2.bold()).foregroundColor(.white)
            Spacer()
            Circle().frame(width: 44, height: 44).opacity(0)
        }
        .padding(.top, 10).padding(.horizontal, 20).padding(.bottom, 20)
    }
    
    private var bagsList: some View {
            List {
                ForEach(viewModel.savedBags) { bag in
                    // ИЗМЕНЕНИЕ: Переходим на новый экран EditBagView
                    NavigationLink(destination: EditBagView(bagToEdit: bag)) {
                        SavedBagRowView(bag: bag)
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .padding(.vertical, 8)
                }
                .onDelete(perform: viewModel.deleteBag)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }

    
    private var noBagsInfoView: some View {
        VStack {
            Spacer()
            Text("No saved bags yet.")
                .font(.title2)
                .foregroundColor(.gray)
            Text("Create a new bag from the 'Choose Training' screen.")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
        }
    }
}

// Переиспользуемая ячейка для списка
struct SavedBagRowView: View {
    @ObservedRealmObject var bag: SportBagObject
    
    var body: some View {
        HStack(spacing: 15) {
            Image(bag.trainingType.iconName) // Используем иконку по типу тренировки
                .resizable().scaledToFit().frame(width: 45, height: 45)
                .padding(10)
                .background(Color.black.opacity(0.2))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(bag.isMainBag ? Color.blue : Color.clear, lineWidth: 2) // Синяя рамка, как на макете
                )

            Text(bag.name)
                .font(.headline.bold())
                .foregroundColor(.white)
            
            Spacer()
            
            Text("\(bag.items.count)x")
                .font(.headline.bold())
                .foregroundColor(Color("glowYellow"))
        }
        .padding()
        .background(Color("cardBackground"))
        .cornerRadius(20)
    }
}

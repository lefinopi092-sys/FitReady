//
//  CurrentBagView.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import RealmSwift
import SwiftUI

struct CurrentBagView: View {
    
    @StateObject private var viewModel = CurrentBagViewModel()
    @Environment(\.dismiss) private var dismiss
    
    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ZStack {
            // Основной контент
            ZStack {
                Color("appBackground").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    topNavBar
                    
                    if let bag = viewModel.mainBag, !bag.items.isEmpty {
                        itemListGrid(for: bag)
                    } else {
                        noBagView
                    }
                }
            }
            .blur(radius: viewModel.isShowingCongratsPopup ? 10 : 0)

            // Поздравительный попап
            if viewModel.isShowingCongratsPopup {
                Color.black.opacity(0.6).ignoresSafeArea()
                CongratsPopupView(
                    quote: viewModel.randomQuote,
                    onDismiss: {
                        dismiss()
                    }
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.easeInOut, value: viewModel.isShowingCongratsPopup)
        .navigationBarHidden(true)
    }
    
    // MARK: - UI Components
    
    private var topNavBar: some View {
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
            Text(viewModel.mainBag?.name ?? "My Bag")
                .font(.title2.weight(.bold))
                .foregroundColor(.white)
                .shadow(color: Color("glowYellow").opacity(0.5), radius: 10)
            Spacer()
            Circle().frame(width: 44, height: 44).opacity(0)
        }
        .padding(.top, 10).padding(.horizontal, 20).padding(.bottom, 20)
    }
    
    private func itemListGrid(for bag: SportBagObject) -> some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(bag.items) { item in
                    PackedItemCardView(item: item)
                        .onTapGesture {
                            viewModel.togglePackedState(for: item)
                        }
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    private var noBagView: some View {
        VStack {
            Spacer()
            Text("No main bag selected")
                .font(.title2)
                .foregroundColor(.gray)
            Text("Go to 'Saved Bags' and choose one.")
                .font(.body)
                .foregroundColor(.gray)
            Spacer()
        }
    }
}

// MARK: - Reusable Packed Item Card View
struct PackedItemCardView: View {
    // @ObservedRealmObject позволяет View автоматически обновляться при изменении объекта
    @ObservedRealmObject var item: ItemObject
    
    var body: some View {
        VStack {
            Text(item.name)
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
                .frame(height: 40)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            if let imageData = item.customImageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable().scaledToFit().frame(width: 80, height: 80)
            } else if let iconName = item.iconName {
                Image(iconName)
                    .resizable().scaledToFit().frame(width: 80, height: 80)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity).frame(height: 180)
        .padding(10)
        .background(Color("itemCardBackground"))
        .cornerRadius(20)
        // Обводка для выделения
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(item.isPacked ? Color("glowYellow") : Color.clear, lineWidth: 3)
        )
        .animation(.easeInOut(duration: 0.2), value: item.isPacked)
    }
}

// MARK: - Reusable Congrats Popup
struct CongratsPopupView: View {
    let quote: String
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 25) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(Color("glowYellow"))
            
            Text("Bag is packed!")
                .font(.title.bold())
                .foregroundColor(.white)
            
            Text(quote)
                .font(.headline)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .italic()
            
            Button(action: onDismiss) {
                Text("Let's Go Train!")
                    .fontWeight(.bold)
                    .foregroundColor(Color("appBackground"))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("glowYellow"))
                    .cornerRadius(15)
            }
        }
        .padding(30)
        .background(Color("cardBackground"))
        .cornerRadius(25)
        .shadow(color: .black.opacity(0.4), radius: 20)
        .padding(.horizontal, 20)
    }
}

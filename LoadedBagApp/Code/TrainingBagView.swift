//
//  TrainingBagView.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import Foundation
import SwiftUI
import PhotosUI // Импортируем для PhotosPicker

struct TrainingBagView: View {
    
    @StateObject private var viewModel: TrainingBagViewModel
    @Environment(\.dismiss) private var dismiss
    
    // Определяем колонки для сетки
    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    init(trainingOption: TrainingOption) {
        // Инициализируем ViewModel с выбранной опцией
        _viewModel = StateObject(wrappedValue: TrainingBagViewModel(trainingOption: trainingOption))
    }
    
    var body: some View {
        ZStack {
            // Наш старый ZStack с контентом и кнопками
            ZStack(alignment: .bottom) {
                Color("appBackground").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    topNavBar
                    itemListGrid
                }
                
                if !viewModel.isEditMode {
                    bottomControls
                }
            }
            .blur(radius: viewModel.isShowingSavePopup ? 10 : 0) // Размываем фон, когда попап активен
            
            // ОВЕРЛЕЙ С ПОПАПОМ
            if viewModel.isShowingSavePopup {
                // Затемняющий фон
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.isShowingSavePopup = false // Скрывать по тапу на фон
                    }
                
                // Сам попап
                SaveBagPopupView(
                    bagName: $viewModel.saveBagName,
                    isMainBag: $viewModel.isNewBagMain,
                    onSave: {
                        viewModel.saveBag()
                        dismiss() // Закрываем экран после сохранения
                    },
                    onCancel: {
                        viewModel.isShowingSavePopup = false
                    }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut, value: viewModel.isShowingSavePopup) // Анимируем появление/исчезновение
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $viewModel.isShowingAddItemPopup) {
            AddItemPopupView(viewModel: viewModel)
        }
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
            
            Text(viewModel.bagName)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Spacer()
            
            // ИЗМЕНЕНИЕ: Заменяем пустой Circle на кнопку
            Button(viewModel.isEditMode ? "Done" : "Edit") {
                viewModel.toggleEditMode()
            }
            .font(.headline)
            .foregroundColor(Color("glowYellow"))
            .frame(width: 50) // Задаем фрейм для выравнивания
        }
        .padding(.top, 10)
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }
    
    private var itemListGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                // ИЗМЕНЕНИЕ: Передаем новые параметры в ItemCardView
                ForEach(viewModel.items) { item in
                    ItemCardView(
                        item: item,
                        isEditMode: viewModel.isEditMode,
                        deleteAction: {
                            viewModel.deleteItem(itemToDelete: item)
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 150)
            // Добавляем анимацию для плавного появления/исчезновения кнопок
            .animation(.easeInOut, value: viewModel.isEditMode)
        }
    }
    
    private var bottomControls: some View {
        ZStack(alignment: .bottom) {
            // Градиент для плавного перехода
            LinearGradient(
                colors: [.clear, Color("appBackground").opacity(0.8), Color("appBackground")],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 150)
            .allowsHitTesting(false)
            
            VStack {
                // Плавающая кнопка "+"
                HStack {
                    Spacer()
                    Button(action: {
                        viewModel.isShowingAddItemPopup = true
                    }) {
                        Image(systemName: "plus")
                            .font(.title.weight(.semibold))
                            .foregroundColor(Color("appBackground"))
                            .frame(width: 60, height: 60)
                            .background(Color("glowYellow"))
                            .clipShape(Circle())
                            .shadow(color: Color("glowYellow").opacity(0.5), radius: 10)
                    }
                }
                .padding(.horizontal, 30)
                
                // Кнопка "Сохранить"
                Button(action: {
                               viewModel.isShowingSavePopup = true // Открываем наш попап
                           }) {
                               Text("Save")
                                   .font(.headline.weight(.bold))
                                   .foregroundColor(Color("appBackground")) // Активный цвет
                                   .frame(maxWidth: .infinity)
                                   .padding()
                                   .background(Color("glowYellow")) // Активный цвет
                                   .cornerRadius(15)
                           }
                           .padding(.horizontal, 20)
                           .padding(.top, 10)
                           .padding(.bottom, 20)
            }
        }
    }
}

// MARK: - Reusable Item Card View
struct ItemCardView: View {
    let item: BagItem
    let isEditMode: Bool      // Новое свойство
    let deleteAction: () -> Void // Новое свойство (замыкание)
    
    var body: some View {
        // Оборачиваем все в ZStack, чтобы наложить кнопку поверх
        ZStack(alignment: .topTrailing) {
            // Основной контент карточки
            VStack {
                Text(item.name)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(height: 40)
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                if let uiImage = item.customImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                } else if let iconName = item.iconName {
                    Image(iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                }
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .frame(height: 180)
            .padding(10)
            .background(Color("itemCardBackground"))
            .cornerRadius(20)
            
            // Кнопка удаления, которая появляется в режиме редактирования
            if isEditMode {
                Button(action: deleteAction) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                    // Делаем крестик белым, а кружок красным
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, .red)
                }
                .padding(4) // Небольшой отступ от края
                .transition(.scale.animation(.spring(response: 0.3, dampingFraction: 0.6)))
            }
        }
    }
}

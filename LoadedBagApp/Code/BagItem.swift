//
//  TrainingBagViewModel.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import SwiftUI

// Модель для отображения предмета в UI
struct BagItem: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var iconName: String? // Для предустановленных иконок
    var customImage: UIImage? // Для пользовательских изображений
}

import SwiftUI

@MainActor // Гарантирует, что @Published проперти обновляются в главном потоке
class TrainingBagViewModel: ObservableObject {
    
    @Published var bagName: String
    @Published var items: [BagItem] = []
    
    // Состояние для попапа
    @Published var isShowingAddItemPopup = false
    @Published var newItemName: String = ""
    @Published var newItemImage: UIImage?
    
    // НОВОЕ: Состояние для режима редактирования
    @Published var isEditMode: Bool = false
    
    
    @Published var isShowingSavePopup = false
    @Published var saveBagName: String = ""
    @Published var isNewBagMain = false
    
    private let trainingOption: TrainingOption
    
    init(trainingOption: TrainingOption) {
           self.trainingOption = trainingOption
           let baseName = trainingOption.title.replacingOccurrences(of: "Create Custom Bag", with: "My Custom Bag")
           self.bagName = baseName
           self.saveBagName = baseName // Предзаполняем имя для попапа
           loadItems(for: trainingOption)
       }
    
    private func loadItems(for option: TrainingOption) {
        // Базовый предмет для всех сумок
        var initialItems = [BagItem(name: "Towel", iconName: "item_towel")]
        
        // Здесь можно добавить логику для разных тренировок
        // Это пример, вы можете расширить его
        switch option.title {
        case "Running":
            initialItems.append(BagItem(name: "Sport Uniform", iconName: "item_sport_uniform"))
            initialItems.append(BagItem(name: "Water Bottle", iconName: "item_water_bottle"))
            initialItems.append(BagItem(name: "Sports Sneakers", iconName: "icon_running_shoe"))
            initialItems.append(BagItem(name: "Headphones", iconName: "item_headphones"))
            initialItems.append(BagItem(name: "Smartwatches", iconName: "icon_watch"))
            initialItems.append(BagItem(name: "Energy Bar", iconName: "icon_energyBar"))
        case "Boxing":
            initialItems.append(BagItem(name: "Boxing Wraps", iconName: "item_sport_uniform"))
            initialItems.append(BagItem(name: "Water Bottle", iconName: "item_water_bottle"))
            initialItems.append(BagItem(name: "Sports Sneakers", iconName: "icon_running_shoe"))
            initialItems.append(BagItem(name: "Energy Bar", iconName: "icon_energyBar"))
            initialItems.append(BagItem(name: "Boxing Gloves", iconName: "icon_boxing_glove"))
        case "Yoga":
            initialItems.append(BagItem(name: "Water Bottle", iconName: "item_water_bottle"))
            initialItems.append(BagItem(name: "Yoga Mat", iconName: "icon_yoga_mat"))

        case "Swimming":
            initialItems.append(BagItem(name: "Swimming Cap", iconName: "icon_hat"))
            initialItems.append(BagItem(name: "Swimming Suit", iconName: "icon_suit2"))
            initialItems.append(BagItem(name: "Swimming Goggles", iconName: "icon_swimming_goggles"))
            initialItems.append(BagItem(name: "Slippers", iconName: "icon_tapki"))
            
        case "Gym":
            initialItems.append(BagItem(name: "Gloves", iconName: "icon_gloves"))
            initialItems.append(BagItem(name: "Sports Suit", iconName: "icon_suit"))
            initialItems.append(BagItem(name: "Shaker", iconName: "icon_shaker"))
            initialItems.append(BagItem(name: "Headphones", iconName: "item_headphones"))
        default:
            // Для "Yoga", "Swimming", "Custom" пока только полотенце
            break
        }
        
        self.items = initialItems
    }
    
    func addItem() {
        guard !newItemName.isEmpty else { return }
        
        let newItem = BagItem(name: newItemName, customImage: newItemImage)
        items.append(newItem)
        
        // Сброс состояния после добавления
        isShowingAddItemPopup = false
        newItemName = ""
        newItemImage = nil
    }
    
    func toggleEditMode() {
        isEditMode.toggle()
    }
    
    // НОВАЯ ФУНКЦИЯ: Удаление элемента
    func deleteItem(itemToDelete: BagItem) {
        // Плавное удаление с анимацией
        withAnimation {
            items.removeAll { $0.id == itemToDelete.id }
        }
    }
    
    func saveBag() {
           // Тут нужна конвертация из `TrainingOption.title` в `TrainingType`
           // Для простоты, предположим, что title совпадает с rawValue enum'а
           let type = TrainingType(rawValue: trainingOption.title) ?? .gym // .gym как fallback
           
           RealmManager.shared.saveSportBag(
               bagName: saveBagName,
               isMain: isNewBagMain,
               items: self.items,
               trainingType: type
           )
           
           // Скрываем попап после сохранения
           isShowingSavePopup = false
       }
}

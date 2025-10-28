//
//  EditBagViewModel.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import SwiftUI
import RealmSwift

@MainActor
class EditBagViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var bagName: String = ""
    @Published var items: [BagItem] = []
    @Published var isEditMode: Bool = false
    @Published var isShowingAddItemPopup = false
    @Published var newItemName: String = ""
    @Published var newItemImage: UIImage?
    @Published var isCurrentBagMain: Bool = false
    
    // MARK: - Private Properties
    private let editingBag: SportBagObject
    
    // MARK: - Initializer
    
    /// Инициализатор для РЕДАКТИРОВАНИЯ существующей сумки.
    init(bagToEdit: SportBagObject) {
        self.editingBag = bagToEdit
        self.bagName = bagToEdit.name
        self.isCurrentBagMain = bagToEdit.isMainBag
        
        // Конвертируем Realm-объекты в наши UI-модели BagItem
        self.items = bagToEdit.items.map { realmItem in
            var customImage: UIImage? = nil
            if let data = realmItem.customImageData {
                customImage = UIImage(data: data)
            }
            return BagItem(name: realmItem.name, iconName: realmItem.iconName, customImage: customImage)
        }
    }
    
    // MARK: - Public Methods
    
    func updateBag() {
        RealmManager.shared.updateBag(bagID: editingBag.id, newName: self.bagName, newItems: self.items)
    }
    
    func makeCurrentBagMain() {
        RealmManager.shared.setMainBag(bagID: editingBag.id)
        self.isCurrentBagMain = true // Обновляем UI сразу
    }
    
    func addItem() {
        guard !newItemName.isEmpty else { return }
        let newItem = BagItem(name: newItemName, customImage: newItemImage)
        items.append(newItem)
        isShowingAddItemPopup = false
        newItemName = ""
        newItemImage = nil
    }
    
    func toggleEditMode() {
        isEditMode.toggle()
    }
    
    func deleteItem(itemToDelete: BagItem) {
        withAnimation {
            items.removeAll { $0.id == itemToDelete.id }
        }
    }
}

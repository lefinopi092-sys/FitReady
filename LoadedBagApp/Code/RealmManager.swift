//
//  RealmManager.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import Foundation
import Foundation
import RealmSwift
import UIKit

class RealmManager {
    
    static let shared = RealmManager()
    private var realm: Realm
    
    private init() {
        // Конфигурация для миграции, если понадобится в будущем
//        let config = Realm.Configuration(
//            schemaVersion: 0, // Увеличивайте версию при изменении моделей
//            migrationBlock: { migration, oldSchemaVersion in
//                if oldSchemaVersion < 1 {
//                    // Код миграции здесь, если потребуется
//                }
//            })
//        Realm.Configuration.defaultConfiguration = config
        
        do {
            realm = try Realm()
            print("Realm is located at:", realm.configuration.fileURL!)
        } catch {
            fatalError("Failed to initialize Realm: \(error)")
        }
    }
    
    /// Сохраняет новую спортивную сумку и ее предметы в базу данных.
    /// - Parameters:
    ///   - bagName: Имя, которое пользователь дал сумке.
    ///   - isMain: Установлен ли флаг "Главная сумка".
    ///   - items: Массив UI-моделей предметов для сохранения.
    ///   - trainingType: Тип тренировки, к которой относится сумка.
    func saveSportBag(bagName: String, isMain: Bool, items: [BagItem], trainingType: TrainingType) {
        do {
            try realm.write {
                // 1. Если эта сумка главная, снимаем флаг со всех остальных
                if isMain {
                    let otherBags = realm.objects(SportBagObject.self)
                    for bag in otherBags {
                        bag.isMainBag = false
                    }
                }
                
                // 2. Создаем новый объект сумки
                let newBag = SportBagObject()
                newBag.name = bagName
                newBag.isMainBag = isMain
                newBag.trainingType = trainingType
                
                // 3. Конвертируем UI-модели предметов в Realm-объекты
                for uiItem in items {
                    let realmItem = ItemObject()
                    realmItem.name = uiItem.name
                    
                    if let customImage = uiItem.customImage {
                        // Сохраняем кастомное изображение как Data
                        realmItem.customImageData = customImage.jpegData(compressionQuality: 0.8)
                    } else if let iconName = uiItem.iconName {
                        // Сохраняем имя стандартной иконки
                        realmItem.iconName = iconName
                    }
                    newBag.items.append(realmItem)
                }
                
                // 4. Добавляем новую сумку в Realm
                realm.add(newBag)
                print("Bag '\(bagName)' saved successfully!")
            }
        } catch {
            print("Error saving bag to Realm: \(error)")
        }
    }
    
    // Здесь в будущем можно добавить функции для чтения, обновления и удаления
    
    
    // ... в классе RealmManager ...

    /// Находит и возвращает сумку, отмеченную как главная.
    func fetchMainBag() -> SportBagObject? {
        // .first(where:) безопаснее и эффективнее, чем загрузка всех объектов и фильтрация в коде
        return realm.objects(SportBagObject.self).first(where: { $0.isMainBag })
    }

    /// Изменяет статус 'isPacked' для конкретного предмета.
    /// - Parameter itemID: ID предмета, статус которого нужно изменить.
    func toggleItemPackedState(itemID: ObjectId) {
        do {
            if let item = realm.object(ofType: ItemObject.self, forPrimaryKey: itemID) {
                try realm.write {
                    item.isPacked.toggle()
                    print("Item '\(item.name)' packed state is now: \(item.isPacked)")
                }
            }
        } catch {
            print("Error toggling item packed state: \(error)")
        }
    }

    /// Сбрасывает статус 'isPacked' на false для всех предметов в сумке.
    /// - Parameter bag: Сумка, предметы которой нужно "распаковать".
    func resetAllItemsPackedState(for bag: SportBagObject) {
        do {
            try realm.write {
                bag.items.forEach { $0.isPacked = false }
                print("All items in bag '\(bag.name)' have been reset to not packed.")
            }
        } catch {
            print("Error resetting packed state for items: \(error)")
        }
    }
    
    // ... в классе RealmManager ...

    /// Возвращает все сохраненные сумки, отсортированные по имени.
    func fetchAllBags() -> Results<SportBagObject> {
        return realm.objects(SportBagObject.self).sorted(byKeyPath: "name", ascending: true)
    }

    /// Устанавливает указанную сумку как главную, снимая флаг со всех остальных.
    func setMainBag(bagID: ObjectId) {
        do {
            let bags = realm.objects(SportBagObject.self)
            if let newMainBag = bags.first(where: { $0.id == bagID }) {
                try realm.write {
                    // Сначала снимаем флаг со всех сумок
                    for bag in bags {
                        bag.isMainBag = false
                    }
                    // Затем устанавливаем флаг для выбранной
                    newMainBag.isMainBag = true
                    print("Bag '\(newMainBag.name)' is now the main bag.")
                }
            }
        } catch {
            print("Error setting main bag: \(error)")
        }
    }

    /// Обновляет существующую сумку.
    /// - Parameters:
    ///   - bagID: ID сумки для обновления.
    ///   - newName: Новое имя сумки.
    ///   - newItems: Обновленный список UI-моделей предметов.
    func updateBag(bagID: ObjectId, newName: String, newItems: [BagItem]) {
        do {
            if let bagToUpdate = realm.object(ofType: SportBagObject.self, forPrimaryKey: bagID) {
                try realm.write {
                    bagToUpdate.name = newName
                    
                    // Удаляем старые предметы
                    realm.delete(bagToUpdate.items)
                    
                    // Добавляем новые
                    for uiItem in newItems {
                        let realmItem = ItemObject()
                        realmItem.name = uiItem.name
                        if let customImage = uiItem.customImage {
                            realmItem.customImageData = customImage.jpegData(compressionQuality: 0.8)
                        } else if let iconName = uiItem.iconName {
                            realmItem.iconName = iconName
                        }
                        bagToUpdate.items.append(realmItem)
                    }
                    print("Bag '\(newName)' updated successfully.")
                }
            }
        } catch {
            print("Error updating bag: \(error)")
        }
    }

    /// Удаляет сумку по ее ID.
    func deleteBag(bagID: ObjectId) {
        do {
            if let bagToDelete = realm.object(ofType: SportBagObject.self, forPrimaryKey: bagID) {
                try realm.write {
                    realm.delete(bagToDelete.items) // Сначала удаляем связанные предметы
                    realm.delete(bagToDelete)      // Затем саму сумку
                    print("Bag deleted successfully.")
                }
            }
        } catch {
            print("Error deleting bag: \(error)")
        }
    }
    
    func deleteAllData() {
        do {
            try realm.write {
                realm.deleteAll()
                print("⚠️ All data has been deleted from Realm.")
            }
        } catch {
            print("Error deleting all data from Realm: \(error)")
        }
    }
}

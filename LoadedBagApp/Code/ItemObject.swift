//
//  RealmModel.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import RealmSwift
import Foundation

// ... TrainingType enum ...

// Модель для одного предмета в сумке
class ItemObject: Object, Identifiable {
    @Persisted(primaryKey: true) var id: ObjectId
    @Persisted var name: String = ""
    @Persisted var isPacked: Bool = false
    
    // ИЗМЕНЕНИЕ: Разделяем хранение иконок
    @Persisted var iconName: String? = nil // Для стандартных иконок из Assets
    @Persisted var customImageData: Data? = nil // Для кастомных изображений от пользователя
    
    @Persisted(originProperty: "items") var bag: LinkingObjects<SportBagObject>
}

// Модель SportBagObject остается без изменений
class SportBagObject: Object, Identifiable {
    @Persisted(primaryKey: true) var id: ObjectId
    @Persisted var name: String = ""
    @Persisted var isMainBag: Bool = false
    @Persisted private var trainingTypeRaw: String = TrainingType.gym.rawValue

    var trainingType: TrainingType {
        get { TrainingType(rawValue: trainingTypeRaw) ?? .gym }
        set { trainingTypeRaw = newValue.rawValue }
    }
    
    @Persisted var items: List<ItemObject>
}

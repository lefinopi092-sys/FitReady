//
//  TrainingType.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import Foundation

enum TrainingType: String, CaseIterable, Identifiable {
    case gym = "Gym"
    case boxing = "Boxing"
    case yoga = "Yoga"
    case swimming = "Swimming"
    case running = "Running"
    // Если понадобится, можно добавить кастомный тип
    // case custom = "Custom"
    
    /// Свойство для соответствия протоколу Identifiable,
    /// что позволяет использовать enum в циклах ForEach в SwiftUI.
    var id: String { self.rawValue }

    /// Возвращает соответствующую иконку (эмодзи) для UI.
    var emoji: String {
        switch self {
        case .gym: return "🏋️‍♂️"
        case .boxing: return "🥊"
        case .yoga: return "🧘‍♀️"
        case .swimming: return "🏊"
        case .running: return "🏃"
        }
    }
    
    /// Возвращает имя иконки из Assets для этого типа тренировки.
    /// Полезно для экрана "Choose Training".
    var iconName: String {
        switch self {
        case .gym: return "icon_dumbbell" // Предполагаем, что для зала используется иконка гантели
        case .running: return "icon_running_shoe"
        case .boxing: return "icon_boxing_glove"
        case .yoga: return "icon_yoga_mat"
        case .swimming: return "icon_swimming_goggles"
        }
    }
}

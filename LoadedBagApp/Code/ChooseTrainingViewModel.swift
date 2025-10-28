//
//  ChooseTrainingViewModel.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import Foundation

// Модель для отображения в UI, чтобы не смешивать с бизнес-логикой
struct TrainingOption: Identifiable {
    let id = UUID()
    let title: String
    let iconName: String
    // Можно добавить enum для типа, если понадобится сложная логика
}

class ChooseTrainingViewModel: ObservableObject {
    
    @Published var trainingOptions: [TrainingOption] = []
    
    init() {
        loadTrainingOptions()
    }
    
    func loadTrainingOptions() {
        // Данные на основе ТЗ и дизайна
        trainingOptions = [
            TrainingOption(title: "Running", iconName: "icon_running_shoe"),
            TrainingOption(title: "Boxing", iconName: "icon_boxing_glove"),
            TrainingOption(title: "Yoga", iconName: "icon_yoga_mat"),
            TrainingOption(title: "Gym", iconName: "icon_dumbbell"),
            TrainingOption(title: "Create Custom Bag", iconName: "icon_sportbag")
        ]
    }
}

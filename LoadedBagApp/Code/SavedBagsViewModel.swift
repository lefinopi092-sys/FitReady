//
//  SavedBagsViewModel.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import SwiftUI
import RealmSwift

// ViewModel для этого экрана
class SavedBagsViewModel: ObservableObject {
    @ObservedResults(SportBagObject.self, sortDescriptor: SortDescriptor(keyPath: "isMainBag", ascending: false)) var savedBags
    
    func deleteBag(at offsets: IndexSet) {
        guard let index = offsets.first else { return }
        let bagToDelete = savedBags[index]
        RealmManager.shared.deleteBag(bagID: bagToDelete.id)
    }
}

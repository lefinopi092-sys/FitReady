//
//  CurrentBagViewModel.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import Foundation
import Foundation
import RealmSwift
import Combine

import Foundation
import RealmSwift
import Combine

@MainActor
class CurrentBagViewModel: ObservableObject {
    
    @Published var mainBag: SportBagObject?
    @Published var isShowingCongratsPopup = false
    @Published var randomQuote = ""
    
    // Токен для наблюдения за самим объектом сумки (на случай его удаления или изменения имени)
    private var bagNotificationToken: NotificationToken?
    // НОВЫЙ ТОКЕН: для наблюдения за списком предметов внутри сумки
    private var itemsNotificationToken: NotificationToken?
    
    private let motivationalQuotes = [
        "The only bad workout is the one that didn't happen.",
        "Success isn't always about greatness. It's about consistency.",
        "Push yourself, because no one else is going to do it for you.",
        "Your body can stand almost anything. It’s your mind that you have to convince.",
        "The pain you feel today will be the strength you feel tomorrow."
    ]
    
    init() {
        fetchAndObserveMainBag()
    }
    
    deinit {
        // Важно отписаться от ВСЕХ уведомлений при уничтожении ViewModel
        bagNotificationToken?.invalidate()
        itemsNotificationToken?.invalidate() // <-- Не забываем новый токен
    }
    
    func fetchAndObserveMainBag() {
        if let bag = RealmManager.shared.fetchMainBag() {
            self.mainBag = bag
            RealmManager.shared.resetAllItemsPackedState(for: bag)
            
            // 1. Наблюдаем за самим объектом сумки
            bagNotificationToken = bag.observe { [weak self] change in
                guard let self = self else { return }
                switch change {
                case .change(_, _):
                    // Этот блок сработает, если, например, изменится имя сумки
                    print("Bag object itself changed.")
                    self.objectWillChange.send()
                case .deleted:
                    print("Bag was deleted.")
                    self.mainBag = nil
                case .error(let error):
                    print("Error observing bag: \(error)")
                }
            }
            
            // 2. ИЗМЕНЕНИЕ: Наблюдаем за коллекцией предметов внутри сумки
            // Это самый надежный способ отслеживать изменения самих предметов
            itemsNotificationToken = bag.items.observe { [weak self] _ in
                // Нам не важны детали изменения (какой элемент), нам важен сам факт
                guard let self = self else { return }
                print("✅ Items collection changed! Checking if all are packed...")
                self.checkIfAllItemsPacked()
            }
            
        } else {
            self.mainBag = nil
        }
    }
    
    func togglePackedState(for item: ItemObject) {
        RealmManager.shared.toggleItemPackedState(itemID: item.id)
    }
    
    private func checkIfAllItemsPacked() {
        guard let bag = mainBag, !bag.items.isEmpty, !bag.isInvalidated else { return }
        
        let allPacked = bag.items.allSatisfy { $0.isPacked }
        
        print("All items packed: \(allPacked)")
        
        if allPacked {
            randomQuote = motivationalQuotes.randomElement() ?? "You're ready to train!"
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                // Дополнительная проверка, чтобы попап не появился, если пользователь уже ушел с экрана
                if self.mainBag != nil {
                   self.isShowingCongratsPopup = true
                }
            }
        }
    }
}

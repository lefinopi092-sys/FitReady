//
//  SaveBagPopupView.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import SwiftUI

struct SaveBagPopupView: View {
    
    @Binding var bagName: String
    @Binding var isMainBag: Bool
    
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Save Bag")
                .font(.title2.weight(.bold))
                .foregroundColor(.white)
            
            TextField("Enter bag name", text: $bagName)
                .padding(12)
                .background(Color.black.opacity(0.2))
                .cornerRadius(10)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            Toggle(isOn: $isMainBag) {
                Text("Set as main bag")
                    .foregroundColor(.white)
            }
            .tint(Color("glowYellow"))
            
            HStack(spacing: 16) {
                Button("Cancel", action: onCancel)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.5))
                    .foregroundColor(.white)
                    .cornerRadius(15)
                
                Button("Save", action: onSave)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("glowYellow"))
                    .foregroundColor(Color("appBackground"))
                    .fontWeight(.bold)
                    .cornerRadius(15)
                    .disabled(bagName.isEmpty)
            }
        }
        .padding(30)
        .background(Color("cardBackground"))
        .cornerRadius(25)
        .shadow(color: .black.opacity(0.4), radius: 20)
        .padding(.horizontal, 20)
    }
}

//
//  AddItemPopupViewForEditing.swift
//  Melbetter
//
//  Created by D K on 29.06.2025.
//

import SwiftUI
import PhotosUI

struct AddItemPopupViewForEditing: View {
    
    @ObservedObject var viewModel: EditBagViewModel // <-- Изменение здесь
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPhoto: PhotosPickerItem?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("appBackground").ignoresSafeArea()
                
                VStack(spacing: 30) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images, photoLibrary: .shared()) {
                        ZStack {
                            Circle().fill(Color("itemCardBackground")).frame(width: 150, height: 150)
                            if let image = viewModel.newItemImage {
                                Image(uiImage: image).resizable().scaledToFill().frame(width: 150, height: 150).clipShape(Circle())
                            } else {
                                Image(systemName: "photo.on.rectangle.angled").font(.largeTitle).foregroundColor(.white.opacity(0.8))
                            }
                        }
                    }
                    .onChange(of: selectedPhoto) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                viewModel.newItemImage = UIImage(data: data)
                            }
                        }
                    }
                    
                    TextField("Item Name", text: $viewModel.newItemName)
                        .padding().background(Color("itemCardBackground")).cornerRadius(10)
                        .foregroundColor(.white).multilineTextAlignment(.center).font(.title3)
                    
                    Spacer()
                }
                .padding(30)
            }
            .navigationTitle("Add New Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.tint(Color("glowYellow"))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") { viewModel.addItem() }.tint(Color("glowYellow")).disabled(viewModel.newItemName.isEmpty)
                }
            }
            .toolbarBackground(Color("cardBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

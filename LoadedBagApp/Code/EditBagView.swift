import SwiftUI

struct EditBagView: View {
    
    @StateObject private var viewModel: EditBagViewModel
    @Environment(\.dismiss) private var dismiss
    
    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    init(bagToEdit: SportBagObject) {
        _viewModel = StateObject(wrappedValue: EditBagViewModel(bagToEdit: bagToEdit))
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("appBackground").ignoresSafeArea()
            
            VStack(spacing: 0) {
                topNavBar
                itemListGrid
            }
            
            // Кнопки управления показываются, только если не в режиме редактирования предметов
            if !viewModel.isEditMode {
                bottomControls
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $viewModel.isShowingAddItemPopup) {
            // Используем нашу новую копию попапа
            AddItemPopupViewForEditing(viewModel: viewModel)
        }
    }
    
    // MARK: - UI Components
    
    private var topNavBar: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "arrow.left")
                    .font(.title2).foregroundColor(.white)
                    .padding(10).background(Color.white.opacity(0.1)).clipShape(Circle())
            }
            Spacer()
            
            TextField("Bag Name", text: $viewModel.bagName)
                .font(.title2.weight(.bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.vertical, 5)
            
            Spacer()
            
            Button(viewModel.isEditMode ? "Done" : "Edit") {
                viewModel.toggleEditMode()
            }
            .font(.headline).foregroundColor(Color("glowYellow")).frame(width: 50)
        }
        .padding(.top, 10).padding(.horizontal, 20).padding(.bottom, 20)
    }
    
    private var itemListGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.items) { item in
                    ItemCardView(
                        item: item,
                        isEditMode: viewModel.isEditMode,
                        deleteAction: { viewModel.deleteItem(itemToDelete: item) }
                    )
                }
            }
            .padding(.horizontal, 20)
            .animation(.easeInOut, value: viewModel.isEditMode)
        }
    }
    
    private var bottomControls: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [.clear, Color("appBackground").opacity(0.8), Color("appBackground")], startPoint: .top, endPoint: .bottom)
                .frame(height: 150).allowsHitTesting(false)
            
            VStack {
                HStack {
                    Spacer()
                    Button(action: { viewModel.isShowingAddItemPopup = true }) {
                        Image(systemName: "plus")
                            .font(.title.weight(.semibold)).foregroundColor(Color("appBackground"))
                            .frame(width: 60, height: 60).background(Color("glowYellow")).clipShape(Circle())
                            .shadow(color: Color("glowYellow").opacity(0.5), radius: 10)
                    }
                }
                .padding(.horizontal, 30)
                
                if !viewModel.isCurrentBagMain {
                    Button(action: { viewModel.makeCurrentBagMain() }) {
                        Text("Make Main")
                            .font(.headline.weight(.bold)).foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding().background(Color("cardBackground"))
                            .cornerRadius(15)
                            .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color("glowYellow"), lineWidth: 1))
                    }
                    .padding(.horizontal, 20)
                }
                
                Button(action: {
                    viewModel.updateBag()
                    dismiss()
                }) {
                    Text("Save Changes")
                        .font(.headline.weight(.bold)).foregroundColor(Color("appBackground"))
                        .frame(maxWidth: .infinity).padding().background(Color("glowYellow"))
                        .cornerRadius(15)
                }
                .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 20)
            }
        }
    }
}

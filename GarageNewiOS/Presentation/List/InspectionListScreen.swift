import SwiftUI

struct InspectionListScreen: View {
    @Bindable var viewModel: InspectionListViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isLoading && viewModel.inspections.isEmpty {
                    ProgressView("Loading inspections...")
                } else if viewModel.inspections.isEmpty {
                    emptyState
                } else {
                    inspectionList
                }
            }
            .navigationTitle("GarageNew")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: VehicleInspectionScreen(viewModel: AppContainer.shared.saveInspectionUseCase.provideViewModel())) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                    }
                }
            }
            .task {
                await viewModel.loadInspections()
            }
            .navigationDestination(for: Inspection.self) { inspection in
                VehicleInspectionScreen(viewModel: AppContainer.shared.saveInspectionUseCase.provideViewModel(for: inspection))
            }
        }
    }
    
    private var inspectionList: some View {
        List {
            ForEach(viewModel.inspections) { (inspection: Inspection) in
                NavigationLink(value: inspection) {
                    HStack(spacing: 16) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                            .padding(10)
                            .background(Circle().fill(Color.accentColor.opacity(0.1)))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(inspection.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.headline)
                            
                            HStack {
                                Label("\(inspection.totalNotes)", systemImage: "bubble.left.and.bubble.right")
                                Label("\(inspection.strokes.count)", systemImage: "pencil.and.outline")
                            }
                            .font(.caption)
                            .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .refreshable {
            await viewModel.loadInspections()
        }
    }
    
    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Inspections", systemImage: "car.2.fill")
        } description: {
            Text("Start by adding your first vehicle inspection.")
        } actions: {
            NavigationLink(destination: VehicleInspectionScreen(viewModel: AppContainer.shared.saveInspectionUseCase.provideViewModel())) {
                Text("New Inspection")
                    .bold()
                    .padding()
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
    }
}

extension SaveInspectionUseCase {
    @MainActor
    func provideViewModel(for inspection: Inspection? = nil) -> VehicleInspectionViewModel {
        VehicleInspectionViewModel(saveInspectionUseCase: self, inspection: inspection)
    }
}

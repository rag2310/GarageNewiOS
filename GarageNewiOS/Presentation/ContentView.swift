import SwiftUI

struct ContentView: View {
    var body: some View {
        InspectionListScreen(viewModel: InspectionListViewModel(getInspectionsUseCase: AppContainer.shared.getInspectionsUseCase))
    }
}

#Preview {
    ContentView()
}

import Foundation
import Observation

@Observable
@MainActor
final class InspectionListViewModel {
    private let getInspectionsUseCase: GetInspectionsUseCase
    var inspections: [Inspection] = []
    var isLoading: Bool = false
    
    init(getInspectionsUseCase: GetInspectionsUseCase) {
        self.getInspectionsUseCase = getInspectionsUseCase
    }
    
    func loadInspections() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            self.inspections = try await getInspectionsUseCase.execute()
        } catch {
            print("Failed to load inspections: \(error)")
        }
    }
}

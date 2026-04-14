import Foundation

@MainActor
struct SaveInspectionUseCase {
    private let repository: InspectionRepositoryProtocol
    
    init(repository: InspectionRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(inspection: Inspection) async throws {
        try await repository.save(inspection: inspection)
    }
}

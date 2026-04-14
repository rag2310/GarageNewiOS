import Foundation

@MainActor
struct GetInspectionsUseCase {
    private let repository: InspectionRepositoryProtocol
    
    init(repository: InspectionRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute() async throws -> [Inspection] {
        return try await repository.getAll()
    }
}

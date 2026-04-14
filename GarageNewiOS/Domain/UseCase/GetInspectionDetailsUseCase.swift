import Foundation

@MainActor
struct GetInspectionDetailsUseCase {
    private let repository: InspectionRepositoryProtocol
    
    init(repository: InspectionRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(id: UUID) async throws -> Inspection? {
        return try await repository.getById(id: id)
    }
}

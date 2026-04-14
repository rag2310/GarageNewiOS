import Foundation

@MainActor
protocol InspectionRepositoryProtocol: Sendable {
    func save(inspection: Inspection) async throws
    func getAll() async throws -> [Inspection]
    func getById(id: UUID) async throws -> Inspection?
}

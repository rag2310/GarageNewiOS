import Foundation
import SwiftData

@MainActor
final class InspectionRepositoryImpl: InspectionRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func save(inspection: Inspection) async throws {
        let entity = try InspectionMapper.mapToEntity(domain: inspection)
        modelContext.insert(entity)
        try modelContext.save()
    }
    
    func getAll() async throws -> [Inspection] {
        let descriptor = FetchDescriptor<InspectionEntity>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let entities = try modelContext.fetch(descriptor)
        return try entities.map { try InspectionMapper.mapToDomain(entity: $0) }
    }
    
    func getById(id: UUID) async throws -> Inspection? {
        let entityId = id
        let descriptor = FetchDescriptor<InspectionEntity>(predicate: #Predicate { $0.id == entityId })
        let entities = try modelContext.fetch(descriptor)
        guard let entity = entities.first else { return nil }
        return try InspectionMapper.mapToDomain(entity: entity)
    }
}

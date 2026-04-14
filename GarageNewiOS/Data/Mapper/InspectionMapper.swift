import Foundation

struct InspectionMapper {
    private static let encoder = JSONEncoder()
    private static let decoder = JSONDecoder()
    
    static func mapToEntity(domain: Inspection) throws -> InspectionEntity {
        let strokesData = try encoder.encode(domain.strokes)
        let annotationsData = try encoder.encode(domain.annotations)
        
        return InspectionEntity(
            id: domain.id,
            date: domain.date,
            vehicleType: domain.vehicleType,
            strokesData: strokesData,
            annotationsData: annotationsData,
            totalNotes: domain.totalNotes
        )
    }
    
    static func mapToDomain(entity: InspectionEntity) throws -> Inspection {
        let strokes = try decoder.decode([Stroke].self, from: entity.strokesData)
        let annotations = try decoder.decode([Annotation].self, from: entity.annotationsData)
        
        return Inspection(
            id: entity.id,
            date: entity.date,
            vehicleType: entity.vehicleType,
            strokes: strokes,
            annotations: annotations,
            totalNotes: entity.totalNotes
        )
    }
}

import Foundation

struct Inspection: Codable, Equatable, Identifiable, Hashable {
    let id: UUID
    let date: Date
    let vehicleType: String
    let strokes: [Stroke]
    let annotations: [Annotation]
    let totalNotes: Int
}

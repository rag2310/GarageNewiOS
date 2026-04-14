import Foundation
import SwiftData

@Model
final class InspectionEntity {
    @Attribute(.unique) var id: UUID
    var date: Date
    var vehicleType: String = "sedan" // Default value for migration
    var strokesData: Data
    var annotationsData: Data
    var totalNotes: Int
    
    init(id: UUID, date: Date, vehicleType: String = "sedan", strokesData: Data, annotationsData: Data, totalNotes: Int) {
        self.id = id
        self.date = date
        self.vehicleType = vehicleType
        self.strokesData = strokesData
        self.annotationsData = annotationsData
        self.totalNotes = totalNotes
    }
}

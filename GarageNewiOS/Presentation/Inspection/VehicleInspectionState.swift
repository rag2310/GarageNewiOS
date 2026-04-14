import Foundation
import CoreGraphics

enum DrawingTool: String, CaseIterable, Identifiable {
    case pencil = "Pencil"
    case text = "Text"
    case move = "Move"
    
    var id: String { self.rawValue }
}

enum VehicleType: String, CaseIterable, Identifiable {
    case sedan = "Sedan"
    case hatchback = "Hatchback"
    case suburban = "Suburban"
    
    var id: String { self.rawValue }
    
    var imageName: String {
        self.rawValue.lowercased()
    }
}

struct VehicleInspectionState {
    var selectedTool: DrawingTool = .move
    var selectedVehicle: VehicleType = .sedan
    var strokes: [Stroke] = []
    var annotations: [Annotation] = []
    var currentStroke: Stroke? = nil
    var currentColor: Int = 0xFF000000 
    var strokeWidth: CGFloat = 4.0
}

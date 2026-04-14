import Foundation
import Observation

@Observable
@MainActor
final class VehicleInspectionViewModel {
    private let saveInspectionUseCase: SaveInspectionUseCase
    var state: VehicleInspectionState = VehicleInspectionState()
    var inspectionId: UUID? = nil
    
    init(saveInspectionUseCase: SaveInspectionUseCase, inspection: Inspection? = nil) {
        self.saveInspectionUseCase = saveInspectionUseCase
        if let inspection = inspection {
            self.inspectionId = inspection.id
            self.state.strokes = inspection.strokes
            self.state.annotations = inspection.annotations
            self.state.selectedVehicle = VehicleType(rawValue: inspection.vehicleType) ?? .sedan
        }
    }
    
    func selectTool(_ tool: DrawingTool) {
        state.selectedTool = tool
    }
    
    func startDrawing(at point: Point) {
        guard state.selectedTool == .pencil else { return }
        state.currentStroke = Stroke(
            points: [point],
            color: state.currentColor,
            strokeWidth: state.strokeWidth
        )
    }
    
    func continueDrawing(to point: Point) {
        guard state.selectedTool == .pencil, var current = state.currentStroke else { return }
        let newPoints = current.points + [point]
        state.currentStroke = Stroke(
            points: newPoints,
            color: current.color,
            strokeWidth: current.strokeWidth
        )
    }
    
    func finishDrawing() {
        guard state.selectedTool == .pencil, let current = state.currentStroke else { return }
        state.strokes.append(current)
        state.currentStroke = nil
    }
    
    func addAnnotation(text: String, at point: Point) {
        let newAnnotation = Annotation(text: text, x: point.x, y: point.y)
        state.annotations.append(newAnnotation)
    }
    
    func undoLastAction() {
        if !state.annotations.isEmpty {
            state.annotations.removeLast()
        } else if !state.strokes.isEmpty {
            state.strokes.removeLast()
        }
    }
    
    func clearAll() {
        state.strokes = []
        state.annotations = []
        state.currentStroke = nil
    }
    
    func saveInspection() async {
        let inspection = Inspection(
            id: inspectionId ?? UUID(),
            date: Date(),
            vehicleType: state.selectedVehicle.rawValue,
            strokes: state.strokes,
            annotations: state.annotations,
            totalNotes: state.annotations.count
        )
        
        do {
            try await saveInspectionUseCase.execute(inspection: inspection)
        } catch {
            print("Failed to save inspection: \(error)")
        }
    }
}

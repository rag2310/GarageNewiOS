import SwiftUI

struct InspectionReportView: View {
    let inspection: Inspection
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("VEHICLE INSPECTION REPORT")
                        .font(.title.bold())
                    Text("GarageNew Professional Services")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "checklist.checked")
                    .font(.system(size: 40))
                    .foregroundColor(.accentColor)
            }
            .padding(.bottom, 10)
            
            Divider()
            
            // Metadata
            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 10) {
                GridRow {
                    Text("Date:").bold()
                    Text(inspection.date.formatted(date: .long, time: .shortened))
                }
                GridRow {
                    Text("Vehicle:").bold()
                    Text(inspection.vehicleType.capitalized)
                }
                GridRow {
                    Text("Report ID:").bold()
                    Text(inspection.id.uuidString.prefix(8))
                }
            }
            .font(.subheadline)
            
            Spacer(minLength: 20)
            
            // The Canvas Content
            VStack {
                Text("Detected Damages & Annotations")
                    .font(.headline)
                    .padding(.bottom, 5)
                
                ZStack {
                    // White background for PDF clarity
                    Color.white
                    
                    // Vehicle Outline
                    Image(inspection.vehicleType.lowercased())
                        .resizable()
                        .scaledToFit()
                        .frame(width: 450, height: 450) // Scaled for PDF
                        .opacity(0.4)
                    
                    // Re-render strokes scaled to the report size
                    // Original is 1000x1000, Report container is 500x500
                    DrawingCanvas(strokes: inspection.strokes, currentStroke: nil)
                        .scaleEffect(0.5) // 500/1000
                    
                    // Annotations
                    ForEach(inspection.annotations, id: \.self) { annotation in
                        Text(annotation.text)
                            .font(.system(size: 8).bold())
                            .padding(4)
                            .background(Color.yellow)
                            .cornerRadius(2)
                            // Scale coordinates: (x * 0.5, y * 0.5) because canvas is 1000x1000
                            // Position is relative to center of ZStack (500x500 area)
                            .position(x: annotation.x * 0.5, y: annotation.y * 0.5)
                    }
                }
                .frame(width: 500, height: 500)
                .border(Color.gray.opacity(0.3), width: 1)
            }
            
            Spacer()
            
            // Summary Footer
            HStack {
                VStack(alignment: .leading) {
                    Text("Summary")
                        .font(.headline)
                    Text("Total Annotations: \(inspection.totalNotes)")
                    Text("Total Damage Markers: \(inspection.strokes.count)")
                }
                Spacer()
                VStack {
                    Divider().frame(width: 150)
                    Text("Inspector Signature")
                        .font(.caption)
                }
            }
            .font(.caption)
            .padding(.top, 20)
        }
        .padding(40)
        .frame(width: 595, height: 842) // A4 size in points
        .background(Color.white)
    }
}

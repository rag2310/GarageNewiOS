import SwiftUI

@MainActor
struct PDFGenerator {
    static func generatePDF(from inspection: Inspection) -> URL? {
        let reportView = InspectionReportView(inspection: inspection)
        let renderer = ImageRenderer(content: reportView)
        
        // A4 Paper size in points (72 points per inch)
        // 8.27 x 11.69 inches -> 595.44 x 841.68 points
        let pageSize = CGSize(width: 595.44, height: 841.68)
        
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("Inspection_\(inspection.id.uuidString.prefix(8)).pdf")
        
        renderer.render { size, context in
            var box = CGRect(origin: .zero, size: pageSize)
            
            guard let pdfContext = CGContext(tempURL as CFURL, mediaBox: &box, nil) else {
                return
            }
            
            pdfContext.beginPDFPage(nil)
            
            // Translate context to center the view if needed, or just draw
            // ImageRenderer content is already sized to A4 in the View definition
            context(pdfContext)
            
            pdfContext.endPDFPage()
            pdfContext.closePDF()
        }
        
        return tempURL
    }
}

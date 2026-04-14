import SwiftUI

struct VehicleInspectionScreen: View {
    @Bindable var viewModel: VehicleInspectionViewModel
    
    // Zoom & Pan state
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    @State private var showingTextDialog = false
    @State private var tempText = ""
    @State private var tapLocation: Point?
    
    @State private var isMenuExpanded = false
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                headerToolbar
                
                GeometryReader { geometry in
                    let viewportSize = geometry.size
                    let viewportFrame = geometry.frame(in: .global)
                    
                    ZStack {
                        // The Canvas Layer
                        ZStack {
                            Color.white
                                .frame(width: 1000, height: 1000)
                                .border(Color.red, width: 2) // Bounds indicator
                            
                            Image(viewModel.state.selectedVehicle.imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 900, height: 900)
                                .opacity(0.4)
                            
                            DrawingCanvas(strokes: viewModel.state.strokes, currentStroke: viewModel.state.currentStroke)
                            
                            ForEach(viewModel.state.annotations, id: \.self) { annotation in
                                Text(annotation.text)
                                    .font(.caption.bold())
                                    .padding(6)
                                    .background(Capsule().fill(Color.yellow))
                                    .shadow(radius: 1)
                                    .position(x: annotation.x, y: annotation.y)
                            }
                        }
                        .frame(width: 1000, height: 1000)
                        .scaleEffect(scale, anchor: .center)
                        .offset(offset)
                    }
                    .frame(width: viewportSize.width, height: viewportSize.height)
                    .background(Color(.systemGray6))
                    .contentShape(Rectangle())
                    .clipped()
                    .gesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .global)
                            .onChanged { value in
                                let tool = viewModel.state.selectedTool
                                if tool == .move {
                                    offset.width += value.translation.width - lastOffset.width
                                    offset.height += value.translation.height - lastOffset.height
                                    lastOffset = value.translation
                                } else if tool == .pencil {
                                    let canvasPoint = screenToCanvas(globalLocation: value.location, viewportFrame: viewportFrame)
                                    if viewModel.state.currentStroke == nil {
                                        viewModel.startDrawing(at: canvasPoint)
                                    } else {
                                        viewModel.continueDrawing(to: canvasPoint)
                                    }
                                }
                            }
                            .onEnded { value in
                                let tool = viewModel.state.selectedTool
                                if tool == .move {
                                    lastOffset = .zero
                                } else if tool == .pencil {
                                    viewModel.finishDrawing()
                                } else if tool == .text {
                                    tapLocation = screenToCanvas(globalLocation: value.location, viewportFrame: viewportFrame)
                                    showingTextDialog = true
                                }
                            }
                            .simultaneously(with: MagnificationGesture()
                                .onChanged { value in
                                    guard viewModel.state.selectedTool == .move else { return }
                                    let delta = value / lastScale
                                    lastScale = value
                                    scale *= delta
                                }
                                .onEnded { _ in
                                    lastScale = 1.0
                                }
                            )
                    )
                }
            }
            
            // Floating Debug Info
            VStack {
                HStack {
                    if let last = viewModel.state.currentStroke?.points.last {
                        Text("Canvas X: \(Int(last.x)), Y: \(Int(last.y))")
                            .font(.caption.monospaced())
                            .padding(4)
                            .background(Color.black.opacity(0.6))
                            .foregroundColor(.white)
                            .cornerRadius(4)
                    }
                    Spacer()
                }
                Spacer()
            }
            .padding(.top, 120)
            .padding(.leading, 20)
            .allowsHitTesting(false)
            
            speedDialMenu
        }
        .navigationTitle("Vehicle Inspection")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Add Note", isPresented: $showingTextDialog) {
            TextField("Enter note", text: $tempText)
            Button("Add") {
                if let location = tapLocation {
                    viewModel.addAnnotation(text: tempText, at: location)
                }
                tempText = ""
            }
            Button("Cancel", role: .cancel) { tempText = "" }
        }
    }
    
    private var currentInspectionModel: Inspection {
        Inspection(
            id: viewModel.inspectionId ?? UUID(),
            date: Date(),
            vehicleType: viewModel.state.selectedVehicle.rawValue,
            strokes: viewModel.state.strokes,
            annotations: viewModel.state.annotations,
            totalNotes: viewModel.state.annotations.count
        )
    }
    
    private var headerToolbar: some View {
        VStack(spacing: 8) {
            Picker("Vehicle", selection: $viewModel.state.selectedVehicle) {
                ForEach(VehicleType.allCases) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.segmented)
            
            Picker("Tool", selection: $viewModel.state.selectedTool) {
                ForEach(DrawingTool.allCases) { tool in
                    Text(tool.rawValue).tag(tool)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding()
        .background(Color(.systemBackground))
        .shadow(radius: 2)
    }
    
    private func screenToCanvas(globalLocation: CGPoint, viewportFrame: CGRect) -> Point {
        let localX = globalLocation.x - viewportFrame.minX
        let localY = globalLocation.y - viewportFrame.minY
        let centerX = viewportFrame.width / 2
        let centerY = viewportFrame.height / 2
        let xFromCenter = localX - centerX
        let yFromCenter = localY - centerY
        let unpannedX = xFromCenter - offset.width
        let unpannedY = yFromCenter - offset.height
        let unscaledX = unpannedX / scale
        let unscaledY = unpannedY / scale
        let canvasX = unscaledX + 500
        let canvasY = unscaledY + 500
        return Point(x: canvasX, y: canvasY)
    }
    
    private var speedDialMenu: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                VStack(spacing: 16) {
                    if isMenuExpanded {
                        fabSubButton(icon: "checkmark", label: "Save", color: .green) {
                            Task { await viewModel.saveInspection() }
                        }
                        fabSubButton(icon: "arrow.uturn.backward", label: "Undo", color: .orange) {
                            viewModel.undoLastAction()
                        }
                        fabSubButton(icon: "trash", label: "Clear", color: .red) {
                            viewModel.clearAll()
                        }
                        fabSubButton(icon: "scope", label: "Reset View", color: .blue) {
                            withAnimation(.spring()) {
                                scale = 1.0
                                offset = .zero
                            }
                        }
                        
                        // PDF Export Button
                        if let pdfURL = PDFGenerator.generatePDF(from: currentInspectionModel) {
                            ShareLink(item: pdfURL) {
                                Label("Export PDF", systemImage: "doc.badge.arrow.up")
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color(.secondarySystemBackground))
                                    .cornerRadius(8)
                                    .shadow(radius: 1)
                            }
                        }
                    }
                    
                    Button(action: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                            isMenuExpanded.toggle()
                        }
                    }) {
                        Image(systemName: isMenuExpanded ? "xmark" : "plus")
                            .font(.title.bold())
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Circle().fill(Color.accentColor))
                            .shadow(radius: 4)
                            .rotationEffect(.degrees(isMenuExpanded ? 0 : 45))
                    }
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
        }
    }
    
    private func fabSubButton(icon: String, label: String, color: Color, action: @escaping () -> Void) -> some View {
        HStack {
            Text(label)
                .font(.subheadline.bold())
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)
                .shadow(radius: 1)
            
            Button(action: {
                action()
                withAnimation { isMenuExpanded = false }
            }) {
                Image(systemName: icon)
                    .font(.body.bold())
                    .foregroundColor(.white)
                    .frame(width: 45, height: 45)
                    .background(Circle().fill(color))
                    .shadow(radius: 2)
            }
        }
    }
}

struct DrawingCanvas: View {
    let strokes: [Stroke]
    let currentStroke: Stroke?
    
    var body: some View {
        Canvas { context, size in
            for stroke in strokes {
                drawStroke(stroke, in: &context)
            }
            if let current = currentStroke {
                drawStroke(current, in: &context)
            }
        }
        .frame(width: 1000, height: 1000)
    }
    
    private func drawStroke(_ stroke: Stroke, in context: inout GraphicsContext) {
        var path = Path()
        guard let first = stroke.points.first else { return }
        path.move(to: CGPoint(x: first.x, y: first.y))
        for point in stroke.points.dropFirst() {
            path.addLine(to: CGPoint(x: point.x, y: point.y))
        }
        context.stroke(path, with: .color(Color(hex: stroke.color)), lineWidth: stroke.strokeWidth)
    }
}

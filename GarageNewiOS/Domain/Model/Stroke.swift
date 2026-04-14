import Foundation
import CoreGraphics

struct Stroke: Codable, Equatable, Hashable {
    let points: [Point]
    let color: Int 
    let strokeWidth: CGFloat
}

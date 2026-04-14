import Foundation
import CoreGraphics

struct Annotation: Codable, Equatable, Hashable {
    let text: String
    let x: CGFloat
    let y: CGFloat
}

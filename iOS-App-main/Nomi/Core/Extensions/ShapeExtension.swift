import SwiftUI

extension Shape {
    public func fill<S: ShapeStyle>(_ fillContent: S,
                                    opacity: Double,
                                    strokeWidth: CGFloat,
                                    strokeColor: S) -> some View {
        ZStack {
            self.fill(fillContent).opacity(opacity)
            self.stroke(strokeColor, lineWidth: strokeWidth)
        }
    }
}

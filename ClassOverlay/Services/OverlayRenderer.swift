import SwiftUI
import UIKit

@MainActor
enum OverlayRenderer {
    /// Renders the overlay configuration to a transparent RGBA PNG (`Data`) at @3x scale.
    static func renderPNGData(for configuration: OverlayConfiguration, scale: CGFloat = 3.0) -> Data? {
        guard let image = renderUIImage(for: configuration, scale: scale) else {
            return nil
        }
        return image.pngData()
    }

    /// Renders the overlay configuration to a non-opaque `UIImage` preserving alpha transparency.
    static func renderUIImage(for configuration: OverlayConfiguration, scale: CGFloat = 3.0) -> UIImage? {
        let view = OverlayCanvasView(configuration: configuration)
            .frame(width: configuration.layout == .horizontal ? 340 : nil)
            .padding(36)
            .background(Color.clear)

        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        renderer.isOpaque = false
        renderer.proposedSize = .unspecified

        guard let cgImage = renderer.cgImage else {
            return renderer.uiImage
        }
        return UIImage(cgImage: cgImage, scale: scale, orientation: .up)
    }
}

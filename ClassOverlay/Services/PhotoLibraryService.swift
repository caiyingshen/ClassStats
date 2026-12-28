import Foundation
import Photos
import UIKit
import UniformTypeIdentifiers

enum PhotoLibraryError: LocalizedError {
    case permissionDenied
    case encodingFailed
    case saveFailed(Error)

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Photo Library access is denied. Enable \"Add Photos Only\" in Settings to save your transparent PNG."
        case .encodingFailed:
            return "Could not generate the transparent PNG image."
        case .saveFailed(let error):
            return "Could not save to Photos: \(error.localizedDescription)"
        }
    }
}

enum PhotoLibraryService {
    /// Saves raw RGBA PNG bytes directly into Photos using PHAssetCreationRequest so iOS preserves alpha transparency.
    static func saveTransparentPNG(_ pngData: Data) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw PhotoLibraryError.permissionDenied
        }

        do {
            try await PHPhotoLibrary.shared().performChanges {
                let request = PHAssetCreationRequest.forAsset()
                let options = PHAssetResourceCreationOptions()
                options.uniformTypeIdentifier = UTType.png.identifier
                options.originalFilename = suggestedFilename(studio: nil)
                request.addResource(with: .photo, data: pngData, options: options)
            }
        } catch {
            throw PhotoLibraryError.saveFailed(error)
        }
    }

    /// Copies the transparent PNG directly to the pasteboard (ideal for pasting as an Instagram Story sticker).
    static func copyTransparentPNG(_ pngData: Data) {
        UIPasteboard.general.setData(pngData, forPasteboardType: UTType.png.identifier)
    }

    /// Writes the transparent PNG to a temporary `.png` file URL for `ShareLink` / share sheet so alpha is preserved.
    static func writeTempPNGFile(_ pngData: Data, studio: StudioType) throws -> URL {
        let filename = suggestedFilename(studio: studio)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try pngData.write(to: url, options: .atomic)
        return url
    }

    private static func suggestedFilename(studio: StudioType?) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let stamp = formatter.string(from: .now)
        let prefix = studio?.filenamePrefix ?? "classstats"
        return "\(prefix)-overlay-\(stamp).png"
    }
}

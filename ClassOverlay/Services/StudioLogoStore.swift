import Foundation
import UIKit

@MainActor
final class StudioLogoStore: ObservableObject {
    static let shared = StudioLogoStore()

    @Published private(set) var logos: [StudioType: UIImage] = [:]

    private let fileManager = FileManager.default

    private init() {
        for studio in StudioType.allCases {
            if let image = loadImage(for: studio) {
                logos[studio] = image
            }
        }
    }

    func logo(for studio: StudioType) -> UIImage? {
        logos[studio]
    }

    func saveLogo(data: Data, for studio: StudioType) {
        guard let image = UIImage(data: data),
              let pngData = image.pngData(),
              let url = fileURL(for: studio) else {
            return
        }

        try? pngData.write(to: url, options: .atomic)
        logos[studio] = image
    }

    func clearLogo(for studio: StudioType) {
        if let url = fileURL(for: studio), fileManager.fileExists(atPath: url.path) {
            try? fileManager.removeItem(at: url)
        }
        logos[studio] = nil
    }

    private func loadImage(for studio: StudioType) -> UIImage? {
        guard let url = fileURL(for: studio),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        return UIImage(data: data)
    }

    private func fileURL(for studio: StudioType) -> URL? {
        guard let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        return docs.appendingPathComponent("studio-logo-\(studio.rawValue).png")
    }
}

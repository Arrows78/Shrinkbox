import Foundation
import AVFoundation
import CoreGraphics
import ImageIO

/// What a result card says about a file besides its weight: pixels, length or pages.
struct MediaInfo: Equatable, Sendable {
    var width = 0
    var height = 0
    var duration: Double?
    var pages: Int?

    var hasSize: Bool { width > 0 && height > 0 }
    /// "1920 × 1080".
    var sizeLabel: String? { hasSize ? "\(width) × \(height)" : nil }
    /// "1:05", "1:02:03" or "12 pages".
    var detailLabel: String? {
        if let d = duration, d.isFinite, d >= 0 {
            let s = Int(d.rounded())
            return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s % 3600 / 60, s % 60) : String(format: "%d:%02d", s / 60, s % 60)
        }
        if let p = pages, p > 0 { return p == 1 ? L("1 page") : L("%d pages", p) }
        return nil
    }

    /// The line under the sizes: "2880 × 1800 → 1440 × 900 · 0:12". Both sizes only when they differ.
    static func line(before: MediaInfo?, after: MediaInfo?) -> String? {
        var parts: [String] = []
        let b = before?.sizeLabel, a = after?.sizeLabel
        if let a, let b, a != b { parts.append("\(b) → \(a)") } else if let s = a ?? b { parts.append(s) }
        if let d = after?.detailLabel ?? before?.detailLabel { parts.append(d) }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

enum MediaInfoReader {
    /// Reads the header only: no image is decoded.
    static func image(_ url: URL) -> MediaInfo {
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil), let p = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any],
              let w = (p[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue, let h = (p[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue else { return MediaInfo() }
        // Orientations 5 to 8 turn the picture by a quarter: what is shown is the other way round.
        let turned = ((p[kCGImagePropertyOrientation] as? NSNumber)?.intValue ?? 1) >= 5
        return MediaInfo(width: turned ? h : w, height: turned ? w : h)
    }

    static func read(_ url: URL, kind: MediaKind) async -> MediaInfo {
        switch kind {
        case .image: return image(url)
        case .pdf:
            guard let doc = CGPDFDocument(url as CFURL) else { return MediaInfo() }
            return MediaInfo(pages: doc.numberOfPages)
        case .video, .audio:
            let asset = AVURLAsset(url: url)
            var info = MediaInfo()
            if let d = try? await asset.load(.duration) { let s = CMTimeGetSeconds(d); if s.isFinite { info.duration = s } }
            if kind == .video, let t = try? await asset.loadTracks(withMediaType: .video).first,
               let size = try? await t.load(.naturalSize), let transform = try? await t.load(.preferredTransform) {
                let r = CGRect(origin: .zero, size: size).applying(transform)
                info.width = Int(abs(r.width).rounded()); info.height = Int(abs(r.height).rounded())
            }
            return info
        }
    }
}

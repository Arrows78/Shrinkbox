import CoreGraphics
import Testing
@testable import Shrinkbox

@Suite("Quantizer")
struct QuantizerTests {
    /// A smooth gradient with many distinct colours.
    private func gradient(alpha: Bool = false, size: Int = 48) -> CGImage {
        let info = (alpha ? CGImageAlphaInfo.premultipliedLast : CGImageAlphaInfo.noneSkipLast).rawValue
        let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: info)!
        for y in 0..<size {
            for x in 0..<size {
                ctx.setFillColor(red: CGFloat(x) / CGFloat(size), green: CGFloat(y) / CGFloat(size), blue: CGFloat(x + y) / CGFloat(2 * size), alpha: 1)
                ctx.fill(CGRect(x: x, y: y, width: 1, height: 1))
            }
        }
        return ctx.makeImage()!
    }

    @Test func paletteSizeShrinksWithCompression() {
        #expect(Quantizer.colors(for: .value(10), aggressive: false) == 256)
        #expect(Quantizer.colors(for: .value(40), aggressive: false) == 128)
        #expect(Quantizer.colors(for: .value(70), aggressive: false) == 64)
        #expect(Quantizer.colors(for: .value(90), aggressive: false) == 32)
    }

    @Test func aggressiveNeverKeepsMoreColours() {
        for n in stride(from: 5, through: 100, by: 5) {
            #expect(Quantizer.colors(for: .value(n), aggressive: true) <= Quantizer.colors(for: .value(n), aggressive: false))
        }
    }

    @Test func quantizesAnOpaqueImageToAnIndexedCopy() throws {
        let image = gradient()
        let out = try #require(Quantizer.quantize(image, colors: 16, dither: true))
        #expect(out.width == image.width && out.height == image.height)
        #expect(out.bitsPerPixel == 8)
    }

    @Test func refusesTransparency() {
        #expect(Quantizer.quantize(gradient(alpha: true), colors: 16, dither: false) == nil)
    }
}

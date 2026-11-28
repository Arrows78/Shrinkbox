import Foundation
import CoreGraphics

/// Measures how densely the images of a PDF are drawn, so the automatic level can pick a resolution that
/// suits the file instead of one fixed value.
enum PDFDensity {
    /// Walks the content stream of a page and keeps the graphics state, to know the size an image is drawn at.
    private final class State {
        var stack: [CGAffineTransform] = []
        var ctm = CGAffineTransform.identity
        var xobjects: CGPDFDictionaryRef?
        var best = 0.0
        var images = 0
        func reset(_ xo: CGPDFDictionaryRef?) { stack = []; ctm = .identity; xobjects = xo }
    }

    /// The highest resolution in dpi at which an image is drawn on the first `maxPages` pages, or nil when no
    /// image was found. Images inside form XObjects are not followed: for those the answer is nil, not a guess.
    static func maxSourceDPI(_ url: URL, maxPages: Int = 40) -> Int? {
        guard let doc = CGPDFDocument(url as CFURL), doc.numberOfPages > 0 else { return nil }
        if doc.isEncrypted && !doc.unlockWithPassword("") { return nil }
        guard let table = CGPDFOperatorTableCreate() else { return nil }
        defer { CGPDFOperatorTableRelease(table) }
        CGPDFOperatorTableSetCallback(table, "q") { _, info in
            guard let info else { return }
            let s = Unmanaged<State>.fromOpaque(info).takeUnretainedValue(); s.stack.append(s.ctm)
        }
        CGPDFOperatorTableSetCallback(table, "Q") { _, info in
            guard let info else { return }
            let s = Unmanaged<State>.fromOpaque(info).takeUnretainedValue(); if let t = s.stack.popLast() { s.ctm = t }
        }
        CGPDFOperatorTableSetCallback(table, "cm") { scanner, info in
            guard let info else { return }
            let s = Unmanaged<State>.fromOpaque(info).takeUnretainedValue()
            var v = [CGPDFReal](repeating: 0, count: 6)
            for i in (0..<6).reversed() { guard CGPDFScannerPopNumber(scanner, &v[i]) else { return } }
            s.ctm = CGAffineTransform(a: v[0], b: v[1], c: v[2], d: v[3], tx: v[4], ty: v[5]).concatenating(s.ctm)
        }
        CGPDFOperatorTableSetCallback(table, "Do") { scanner, info in
            guard let info else { return }
            let s = Unmanaged<State>.fromOpaque(info).takeUnretainedValue()
            var name: UnsafePointer<Int8>?
            guard CGPDFScannerPopName(scanner, &name), let name, let xo = s.xobjects else { return }
            var stream: CGPDFStreamRef?
            guard CGPDFDictionaryGetStream(xo, name, &stream), let stream, let dict = CGPDFStreamGetDictionary(stream) else { return }
            var subtype: UnsafePointer<Int8>?
            guard CGPDFDictionaryGetName(dict, "Subtype", &subtype), let subtype, String(cString: subtype) == "Image" else { return }
            var w: CGPDFInteger = 0, h: CGPDFInteger = 0
            guard CGPDFDictionaryGetInteger(dict, "Width", &w), CGPDFDictionaryGetInteger(dict, "Height", &h), w > 0, h > 0 else { return }
            // The image fills the unit square: its size on the page is the length of the transformed sides.
            let widthPt = hypot(s.ctm.a, s.ctm.b), heightPt = hypot(s.ctm.c, s.ctm.d)
            guard widthPt > 1, heightPt > 1 else { return }
            s.images += 1
            s.best = max(s.best, Double(w) / (widthPt / 72), Double(h) / (heightPt / 72))
        }

        let state = State()
        let info = Unmanaged.passUnretained(state).toOpaque()
        for i in 1...min(doc.numberOfPages, maxPages) {
            guard let page = doc.page(at: i) else { continue }
            let stream = CGPDFContentStreamCreateWithPage(page)
            defer { CGPDFContentStreamRelease(stream) }
            state.reset(xobjects(of: page))
            let scanner = CGPDFScannerCreate(stream, table, info)
            CGPDFScannerScan(scanner)
            CGPDFScannerRelease(scanner)
        }
        return state.images > 0 ? Int(state.best.rounded()) : nil
    }

    /// The XObject dictionary of a page, looked up through its parents because resources can be inherited.
    private static func xobjects(of page: CGPDFPage) -> CGPDFDictionaryRef? {
        var node = page.dictionary
        while let d = node {
            var res: CGPDFDictionaryRef?
            if CGPDFDictionaryGetDictionary(d, "Resources", &res), let res {
                var xo: CGPDFDictionaryRef?
                return CGPDFDictionaryGetDictionary(res, "XObject", &xo) ? xo : nil
            }
            var parent: CGPDFDictionaryRef?
            node = CGPDFDictionaryGetDictionary(d, "Parent", &parent) ? parent : nil
        }
        return nil
    }

    /// The resolution for the automatic level: two thirds of the densest image, at most 150 dpi, at least 72, taken
    /// from the usual choices. Without a measure it stays at 150.
    static func adaptiveDPI(sourceMax: Int?) -> Int {
        guard let s = sourceMax, s > 0 else { return 150 }
        let wanted = min(150.0, Double(s) * 2 / 3)
        return PDFEngine.dpiChoices.first { Double($0) <= wanted && $0 >= 72 } ?? 72
    }
}

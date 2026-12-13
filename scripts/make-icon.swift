import AppKit
import Foundation

// Run from the repository root. Use the wider opening at 16 and 32 pixels.
let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let iconset = root.appendingPathComponent("build/Afterglow.iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = points * scale
        let artwork = pixels <= 32 ? "Small" : "Icon"
        let file = root.appendingPathComponent("resources/Afterglow-\(artwork).svg")
        let source = try String(contentsOf: file, encoding: .utf8)
        // Leave the same transparent margin around all Mac icon sizes.
        let inset = source.replacingOccurrences(of: "viewBox=\"0 0 100 100\"", with: "viewBox=\"-9 -9 118 118\"")
        guard source != inset, let icon = NSImage(data: Data(inset.utf8)),
              let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
                bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let gc = NSGraphicsContext(bitmapImageRep: rep) else { fatalError("Cannot render \(file.path)") }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = gc
        gc.imageInterpolation = .high
        icon.draw(in: NSRect(x: 0, y: 0, width: pixels, height: pixels))
        NSGraphicsContext.restoreGraphicsState()
        guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Cannot encode icon") }
        let suffix = scale == 2 ? "@2x" : ""
        try data.write(to: iconset.appendingPathComponent("icon_\(points)x\(points)\(suffix).png"))
    }
}
print(iconset.path)

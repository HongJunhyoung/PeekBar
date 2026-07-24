#!/usr/bin/env swift
import AppKit
import CoreGraphics

// Draws the PeekBar glyph (3 squares + bar) into an image of the given size.
// `template` = true renders black-on-clear for menu bar template use.
func drawIcon(size: CGFloat, template: Bool) -> NSImage {
    let img = NSImage(size: NSSize(width: size, height: size))
    img.lockFocus()
    let ctx = NSGraphicsContext.current!.cgContext

    if !template {
        // Rounded-rect app icon background with subtle gradient
        let inset: CGFloat = size * 0.08
        let rect = CGRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
        let radius = size * 0.225  // macOS Big Sur squircle ratio
        let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
        ctx.addPath(path)
        ctx.clip()

        let colors = [
            NSColor(calibratedRed: 0.18, green: 0.20, blue: 0.24, alpha: 1).cgColor,
            NSColor(calibratedRed: 0.08, green: 0.09, blue: 0.12, alpha: 1).cgColor
        ] as CFArray
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                  colors: colors, locations: [0, 1])!
        ctx.drawLinearGradient(gradient,
                               start: CGPoint(x: 0, y: size),
                               end: CGPoint(x: 0, y: 0),
                               options: [])
    }

    // Glyph geometry — centered within the icon square
    let fg = template ? NSColor.black : NSColor.white
    fg.setFill()

    let glyphArea = template ? size : size * 0.56
    let origin = (size - glyphArea) / 2

    let rectW = glyphArea * 0.25
    let rectH = glyphArea * 0.22
    let gap = glyphArea * 0.08
    let totalW = rectW * 3 + gap * 2
    let startX = origin + (glyphArea - totalW) / 2
    let topY = origin + glyphArea * 0.58

    let corner = rectW * 0.18
    for i in 0..<3 {
        let x = startX + CGFloat(i) * (rectW + gap)
        let r = CGRect(x: x, y: topY, width: rectW, height: rectH)
        NSBezierPath(roundedRect: r, xRadius: corner, yRadius: corner).fill()
    }

    let barH = glyphArea * 0.09
    let barY = topY - barH - glyphArea * 0.09
    let barR = barH * 0.4
    NSBezierPath(roundedRect: CGRect(x: startX, y: barY, width: totalW, height: barH),
                 xRadius: barR, yRadius: barR).fill()

    img.unlockFocus()
    return img
}

func savePNG(_ image: NSImage, to path: String) throws {
    guard let tiff = image.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let png = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "icon", code: 1)
    }
    try png.write(to: URL(fileURLWithPath: path))
}

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
let iconset = "\(outDir)/AppIcon.iconset"
try? FileManager.default.createDirectory(atPath: iconset, withIntermediateDirectories: true)

struct Size { let px: Int; let name: String }
let sizes: [Size] = [
    Size(px: 16,   name: "icon_16x16.png"),
    Size(px: 32,   name: "icon_16x16@2x.png"),
    Size(px: 32,   name: "icon_32x32.png"),
    Size(px: 64,   name: "icon_32x32@2x.png"),
    Size(px: 128,  name: "icon_128x128.png"),
    Size(px: 256,  name: "icon_128x128@2x.png"),
    Size(px: 256,  name: "icon_256x256.png"),
    Size(px: 512,  name: "icon_256x256@2x.png"),
    Size(px: 512,  name: "icon_512x512.png"),
    Size(px: 1024, name: "icon_512x512@2x.png"),
]
for s in sizes {
    let img = drawIcon(size: CGFloat(s.px), template: false)
    try savePNG(img, to: "\(iconset)/\(s.name)")
    print("wrote \(s.name)")
}

// Menu bar template PNGs (1x + 2x), 18x16 pt
let mb1 = drawIcon(size: 18, template: true)
let mb2 = drawIcon(size: 36, template: true)
try savePNG(mb1, to: "\(outDir)/MenuBarIconTemplate.png")
try savePNG(mb2, to: "\(outDir)/MenuBarIconTemplate@2x.png")
print("wrote menu bar templates")

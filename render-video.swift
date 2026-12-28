import AppKit
import AVFoundation
import CoreText
import CoreVideo
import Foundation

let width = 1080
let height = 1920
let frameRate = 30
let duration = 45
let outputURL = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "wedding-invitation.mp4")
let assetDirectory = URL(fileURLWithPath: "assets", isDirectory: true)
let imageNames = ["wedding-01.jpg", "wedding-02.jpg", "wedding-03.jpg"]

let photos: [CGImage] = try imageNames.map { name in
    let url = assetDirectory.appendingPathComponent(name)
    guard let image = NSImage(contentsOf: url)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        throw NSError(domain: "WeddingVideo", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unable to read \(url.path)"])
    }
    return image
}

struct Slide {
    let start: Double
    let photo: Int
    let kicker: String
    let lines: [(String, CGFloat, CGFloat, Bool)]
}

let slides: [Slide] = [
    Slide(start: 0, photo: 0, kicker: "A SACRED CELEBRATION", lines: [
        ("You're Invited", 78, 1275, false),
        ("Raj Milton  &  Albetina Vijaya Ruby", 42, 1370, true),
        ("06 JANUARY 2027  ·  11 JANUARY 2027", 28, 1475, true)
    ]),
    Slide(start: 6, photo: 2, kicker: "TOGETHER WITH THEIR FAMILIES", lines: [
        ("Raj Milton", 82, 1280, false),
        ("&", 55, 1365, true),
        ("Albetina Vijaya Ruby", 76, 1460, false),
        ("Pas. R. Raj Milton, MCA, M.A.B.S.  ·  F. Albetina Vijaya Ruby, B.E., ECE", 24, 1550, true)
    ]),
    Slide(start: 13, photo: 0, kicker: "THE WEDDING CEREMONY", lines: [
        ("Wednesday, 06 January 2027", 52, 1280, false),
        ("4:30 PM onwards", 36, 1365, true),
        ("TTDC Beach Resort Complex", 42, 1450, false),
        ("Mahabalipuram, Tamil Nadu", 31, 1530, true)
    ]),
    Slide(start: 20, photo: 1, kicker: "OUR STORY", lines: [
        ("A beautiful journey", 70, 1280, false),
        ("begins with grace.", 70, 1365, false),
        ("A moment to treasure", 35, 1470, true)
    ]),
    Slide(start: 27, photo: 2, kicker: "A JOYFUL GATHERING", lines: [
        ("Grand Wedding Reception", 65, 1280, false),
        ("Monday, 11 January 2027  ·  10:00 AM", 31, 1370, true),
        ("Sadhana Mahal", 55, 1460, false),
        ("No. 32, Varichikudi, Karaikal – 609609", 29, 1540, true)
    ]),
    Slide(start: 34, photo: 0, kicker: "JOIN US", lines: [
        ("The way to our celebration", 65, 1280, false),
        ("TTDC Beach Resort Complex", 37, 1380, false),
        ("Mahabalipuram, Tamil Nadu", 29, 1435, true),
        ("Sadhana Mahal · Varichikudi, Karaikal", 35, 1515, false),
        ("Puducherry, India", 29, 1570, true)
    ]),
    Slide(start: 40, photo: 2, kicker: "A PROMISE, A PRAYER, A LIFETIME", lines: [
        ("Two Hearts, One Promise,", 65, 1280, false),
        ("One Beautiful Journey.", 65, 1360, false),
        ("We can't wait to celebrate with you!", 35, 1465, true),
        ("With love, Raj Milton & Albetina Vijaya Ruby", 31, 1545, true)
    ])
]

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(red: red, green: green, blue: blue, alpha: alpha)
}

let forest = color(16.0 / 255, 37.0 / 255, 28.0 / 255)
let ivory = color(1, 0.992, 0.96)
let champagne = color(0.84, 0.745, 0.54)

func topRect(_ x: CGFloat, _ top: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
    CGRect(x: x, y: CGFloat(height) - top - h, width: w, height: h)
}

func drawCentered(_ text: String, size: CGFloat, top: CGFloat, context: CGContext, italic: Bool) {
    let font = CTFontCreateWithName((italic ? "Georgia-Italic" : "Georgia") as CFString, size, nil)
    let attributes: [CFString: Any] = [
        kCTFontAttributeName: font,
        kCTForegroundColorAttributeName: italic ? champagne : ivory,
        kCTKernAttributeName: italic ? 1.2 : 0.4
    ]
    let attributed = CFAttributedStringCreate(nil, text as CFString, attributes as CFDictionary)!
    let line = CTLineCreateWithAttributedString(attributed)
    let textWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
    context.textPosition = CGPoint(x: (CGFloat(width) - textWidth) / 2, y: CGFloat(height) - top - size)
    CTLineDraw(line, context)
}

func drawSlide(_ slide: Slide, opacity: CGFloat, context: CGContext) {
    context.saveGState()
    context.setAlpha(opacity)

    context.draw(photos[slide.photo], in: topRect(170, 105, 740, 1110))
    context.setStrokeColor(champagne)
    context.setLineWidth(2)
    context.stroke(topRect(150, 85, 780, 1150))
    context.setStrokeColor(color(0.84, 0.745, 0.54, 0.38))
    context.setLineWidth(1)
    context.stroke(topRect(164, 99, 752, 1122))

    context.saveGState()
    context.setShadow(offset: .zero, blur: 18, color: champagne)
    drawCentered("†", size: 58, top: 1230, context: context, italic: true)
    context.restoreGState()

    drawCentered(slide.kicker, size: 23, top: 1300, context: context, italic: true)
    for (text, size, top, italic) in slide.lines {
        drawCentered(text, size: size, top: top + 60, context: context, italic: italic)
    }

    context.setStrokeColor(champagne)
    context.setLineWidth(1)
    context.stroke(topRect(35, 35, CGFloat(width - 70), CGFloat(height - 70)))
    context.restoreGState()
}

if FileManager.default.fileExists(atPath: outputURL.path) {
    try FileManager.default.removeItem(at: outputURL)
}

let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
let videoSettings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: width,
    AVVideoHeightKey: height,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 7_000_000,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
    ]
]
let input = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
input.expectsMediaDataInRealTime = false
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
    kCVPixelBufferWidthKey as String: width,
    kCVPixelBufferHeightKey as String: height,
    kCVPixelBufferCGImageCompatibilityKey as String: true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
])
guard writer.canAdd(input) else { throw writer.error ?? NSError(domain: "WeddingVideo", code: 2) }
writer.add(input)
writer.shouldOptimizeForNetworkUse = true
writer.startWriting()
writer.startSession(atSourceTime: .zero)

guard let pool = adaptor.pixelBufferPool else {
    throw NSError(domain: "WeddingVideo", code: 3, userInfo: [NSLocalizedDescriptionKey: "Unable to create video pixel buffer pool"])
}

let totalFrames = duration * frameRate
for frame in 0..<totalFrames {
    while !input.isReadyForMoreMediaData { Thread.sleep(forTimeInterval: 0.002) }
    var optionalBuffer: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(nil, pool, &optionalBuffer)
    guard let buffer = optionalBuffer else { throw NSError(domain: "WeddingVideo", code: 4) }
    CVPixelBufferLockBaseAddress(buffer, [])
    guard let address = CVPixelBufferGetBaseAddress(buffer),
          let context = CGContext(
            data: address,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
          ) else {
        CVPixelBufferUnlockBaseAddress(buffer, [])
        throw NSError(domain: "WeddingVideo", code: 5)
    }

    context.setFillColor(forest)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    let time = Double(frame) / Double(frameRate)
    let index = slides.lastIndex(where: { time >= $0.start }) ?? 0
    let current = slides[index]
    let transitionLength = 0.65
    if index > 0 && time - current.start < transitionLength {
        let progress = CGFloat((time - current.start) / transitionLength)
        drawSlide(slides[index - 1], opacity: 1 - progress, context: context)
        drawSlide(current, opacity: progress, context: context)
    } else {
        drawSlide(current, opacity: 1, context: context)
    }

    let presentationTime = CMTime(value: Int64(frame), timescale: Int32(frameRate))
    if !adaptor.append(buffer, withPresentationTime: presentationTime) {
        CVPixelBufferUnlockBaseAddress(buffer, [])
        throw writer.error ?? NSError(domain: "WeddingVideo", code: 6)
    }
    CVPixelBufferUnlockBaseAddress(buffer, [])
}

input.markAsFinished()
let finished = DispatchSemaphore(value: 0)
writer.finishWriting { finished.signal() }
finished.wait()
guard writer.status == .completed else { throw writer.error ?? NSError(domain: "WeddingVideo", code: 7) }
print("Created \(outputURL.path) · \(width)×\(height) · \(frameRate) fps · \(duration) seconds")

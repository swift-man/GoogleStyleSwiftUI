import SwiftUI
import Testing
@testable import GoogleStyleSwiftUI

@MainActor
struct GSInputLayoutBoundaryTests {
  @Test
  func collapsedLabelReservesPaddingOnBothSides() throws {
    let image = try dateField(floating: false, labelHeight: 40)
    #expect(image.height == 64)
    try expectPixel(in: image, x: 20, y: 11, is: .white)
    try expectPixel(in: image, x: 20, y: 12, is: .black)
    try expectPixel(in: image, x: 20, y: 51, is: .black)
    try expectPixel(in: image, x: 20, y: 52, is: .white)
  }

  @Test
  func floatingMaskCoversOnlyTheBorderInsideTheField() throws {
    let image = try dateField(labelHeight: 24)
    #expect(image.height == 52)
    // The field starts at y = 12. The clear label lets us sample the mask beneath it.
    try expectPixel(in: image, x: 20, y: 6, is: .black)
    try expectPixel(in: image, x: 20, y: 13, is: .white)
    try expectPixel(in: image, x: 4, y: 13, is: .black)
    // The 160-point field leaves 11 points of exposed border at each end.
    try expectPixel(in: image, x: 148, y: 13, is: .white)
    try expectPixel(in: image, x: 149, y: 13, is: .black)
    try expectPixel(in: image, x: 155, y: 13, is: .black)
    try expectPixel(in: image, x: 20, y: 26, is: .white)
  }

  @Test
  func tallLabelMovesAboveTheFieldWithoutAMask() throws {
    let image = try dateField(labelHeight: 25)
    #expect(image.height == 25 + 4 + 40)
    try expectPixel(in: image, x: 20, y: 30, is: .black)
  }

  @Test
  func accessibilitySizeSeparatesEvenAShortLabel() throws {
    let image = try dateField(labelHeight: 20, accessibilitySize: true)
    #expect(image.height == 20 + 4 + 40)
    try expectPixel(in: image, x: 20, y: 25, is: .black)
  }

  @Test
  func narrowStackSeparatesAnOtherwiseShortLabel() throws {
    // The sibling takes 40 points, leaving only 80 for the label and its insets.
    let image = try dateField(labelHeight: 20, stackWidth: 120)
    #expect(image.width == 120)
    #expect(image.height == 20 + 4 + 40)
    try expectPixel(in: image, x: 20, y: 25, is: .black)
    try expectPixel(in: image, x: 85, y: 30, is: .white)
  }

  private func dateField(floating: Bool = true, labelHeight: CGFloat,
                         stackWidth: CGFloat = 200, accessibilitySize: Bool = false) throws -> CGImage {
    let content = HStack(spacing: 0) {
      GSDateFieldLayout(floating: floating, accessibilitySize: accessibilitySize) {
        Color.white.frame(minHeight: 40)
          .overlay(alignment: .top) { Color.black.frame(height: 3) }
        Color.white
        (floating ? Color.clear : Color.black).frame(idealWidth: 80).frame(height: labelHeight)
      }
      .frame(maxWidth: .infinity)
      Color.white.frame(width: 40, height: 10)
    }
    .background(Color.black)
    .environment(\.layoutDirection, .leftToRight)
    let renderer = ImageRenderer(content: content)
    renderer.proposedSize = ProposedViewSize(width: stackWidth, height: nil)

    // Draw at one pixel per point into a CPU bitmap on runners without Metal.
    var result: CGImage?
    renderer.render { size, draw in
      guard let context = CGContext(data: nil, width: Int(size.width.rounded(.up)),
                                    height: Int(size.height.rounded(.up)), bitsPerComponent: 8,
                                    bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
      draw(context)
      result = context.makeImage()
    }
    return try #require(result)
  }

  private enum PixelColor { case white, black }

  private func expectPixel(in image: CGImage, x: Int, y: Int, is expected: PixelColor,
                           sourceLocation: SourceLocation = #_sourceLocation) throws {
    let rect = CGRect(x: CGFloat(x), y: CGFloat(y), width: 1, height: 1)
    let pixel = try #require(image.cropping(to: rect), sourceLocation: sourceLocation)
    let context = try #require(CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8,
                                         bytesPerRow: 1, space: CGColorSpaceCreateDeviceGray(),
                                         bitmapInfo: CGImageAlphaInfo.none.rawValue),
                               sourceLocation: sourceLocation)
    context.draw(pixel, in: CGRect(x: 0, y: 0, width: 1, height: 1))
    let data = try #require(context.data, sourceLocation: sourceLocation)
    let brightness = data.load(as: UInt8.self)
    #expect(expected == .white ? brightness > 240 : brightness < 15,
            "Pixel (\(x), \(y)) expected \(expected), brightness: \(brightness)", sourceLocation: sourceLocation)
  }

  #if os(macOS)
  @Test(arguments: [
    (nil, 300, 200), (250, 300, 200), (140, 300, 140),
    (30, 300, 60), (0, 300, 60), (180, 100, 100)
  ] as [(CGFloat?, CGFloat, CGFloat)])
  func textViewRespectsParentHeightWithoutClippingTheMinimum(
    proposal: CGFloat?, ideal: CGFloat, expected: CGFloat
  ) throws {
    let renderer = ImageRenderer(content: GSTextViewHeightLayout(limit: 200) {
      Color.black.frame(minHeight: 60, idealHeight: ideal)
    })
    renderer.proposedSize = ProposedViewSize(width: 180, height: proposal)
    var measuredHeight: CGFloat?
    renderer.render { size, _ in measuredHeight = size.height }
    #expect(measuredHeight == expected)
  }
  #endif
}

import SwiftUI
import Testing
@testable import GoogleStyleSwiftUI

@MainActor
struct GSInputLayoutBoundaryTests {
  @Test
  func collapsedLabelReservesPaddingOnBothSides() throws {
    let image = try dateField(floating: false, labelHeight: 40)
    #expect(image.height == 64)
  }

  @Test
  func floatingMaskCoversOnlyTheBorderInsideTheField() throws {
    let image = try dateField(labelHeight: 24)
    #expect(image.height == 52)
    // The field starts at y = 12. The clear label lets us sample the mask beneath it.
    try expectWhitePixel(in: image, x: 20, y: 6, white: false)
    try expectWhitePixel(in: image, x: 20, y: 13, white: true)
    try expectWhitePixel(in: image, x: 4, y: 13, white: false)
    try expectWhitePixel(in: image, x: 20, y: 26, white: true)
  }

  @Test
  func tallLabelMovesAboveTheFieldWithoutAMask() throws {
    let image = try dateField(labelHeight: 25)
    #expect(image.height == 25 + 4 + 40)
    try expectWhitePixel(in: image, x: 20, y: 30, white: false)
  }

  @Test
  func narrowStackSeparatesAnOtherwiseShortLabel() throws {
    // The sibling takes 40 points, leaving only 80 for the label and its insets.
    let image = try dateField(labelHeight: 20, stackWidth: 120)
    #expect(image.width == 120)
    #expect(image.height == 20 + 4 + 40)
    try expectWhitePixel(in: image, x: 20, y: 25, white: false)
    try expectWhitePixel(in: image, x: 85, y: 30, white: true)
  }

  private func dateField(floating: Bool = true, labelHeight: CGFloat,
                         stackWidth: CGFloat = 200) throws -> CGImage {
    let content = HStack(spacing: 0) {
      GSDateFieldLayout(floating: floating, accessibilitySize: false) {
        Color.white.frame(height: 40)
          .overlay(alignment: .top) { Color.black.frame(height: 3) }
        Color.white
        Color.clear.frame(idealWidth: 80).frame(height: labelHeight)
      }
      .frame(maxWidth: .infinity)
      Color.white.frame(width: 40, height: 10)
    }
    .background(Color.black)
    .environment(\.layoutDirection, .leftToRight)
    let renderer = ImageRenderer(content: content)
    renderer.proposedSize = ProposedViewSize(width: stackWidth, height: nil)
    return try #require(renderer.cgImage)
  }

  private func expectWhitePixel(in image: CGImage, x: Int, y: Int, white: Bool) throws {
    let pixel = try #require(image.cropping(to: CGRect(x: CGFloat(x), y: CGFloat(y), width: 1, height: 1)))
    let context = try #require(CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8,
                                         bytesPerRow: 1, space: CGColorSpaceCreateDeviceGray(),
                                         bitmapInfo: CGImageAlphaInfo.none.rawValue))
    context.draw(pixel, in: CGRect(x: 0, y: 0, width: 1, height: 1))
    let data = try #require(context.data)
    let brightness = data.load(as: UInt8.self)
    #expect(white ? brightness > 240 : brightness < 15)
  }

  #if os(macOS)
  @Test
  func textViewRespectsParentHeightWithoutClippingTheMinimum() throws {
    let renderer = ImageRenderer(content: GSTextViewHeightLayout(limit: 200) {
      Color.black.frame(minHeight: 60, idealHeight: 300)
    })
    let cases: [(CGFloat?, Int)] = [(nil, 200), (140, 140), (30, 60), (0, 60)]
    for (proposal, expected) in cases {
      renderer.proposedSize = ProposedViewSize(width: 180, height: proposal)
      let image = try #require(renderer.cgImage)
      #expect(image.height == expected)
    }
  }
  #endif
}

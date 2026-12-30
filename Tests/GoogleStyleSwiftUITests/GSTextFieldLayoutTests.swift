#if os(iOS)
import SwiftUI
import Testing
import UIKit
@testable import GoogleStyleSwiftUI

@MainActor
struct GSTextFieldLayoutTests {
  @Test(arguments: [DynamicTypeSize.large, .xxxLarge, .accessibility1, .accessibility5], [false, true])
  func fieldHasRoomForOneLine(size: DynamicTypeSize, isSecure: Bool) throws {
    let height = fittingHeight(FieldHost(isSecure: isSecure), size: size)
    let line = fittingHeight(Text(verbatim: "가Ag"), size: size)
    // 접근성 크기에서는 라벨이 입력창 위에 따로 놓이므로, 그 높이를 빼고 비교합니다.
    let label = size.isAccessibilitySize
      ? fittingHeight(Text(verbatim: "닉네임").font(.caption), size: size)
      : 0
    // 입력 글자의 위아래 여백은 10씩입니다.
    #expect(height - label + 1 >= line + 20)
  }

  @Test(arguments: [false, true])
  func defaultSizeKeepsTheOriginalHeight(isSecure: Bool) {
    #expect(abs(fittingHeight(FieldHost(isSecure: isSecure), size: .large) - 55) < 1)
  }

  @Test
  func longErrorMessageWrapsInsteadOfBeingCut() {
    let short = fittingHeight(FieldHost(errorMessage: "짧은 오류"), size: .large)
    let long = fittingHeight(
      FieldHost(errorMessage: "닉네임은 앞뒤 공백을 제거한 뒤 1~20자로 입력해 주세요. 다른 닉네임을 입력해 주세요."),
      size: .large)
    #expect(long > short + 10)
  }

  /// 힌트의 왼쪽 여백 17과 오른쪽 여백 15를 뺀 너비에서 줄을 바꿔야 테두리를 넘지 않습니다.
  @Test
  func editingPlaceholderWrapsInsideTheBorder() {
    func width(_ text: String) -> CGFloat {
      UIHostingController(rootView: Text(verbatim: text).environment(\.dynamicTypeSize, .large))
        .sizeThatFits(in: CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude)).width
    }
    var hint = "1"
    while width(hint) <= 320 - 17 - 15 { hint += "1" }
    let line = fittingHeight(Text(verbatim: "1"), size: .large)
    let height = fittingHeight(
      GSEditingPlaceholder(text: .constant(""), editingPlaceholder: hint, offsetY: .constant(.top)),
      size: .large)
    #expect(height > line * 1.5)
  }

  /// 호출자가 큰 글꼴을 쓰면 입력창이 높아집니다. 라벨은 그때도 위쪽 테두리에 걸쳐야 합니다.
  @Test(arguments: [CGFloat(17), 60])
  func floatingLabelStaysOnTheTopBorder(fontSize: CGFloat) throws {
    let inset: CGFloat = 120
    // GSSecureField 는 배경색을 라벨 뒤에만 칠하므로 라벨의 위치를 색으로 찾을 수 있습니다.
    let rows = try redRows(
      FieldHost(isSecure: true, background: Color(red: 1, green: 0, blue: 0))
        .font(.system(size: fontSize))
        .environment(\.dynamicTypeSize, .large)
        .padding(inset)
        .background(Color.white))
    let label = try #require(rows)
    #expect(abs((label.lowerBound + label.upperBound) / 2 - inset) < 2)
  }

  private func redRows(_ view: some View) throws -> ClosedRange<CGFloat>? {
    let size = CGSize(width: 320, height: 400)
    let controller = UIHostingController(
      rootView: view.frame(width: size.width, height: size.height, alignment: .top).ignoresSafeArea())
    let window = UIWindow(frame: CGRect(origin: .zero, size: size))
    window.rootViewController = controller
    window.isHidden = false
    defer { window.isHidden = true }
    window.layoutIfNeeded()

    let width = Int(size.width), height = Int(size.height)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
      window.layer.render(in: context.cgContext)
    }
    var pixels = [UInt8](repeating: 0, count: width * height * 4)
    let cgImage = try #require(image.cgImage)
    try pixels.withUnsafeMutableBytes { buffer in
      let context = try #require(CGContext(
        data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
      context.draw(cgImage, in: CGRect(origin: .zero, size: size))
    }
    let rows = (0..<height).filter { row in
      (0..<width).contains { column in
        let index = (row * width + column) * 4
        return pixels[index] > 200 && pixels[index + 1] < 60 && pixels[index + 2] < 60
      }
    }
    guard let first = rows.first, let last = rows.last else { return nil }
    return CGFloat(first)...CGFloat(last + 1)
  }

  private func fittingHeight(_ view: some View, size: DynamicTypeSize) -> CGFloat {
    UIHostingController(rootView: view.environment(\.dynamicTypeSize, size))
      .sizeThatFits(in: CGSize(width: 320, height: CGFloat.greatestFiniteMagnitude)).height
  }
}

private struct FieldHost: View {
  var isSecure = false
  var errorMessage = ""
  var background = Color.white
  @FocusState private var focused: Bool

  var body: some View {
    if isSecure {
      GSSecureField(text: .constant("Hello"), placeholder: "비밀번호",
                    isFocused: $focused, errorMessage: .constant(errorMessage), background: background)
    } else {
      GSTextField(text: .constant("Hello"), placeholder: "닉네임",
                  isFocused: $focused, errorMessage: .constant(errorMessage))
    }
  }
}
#endif

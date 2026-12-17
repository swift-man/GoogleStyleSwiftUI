#if os(macOS)
import AppKit
import SwiftUI
import XCTest
@testable import GoogleStyleSwiftUI

// Apps size container-backed inputs from GSInputContainerMetrics, so the
// padding the inputs really add has to stay equal to it.
@MainActor
final class GSInputContainerMetricsTests: XCTestCase {
  func testContainerAddsThePublishedPaddingAroundItsContent() {
    let content = CGSize(width: 100, height: 40)
    let size = fittingSize(Color.clear.frame(width: content.width, height: content.height)
      .modifier(GSInputContainerModifier(background: .red)))

    XCTAssertEqual(size.width, content.width + GSInputContainerMetrics.horizontalPadding * 2, accuracy: 0.5)
    XCTAssertEqual(size.height, content.height + GSInputContainerMetrics.verticalPadding * 2, accuracy: 0.5)
  }

  func testTextViewGrowsByThePublishedVerticalPaddingWithAContainer() {
    let plain = fittingSize(Editor(containerBackground: nil).frame(width: 300))
    let contained = fittingSize(Editor(containerBackground: .red).frame(width: 300))

    XCTAssertEqual(contained.height - plain.height, GSInputContainerMetrics.verticalPadding * 2, accuracy: 0.5)
  }

  private func fittingSize(_ view: some View) -> CGSize {
    let host = NSHostingView(rootView: view)
    host.layoutSubtreeIfNeeded()
    return host.fittingSize
  }
}

private struct Editor: View {
  let containerBackground: Color?
  @FocusState private var isFocused: Bool
  @State private var text = ""
  @State private var errorMessage = ""

  var body: some View {
    GSTextView(text: $text, placeholder: "Label", isFocused: $isFocused,
               errorMessage: $errorMessage, containerBackground: containerBackground)
  }
}
#endif

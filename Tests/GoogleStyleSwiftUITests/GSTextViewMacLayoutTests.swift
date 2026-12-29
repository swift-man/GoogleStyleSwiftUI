#if os(macOS)
import AppKit
import SwiftUI
import XCTest
@testable import GoogleStyleSwiftUI

@MainActor
final class GSTextViewMacLayoutTests: XCTestCase {
  // The editing placeholder stands where the first typed line will be, so the
  // caret appears on it instead of above it.
  func testFirstLineStartsWhereTheEditingPlaceholderIs() async throws {
    let (host, textView) = try await focusedEditor(minHeight: 120, height: 220)
    let layoutManager = try XCTUnwrap(textView.layoutManager)

    // The first line, in the host's top-left coordinates.
    let firstLine = layoutManager.lineFragmentRect(forGlyphAt: 0, effectiveRange: nil)
    let lineTop = textView.textContainerOrigin.y + firstLine.minY
    let caretTop = host.convert(NSPoint(x: 0, y: lineTop), from: textView).y
    let flippedCaretTop = host.isFlipped ? caretTop : host.bounds.height - caretTop

    let placeholderTop = FocusedEditor.padding + GSTextView.Layout.floatingLabelTopInset
      + GSTextView.Layout.editingPlaceholderYOffset
    XCTAssertEqual(flippedCaretTop, placeholderTop, accuracy: 1)
  }

  // The smallest editor the API allows, at its own height, still shows a line.
  func testMinimumHeightEditorHasRoomForOneLine() async throws {
    let height = 45 + GSTextView.Layout.floatingLabelTopInset + FocusedEditor.padding * 2
    let (_, textView) = try await focusedEditor(minHeight: 45, height: height)
    let layoutManager = try XCTUnwrap(textView.layoutManager)
    let visibleHeight = try XCTUnwrap(textView.enclosingScrollView).contentView.bounds.height

    let firstLine = layoutManager.lineFragmentRect(forGlyphAt: 0, effectiveRange: nil)
    XCTAssertGreaterThanOrEqual(visibleHeight + 0.5, firstLine.height)
  }

  func testContentHeightCentersOneLineAndReservesMessageOutsideBorder() throws {
    let plain = fittedHeight("한글 Text")
    XCTAssertEqual(plain, 106, accuracy: 2)
    XCTAssertEqual(fittedHeight("한글 Text", error: "Error") - plain, 40, accuracy: 1)
    XCTAssertEqual(fittedHeight("한글 Text", error: "Error", limit: 80), plain + 40, accuracy: 1)
    XCTAssertGreaterThan(fittedHeight("한글 Text", fontSize: 24), plain)
  }

  func testContentHeightGrowsForWrappingAndTrailingNewlineThenScrolls() {
    let line = fittedHeight("First")
    XCTAssertGreaterThan(fittedHeight("First\n"), line)
    let long = String(repeating: "한글 Text ", count: 30)
    XCTAssertEqual(fittedHeight(long, limit: 170), 170, accuracy: 1)
    XCTAssertEqual(fittedHeight(long, error: "Error", limit: 170), 170, accuracy: 1)
  }

  private func fittedHeight(_ text: String, error: String = "", limit: CGFloat = 250,
                            fontSize: CGFloat = 16) -> CGFloat {
    let host = NSHostingView(rootView: FittedEditor(text: text, message: error, limit: limit)
      .font(.system(size: fontSize))
      .frame(width: 236)
      .fixedSize(horizontal: false, vertical: true))
    return host.fittingSize.height
  }

  private func focusedEditor(
    minHeight: CGFloat, height: CGFloat
  ) async throws -> (NSHostingView<some View>, NSTextView) {
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 360, height: height),
                          styleMask: [.titled], backing: .buffered, defer: false)
    let host = NSHostingView(rootView: FocusedEditor(minHeight: minHeight).frame(height: height))
    host.frame = window.contentRect(forFrameRect: window.frame)
    window.contentView = host
    window.makeKeyAndOrderFront(nil)
    // Closes the window even when a later step throws, so it can't keep
    // focus away from the next test.
    addTeardownBlock { @MainActor in window.orderOut(nil) }

    // Needs a window server session to take focus.
    let ready = NSPredicate { _, _ in
      host.layoutSubtreeIfNeeded()
      return (self.findTextView(in: host).map { window.firstResponder === $0 }) ?? false
    }
    await fulfillment(of: [XCTNSPredicateExpectation(predicate: ready, object: nil)], timeout: 5)
    let textView = try XCTUnwrap(findTextView(in: host))
    let layoutManager = try XCTUnwrap(textView.layoutManager)
    layoutManager.ensureLayout(for: try XCTUnwrap(textView.textContainer))
    return (host, textView)
  }

  private func findTextView(in view: NSView) -> NSTextView? {
    if let textView = view as? NSTextView {
      return textView
    }
    for subview in view.subviews {
      if let textView = findTextView(in: subview) {
        return textView
      }
    }
    return nil
  }
}

private struct FittedEditor: View {
  let text: String
  let message: String
  let limit: CGFloat
  @FocusState private var focused: Bool

  var body: some View {
    GSTextView(text: .constant(text), placeholder: "Label", isFocused: $focused,
               errorMessage: .constant(message), containerBackground: .black)
      .fittingContent(maxHeight: limit)
  }
}

private struct FocusedEditor: View {
  static let padding: CGFloat = 20

  let minHeight: CGFloat
  @FocusState private var isFocused: Bool
  // Starts with text so the label floats from the first layout. An empty
  // editor floats it only after taking focus, with an animation that moves
  // the editor while the test measures it.
  @State private var text = "A"
  @State private var errorMessage = ""

  var body: some View {
    GSTextView(text: $text, placeholder: "Label", editingPlaceholder: "Hint",
               isFocused: $isFocused, errorMessage: $errorMessage, minHeight: minHeight)
      .padding(Self.padding)
      .onAppear { isFocused = true }
  }
}
#endif

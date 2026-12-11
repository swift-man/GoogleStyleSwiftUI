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

    // The empty first line, in the host's top-left coordinates.
    let lineTop = textView.textContainerOrigin.y + layoutManager.extraLineFragmentRect.minY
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

    XCTAssertGreaterThanOrEqual(visibleHeight + 0.5, layoutManager.extraLineFragmentRect.height)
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
    let textContainer = try XCTUnwrap(textView.textContainer)

    // Taking focus floats the label, which moves the editor down with an
    // animation. Measure only once the text view has stopped moving.
    var lastOrigin: CGFloat?
    let settled = NSPredicate { _, _ in
      host.layoutSubtreeIfNeeded()
      layoutManager.ensureLayout(for: textContainer)
      let origin = host.convert(textView.bounds.origin, from: textView).y
      defer { lastOrigin = origin }
      return lastOrigin == origin
    }
    await fulfillment(of: [XCTNSPredicateExpectation(predicate: settled, object: nil)], timeout: 5)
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

private struct FocusedEditor: View {
  static let padding: CGFloat = 20

  let minHeight: CGFloat
  @FocusState private var isFocused: Bool
  @State private var text = ""
  @State private var errorMessage = ""

  var body: some View {
    GSTextView(text: $text, placeholder: "Label", editingPlaceholder: "Hint",
               isFocused: $isFocused, errorMessage: $errorMessage, minHeight: minHeight)
      .padding(Self.padding)
      .onAppear { isFocused = true }
  }
}
#endif

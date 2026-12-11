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
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 360, height: 220),
                          styleMask: [.titled], backing: .buffered, defer: false)
    let host = NSHostingView(rootView: FocusedEditor())
    host.frame = window.contentRect(forFrameRect: window.frame)
    window.contentView = host
    window.makeKeyAndOrderFront(nil)
    defer { window.orderOut(nil) }

    let ready = NSPredicate { _, _ in
      host.layoutSubtreeIfNeeded()
      return (self.findTextView(in: host).map { window.firstResponder === $0 }) ?? false
    }
    await fulfillment(of: [XCTNSPredicateExpectation(predicate: ready, object: nil)], timeout: 5)
    let textView = try XCTUnwrap(findTextView(in: host))
    let layoutManager = try XCTUnwrap(textView.layoutManager)
    let container = try XCTUnwrap(textView.textContainer)
    layoutManager.ensureLayout(for: container)

    // The empty first line, in the host's top-left coordinates.
    let lineTop = textView.textContainerOrigin.y + layoutManager.extraLineFragmentRect.minY
    let caretTop = host.convert(NSPoint(x: 0, y: lineTop), from: textView).y
    let flippedCaretTop = host.isFlipped ? caretTop : host.bounds.height - caretTop

    XCTAssertEqual(flippedCaretTop, FocusedEditor.editingPlaceholderTop, accuracy: 1)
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
  @FocusState private var isFocused: Bool
  @State private var text = ""
  @State private var errorMessage = ""

  var body: some View {
    GSTextView(text: $text, placeholder: "Label", editingPlaceholder: "Hint",
               isFocused: $isFocused, errorMessage: $errorMessage)
      .padding(20)
      .onAppear { isFocused = true }
  }

  // GSTextView draws the editing placeholder 23 points below the editor's
  // top, which sits 8 points down while the label floats, inside this view's
  // 20 points of padding.
  static let editingPlaceholderTop: CGFloat = 20 + 8 + 23
}
#endif

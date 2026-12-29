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
    XCTAssertEqual(fittedHeight("First\r\n"), fittedHeight("First\n"), accuracy: 1)
    let long = String(repeating: "한글 Text ", count: 30)
    XCTAssertEqual(fittedHeight(long, limit: 170), 170, accuracy: 1)
    XCTAssertEqual(fittedHeight(long, error: "Error", limit: 170), 170, accuracy: 1)
  }

  func testFittedFirstLineIsCenteredInsideBorder() throws {
    let host = NSHostingView(rootView: FittedEditor(text: "한글 Text", message: "", limit: 200)
      .font(.system(size: 16)).frame(width: 236).fixedSize(horizontal: false, vertical: true))
    let window = NSWindow(contentRect: NSRect(origin: .zero, size: host.fittingSize),
                          styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = host
    host.layoutSubtreeIfNeeded()
    let view = try XCTUnwrap(findTextView(in: host))
    let manager = try XCTUnwrap(view.layoutManager)
    manager.ensureLayout(for: try XCTUnwrap(view.textContainer))
    let line = manager.lineFragmentRect(forGlyphAt: 0, effectiveRange: nil)
    let origin = view.textContainerOrigin
    let rect = host.convert(line.offsetBy(dx: origin.x, dy: origin.y), from: view)
    let top = host.isFlipped ? rect.minY : host.bounds.height - rect.maxY
    let above = top - GSInputContainerMetrics.verticalPadding - GSTextView.Layout.floatingLabelTopInset
    let below = host.bounds.height - GSInputContainerMetrics.verticalPadding - top - rect.height
    XCTAssertEqual(above, below, accuracy: 2)
  }

  func testAccessibilityLabelAndSupportingTextFitWithinLimit() {
    for background: Color? in [nil, .black] {
      let host = NSHostingView(rootView: FittedEditor(
        text: String(repeating: "Long text ", count: 60), message: "", limit: 200,
        label: "An accessibility label that wraps across lines", detail: "Description",
        background: background
      )
      .environment(\.dynamicTypeSize, .accessibility3)
      .frame(width: 190).fixedSize(horizontal: false, vertical: true))
      XCTAssertEqual(host.fittingSize.height, 200, accuracy: 1)
    }
  }

  func testCollapsedMultilineLabelFitsUntilHeightLimit() {
    let label = "First\nSecond\nThird\nFourth\nFifth\nSixth"
    func height(_ limit: CGFloat) -> CGFloat {
      NSHostingView(rootView: FittedEditor(text: "", message: "", limit: limit, label: label)
        .font(.system(size: 16)).frame(width: 236)
        .fixedSize(horizontal: false, vertical: true)).fittingSize.height
    }
    let labelHeight = NSHostingView(rootView: Text(label).font(.title3).fixedSize()).fittingSize.height
    XCTAssertGreaterThanOrEqual(height(250), labelHeight + 2 * GSInputContainerMetrics.verticalPadding
                                + GSTextView.Layout.floatingLabelTopInset)
    XCTAssertEqual(height(120), 120, accuracy: 1)
  }

  func testMultilineLabelClearsFirstLineAfterFocus() async throws {
    let label = "First\nSecond\nThird\nFourth\nFifth\nSixth"
    let host = NSHostingView(rootView: FittedEditor(text: "", message: "", limit: 250,
                                                   label: label, hint: "Hint")
      .font(.system(size: 16)).frame(width: 236).fixedSize(horizontal: false, vertical: true))
    let collapsed = NSHostingView(rootView: Text(label).font(.title3).fixedSize()).fittingSize.height
    let floating = NSHostingView(rootView: Text(label).font(.body).fixedSize()).fittingSize.height
    let padding = GSInputContainerMetrics.verticalPadding
    XCTAssertGreaterThanOrEqual(host.fittingSize.height, collapsed + 2 * padding)
    let window = NSWindow(contentRect: NSRect(origin: .zero, size: host.fittingSize),
                          styleMask: [.titled], backing: .buffered, defer: false)
    window.contentView = host
    window.makeKeyAndOrderFront(nil)
    defer { window.orderOut(nil) }
    let ready = NSPredicate { _, _ in
      host.layoutSubtreeIfNeeded()
      return self.findTextView(in: host).map { window.firstResponder === $0 } ?? false
    }
    await fulfillment(of: [XCTNSPredicateExpectation(predicate: ready, object: nil)], timeout: 5)
    window.setContentSize(host.fittingSize)
    host.layoutSubtreeIfNeeded()
    let view = try XCTUnwrap(findTextView(in: host))
    let rect = host.convert(view.bounds, from: view)
    let top = host.isFlipped ? rect.minY : host.bounds.height - rect.maxY
    XCTAssertGreaterThanOrEqual(top, padding + floating)
    XCTAssertGreaterThanOrEqual(host.fittingSize.height, 2 * padding + floating + 20)
    XCTAssertLessThanOrEqual(host.fittingSize.height, 250)
  }

  func testWrappedKoreanTextFitsThenScrollsAtLimit() throws {
    for repeats in [3, 40] {
      let text = String(repeating: "여러 줄로 입력한 문장입니다. ", count: repeats)
      let host = NSHostingView(rootView: FittedEditor(text: text, message: "", limit: 240)
        .font(.system(size: 16)).frame(width: 236).fixedSize(horizontal: false, vertical: true))
      let window = NSWindow(contentRect: NSRect(origin: .zero, size: host.fittingSize),
                            styleMask: .borderless, backing: .buffered, defer: false)
      window.contentView = host
      host.layoutSubtreeIfNeeded()
      let view = try XCTUnwrap(findTextView(in: host))
      let manager = try XCTUnwrap(view.layoutManager)
      let container = try XCTUnwrap(view.textContainer)
      manager.ensureLayout(for: container)
      let scroll = try XCTUnwrap(view.enclosingScrollView)
      let visible = scroll.contentView.bounds.height
      if repeats == 3 {
        XCTAssertLessThan(host.fittingSize.height, 240)
        XCTAssertLessThanOrEqual(manager.usedRect(for: container).height, visible + 1)
      } else {
        XCTAssertEqual(host.fittingSize.height, 240, accuracy: 1)
        XCTAssertGreaterThan(try XCTUnwrap(scroll.documentView).bounds.height, visible)
      }
    }
  }

  func testFocusedMultilineHintIncreasesHeight() async throws {
    let host = NSHostingView(rootView: FittedEditor(
      text: "", message: "", limit: 250, hint: "One\nTwo\nThree\nFour\nFive"
    ).font(.system(size: 16)).frame(width: 236).fixedSize(horizontal: false, vertical: true))
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 236, height: 250),
                          styleMask: [.titled], backing: .buffered, defer: false)
    window.contentView = host
    window.makeKeyAndOrderFront(nil)
    defer { window.orderOut(nil) }
    let ready = NSPredicate { _, _ in
      host.layoutSubtreeIfNeeded()
      return host.fittingSize.height > 130
    }
    await fulfillment(of: [XCTNSPredicateExpectation(predicate: ready, object: nil)], timeout: 5)
    XCTAssertLessThanOrEqual(host.fittingSize.height, 250)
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
  var label = "Label"
  var hint = ""
  var detail = ""
  var background: Color? = .black
  @FocusState private var focused: Bool

  var body: some View {
    GSTextView(text: .constant(text), placeholder: label, editingPlaceholder: hint, isFocused: $focused,
               errorMessage: .constant(message), description: detail, containerBackground: background)
      .fittingContent(maxHeight: limit)
      .onAppear { if !hint.isEmpty { focused = true } }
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

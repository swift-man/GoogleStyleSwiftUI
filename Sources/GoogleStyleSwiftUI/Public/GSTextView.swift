//
//  GSTextView.swift
//  GoogleStyleUI
//

import SwiftUI

public struct GSTextView: View {

  // Internal for the layout tests.
  enum Layout {
    static let editorVerticalInset: CGFloat = 8
    static let accessibilityContainerPadding: CGFloat = 4
    static let horizontalTextPadding: CGFloat = 11
    static let floatingTextTopPadding: CGFloat = 15
    static let collapsedTextTopPadding: CGFloat = 10
    static let textBottomPadding: CGFloat = 12
    static let floatingLabelXOffset: CGFloat = GSFloatingLabelMetrics.floatingHorizontalOffset
    static let floatingLabelYOffset: CGFloat = GSFloatingLabelMetrics.topLineCenteredYOffset
    static let collapsedLabelXOffset: CGFloat = 15
    static let collapsedLabelYOffset: CGFloat = 11
    static let editingPlaceholderXOffset: CGFloat = 17
    static let editingPlaceholderYOffset: CGFloat = 23
    // Room above the editor for the label while it floats.
    static let floatingLabelTopInset: CGFloat = 8
    // The text view inside TextEditor insets its text 8 points from the top
    // on iOS (UITextView) and not at all on macOS (NSTextView). The offsets
    // above assume the iOS inset, so macOS moves the text down by it to put
    // the caret on the editing placeholder instead of above it, and takes it
    // back from the bottom padding so the editor keeps the same room for text.
#if os(macOS)
    static let platformTextTopInset: CGFloat = 8
    @MainActor static let lineFragmentPadding = NSTextContainer().lineFragmentPadding
#else
    static let platformTextTopInset: CGFloat = 0
#endif
  }

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  private var isFocused: FocusState<Bool>.Binding

  @Binding
  private var text: String

  @Binding
  private var errorMessage: String

  @State
  private var color: Color

  @State
  private var isPlaceholderFloating: Bool

  private let placeholder: String
  private let editingPlaceholder: String
  private let description: String
  private let background: Color
  private let containerBackground: Color?
  private let limit: Int
  private var minHeight: CGFloat
#if os(macOS)
  private var contentHeightLimit: CGFloat?

  /// Grow from a centered first line to the specified total height, then scroll.
  /// Replaces the initializer's minimum. A smaller height proposed by the parent
  /// also limits growth. One line, a floating or separate label, and supporting
  /// text take precedence over both limits. A collapsed label inside an empty
  /// field is subject to the limit. Supply a finite width for wrapping.
  public func fittingContent(maxHeight: CGFloat) -> Self {
    var copy = self
    copy.contentHeightLimit = maxHeight
    copy.minHeight = 45
    return copy
  }
#endif

  /// Google style long-form text editor with floating placeholder and max length support.
  ///
  /// Use `GSTextView` for long body text. Use `GSMultilineTextField` when you need
  /// SwiftUI's multiline `TextField(axis: .vertical)` behavior.
  /// If a non-positive `limit` is provided, the effective limit is normalized to `1`.
  public init(text: Binding<String>,
              limit: Int = 4000,
              placeholder: String,
              editingPlaceholder: String = "",
              isFocused: FocusState<Bool>.Binding,
              errorMessage: Binding<String>,
              description: String = "",
              background: Color = .background,
              containerBackground: Color? = nil,
              minHeight: CGFloat = 120) {
    self._text = text
    self.limit = GSLimitPolicy.normalizedLimit(limit)
    self._errorMessage = errorMessage
    self.placeholder = placeholder
    self.editingPlaceholder = editingPlaceholder
    self.isFocused = isFocused
    self.description = description
    self.background = background
    self.containerBackground = containerBackground
    self.minHeight = max(45, minHeight)
    self._color = State(initialValue: GSInputColorPolicy.color(errorMessage: errorMessage.wrappedValue,
                                                               isFocused: isFocused.wrappedValue))
    self._isPlaceholderFloating = State(initialValue: !text.wrappedValue.isEmpty || isFocused.wrappedValue)
  }

  public var body: some View {
#if os(macOS)
    if let contentHeightLimit {
      GSTextViewHeightLayout(limit: contentHeightLimit) { content }
    } else {
      content
    }
#else
    content
#endif
  }

  private var content: some View {
    VStack(alignment: .leading, spacing: 0) {
      if dynamicTypeSize.isAccessibilitySize {
        Text(placeholder)
          .font(.caption)
          .fixedSize(horizontal: false, vertical: fitsContent)
          .foregroundStyle(isPlaceholderFloating ? color : GSColorStyle.normal.color)
          .accessibilityHidden(true)
      }

#if os(macOS)
      if contentHeightLimit != nil {
        fittedEditor
      } else {
        editor
      }
#else
      editor
#endif

      if !errorMessage.isEmpty {
        GSErrorMessage(errorMessage: errorMessage)
      } else if !description.isEmpty {
        GSText(description: description)
      }
    }
    .modifier(GSInputContainerModifier(background: containerBackground,
                                      verticalPadding: dynamicTypeSize.isAccessibilitySize ? Layout.accessibilityContainerPadding : GSInputContainerMetrics.verticalPadding))
  }

#if os(macOS)
  private var fittedEditor: some View {
    VStack(alignment: .leading, spacing: 0) {
      if !dynamicTypeSize.isAccessibilitySize && isPlaceholderFloating {
        // Keep the last line on the border. Only the excess over the
        // single-line overlap adds height above the editor.
        let overlap = Layout.floatingLabelTopInset - Layout.floatingLabelYOffset
        placeholderView
          .fixedSize(horizontal: false, vertical: true)
          .frame(minHeight: overlap, alignment: .bottom)
          .padding(.leading, Layout.floatingLabelXOffset)
          .padding(.bottom, -overlap)
          .offset(y: Layout.floatingLabelTopInset + Layout.floatingLabelYOffset)
          .zIndex(1)
          .allowsHitTesting(false)
          .accessibilityHidden(true)
      }
      fittedInput
    }
  }

  private var fittedInput: some View {
    let accessible = dynamicTypeSize.isAccessibilitySize
    let inset = accessible ? Layout.editorVerticalInset : Layout.floatingTextTopPadding + Layout.platformTextTopInset
    let label = accessible ? 0 : Layout.floatingLabelTopInset
    // NSTextContainer adds line-fragment padding on both sides of the text.
    let horizontal = Layout.horizontalTextPadding + Layout.lineFragmentPadding
    let measured = (text.last?.isNewline ?? true) ? text + " " : text

    return ZStack {
      Text(verbatim: "Ag")
        .fixedSize()
        .frame(width: 0)
        .padding(.vertical, inset)
        .frame(minHeight: 45)
        .fixedSize(horizontal: false, vertical: true)
      // Let the surrounding stack reserve the actual caption and footer
      // heights before compressing the text measurement.
      ZStack {
        Text(verbatim: measured)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.horizontal, horizontal)
          .padding(.vertical, inset)
        if !accessible && !isPlaceholderFloating {
          placeholderView
            .fixedSize(horizontal: false, vertical: true)
        }
        editingPlaceholderView
          .fixedSize(horizontal: false, vertical: true)
      }
      .frame(maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
    }
    .padding(.top, label)
    .hidden()
    .accessibilityHidden(true)
    .overlay { editor }
  }
#endif

  private var editor: some View {
    ZStack(alignment: .topLeading) {
      background

      if dynamicTypeSize.isAccessibilitySize {
        // Reserve one line in the same inherited font as the editor.
        Text(verbatim: "Ag")
          .fixedSize()
          .frame(width: 0)
          .padding(.vertical, Layout.editorVerticalInset)
          .hidden()
          .accessibilityHidden(true)
      }

      TextEditor(text: $text)
        .padding(EdgeInsets(top: textTopPadding + Layout.platformTextTopInset,
                            leading: Layout.horizontalTextPadding,
                            bottom: textBottomPadding,
                            trailing: Layout.horizontalTextPadding))
        .frame(minHeight: minHeight)
        .scrollContentBackground(.hidden)
        .modifier(GSInputStateModifier(isFocused: isFocused,
                                       text: $text,
                                       errorMessage: $errorMessage,
                                       color: $color,
                                       isPlaceholderFloating: $isPlaceholderFloating,
                                       characterLimit: limit))
        .accessibilityLabel(Text(placeholder))
        .accessibilityHint(Text(editingPlaceholder))

      GSRoundedBorder(color: $color)
        .allowsHitTesting(false)

      if !dynamicTypeSize.isAccessibilitySize && !(fitsContent && isPlaceholderFloating) {
        placeholderView
          .allowsHitTesting(false)
          .accessibilityHidden(true)
      }
      editingPlaceholderView
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
    .padding(.top, (isPlaceholderFloating || fitsContent) && !dynamicTypeSize.isAccessibilitySize ? Layout.floatingLabelTopInset : 0)
    .frame(minHeight: minHeight)
  }

  private var fitsContent: Bool {
#if os(macOS)
    contentHeightLimit != nil
#else
    false
#endif
  }

  private var textTopPadding: CGFloat {
    if dynamicTypeSize.isAccessibilitySize { return 0 }
    return isPlaceholderFloating ? Layout.floatingTextTopPadding : Layout.collapsedTextTopPadding
  }

  private var textBottomPadding: CGFloat {
    if dynamicTypeSize.isAccessibilitySize { return 0 }
    return max(0, Layout.textBottomPadding - Layout.platformTextTopInset)
  }

  private var placeholderView: some View {
    // Reserve the horizontal inset during wrapping instead of shifting a
    // full-width label outside the border after layout.
    let collapsed = fitsContent && !isPlaceholderFloating
    return Text(placeholder)
      .padding(EdgeInsets(top: 0,
                          leading: isPlaceholderFloating ? GSFloatingLabelMetrics.floatingLeadingPadding : 0,
                          bottom: 0,
                          trailing: 5))
      .background(isPlaceholderFloating ? background : .clear)
      .font(isPlaceholderFloating ? Font.body : Font.title3)
      .foregroundColor(isPlaceholderFloating ? color : GSColorStyle.normal.color)
      .padding(.leading, collapsed ? Layout.collapsedLabelXOffset : 0)
      .padding(.vertical, collapsed ? Layout.collapsedLabelYOffset : 0)
      .offset(x: fitsContent ? 0 : (isPlaceholderFloating ? Layout.floatingLabelXOffset : Layout.collapsedLabelXOffset),
              y: fitsContent ? 0 : (isPlaceholderFloating ? Layout.floatingLabelYOffset : Layout.collapsedLabelYOffset))
      .frame(maxHeight: collapsed ? .infinity : nil, alignment: .center)
  }

  @ViewBuilder
  private var editingPlaceholderView: some View {
    if !editingPlaceholder.isEmpty && text.isEmpty && isPlaceholderFloating {
      Text(editingPlaceholder)
        .font(.body)
        .foregroundColor(GSColorStyle.normal.color)
        .background(background)
        .padding(.leading, Layout.editingPlaceholderXOffset)
        .padding(.trailing, Layout.horizontalTextPadding)
        .padding(.top, dynamicTypeSize.isAccessibilitySize ? Layout.editorVerticalInset : Layout.editingPlaceholderYOffset)
        .padding(.bottom, dynamicTypeSize.isAccessibilitySize ? Layout.editorVerticalInset : 0)
    }
  }

}

public typealias GSTextEditor = GSTextView

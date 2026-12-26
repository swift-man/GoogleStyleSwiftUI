import SwiftUI

/// A date-only picker with a floating label and optional validation message.
public struct GSDatePicker: View {
  @Binding private var selection: Date?
  @State private var referenceDate = Date.now
  @Binding private var errorMessage: String
#if os(iOS)
  @State private var isFocused = false
#else
  @FocusState private var isFocused: Bool
#endif

  private let range: ClosedRange<Date>?
  private let placeholder: String
  private let alignment: HorizontalAlignment
  private let description: String
  private let background: Color
  private let containerBackground: Color?

  /// Creates a picker using the environment's locale, calendar, and time zone.
  ///
  /// When providing a range, keep the selection within its inclusive bounds.
  /// The alignment positions the date within the field without moving the label.
  /// A nonempty error message takes precedence over the description.
  public init(selection: Binding<Date>,
              in range: ClosedRange<Date>? = nil,
              placeholder: String,
              alignment: HorizontalAlignment = .center,
              errorMessage: Binding<String> = .constant(""),
              description: String = "",
              background: Color = .background,
              containerBackground: Color? = nil) {
    self.init(selection: Binding<Date?>(get: { selection.wrappedValue },
                                        set: { if let date = $0 { selection.wrappedValue = date } }),
              in: range, placeholder: placeholder, alignment: alignment, errorMessage: errorMessage,
              description: description, background: background, containerBackground: containerBackground)
  }

  /// Shows the placeholder inside the field until a date is selected or editing begins.
  /// Set the binding to nil to clear the selection.
  public init(selection: Binding<Date?>,
              in range: ClosedRange<Date>? = nil,
              placeholder: String,
              alignment: HorizontalAlignment = .center,
              errorMessage: Binding<String> = .constant(""),
              description: String = "",
              background: Color = .background,
              containerBackground: Color? = nil) {
    self._selection = selection
    self.range = range
    self.placeholder = placeholder
    self.alignment = alignment
    self._errorMessage = errorMessage
    self.description = description
    self.background = background
    self.containerBackground = containerBackground
  }

  public var body: some View {
    let color = GSInputColorPolicy.color(errorMessage: errorMessage, isFocused: isFocused)
    let floating = isFocused || selection != nil
    let date = Binding<Date>(get: {
      if let selection { return selection }
      guard let range else { return referenceDate }
      return min(max(referenceDate, range.lowerBound), range.upperBound)
    }, set: { selection = $0 })

    VStack {
      Group {
#if os(iOS)
        GSCompactDatePicker(selection: date, isEditing: $isFocused, alignment: alignment,
                            range: range, label: placeholder)
#else
        Group {
          if let range {
            DatePicker(placeholder, selection: date, in: range, displayedComponents: .date)
          } else {
            DatePicker(placeholder, selection: date, displayedComponents: .date)
          }
        }
        .labelsHidden()
        .focused($isFocused)
#endif
      }
      .overlay {
        if !floating {
          background.allowsHitTesting(false)
        }
      }
      .padding(.horizontal, GSInputContainerMetrics.horizontalPadding)
      .padding(.vertical, 12)
      .frame(maxWidth: .infinity, minHeight: 55,
             alignment: Alignment(horizontal: alignment, vertical: .center))
      .background(background)
      .overlay {
        GSRoundedBorder(color: .constant(color))
          .allowsHitTesting(false)
      }
      .overlay(alignment: floating ? .top : .center) {
        GSPlaceholder(placeholder: placeholder,
                      offsetY: .constant(floating ? .top : .center),
                      foregroundColor: .constant(color),
                      background: background,
                      floatingYOffset: 0,
                      collapsedFont: .body)
          .alignmentGuide(.top) { $0[VerticalAlignment.center] }
          .allowsHitTesting(false)
          .accessibilityHidden(true)
      }

      if !errorMessage.isEmpty {
        GSErrorMessage(errorMessage: errorMessage)
      } else if !description.isEmpty {
        GSText(description: description)
      }
    }
    .modifier(GSInputContainerModifier(background: containerBackground))
  }
}

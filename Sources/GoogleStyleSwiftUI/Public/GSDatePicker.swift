import SwiftUI

/// A date-only picker with a floating label and optional validation message.
public struct GSDatePicker: View {
  @Binding private var selection: Date?
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @State private var draft: Date?
  @State private var isChoosing = false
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
  /// The first selection requires confirmation. Dismissing the calendar discards the draft.
  /// Keep a non-nil selection inside the inclusive range. When changing the range,
  /// update the selection to a valid date or clear it at the same time.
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
    let editing = isChoosing || (selection != nil && isFocused)
    let color = GSInputColorPolicy.color(errorMessage: errorMessage, isFocused: editing)
    let floating = editing || selection != nil
    let pending = Binding<Date>(get: {
      GSDateSelectionPolicy.clamped(draft ?? .now, to: range)
    }, set: { draft = $0 })

    VStack {
      GSDateFieldLayout(floating: floating, accessibilitySize: dynamicTypeSize.isAccessibilitySize) {
        dateField(pending: pending, color: color)
        background
          .allowsHitTesting(false)
          .accessibilityHidden(true)
        Text(placeholder)
          .font(.body)
          .foregroundStyle(floating ? color : GSColorStyle.normal.color)
          .multilineTextAlignment(.leading)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.horizontal, GSFloatingLabelMetrics.floatingLeadingPadding)
          .allowsHitTesting(false)
          .accessibilityHidden(true)
      }
      .frame(maxWidth: .infinity)

      if !errorMessage.isEmpty {
        GSErrorMessage(errorMessage: errorMessage)
      } else if !description.isEmpty {
        GSText(description: description)
      }
    }
    .onChange(of: selection != nil) { _ in
      isChoosing = false
      isFocused = false
      draft = nil
    }
    .modifier(GSInputContainerModifier(background: containerBackground))
  }

  private func dateField(pending: Binding<Date>, color: Color) -> some View {
      Group {
        if let current = selection {
          let date = Binding<Date>(get: { selection ?? current }, set: { selection = $0 })
          Group {
#if os(iOS)
            GSCompactDatePicker(selection: date, isEditing: $isFocused, alignment: alignment,
                                range: range, label: placeholder)
#else
            GSCalendarInput(selection: date, range: range, label: placeholder)
              .focused($isFocused)
#endif
          }
          .padding(.horizontal, GSInputContainerMetrics.horizontalPadding)
          .padding(.vertical, 12)
        } else {
          Button {
            draft = GSDateSelectionPolicy.clamped(.now, to: range)
            isChoosing = true
          } label: {
            ZStack {
              if isChoosing {
                Text(pending.wrappedValue, style: .date)
                  .padding(.horizontal, GSInputContainerMetrics.horizontalPadding)
                  .padding(.vertical, 12)
              }
            }
            .frame(maxWidth: .infinity, minHeight: 55, maxHeight: .infinity,
                   alignment: Alignment(horizontal: alignment, vertical: .center))
            .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
          .accessibilityLabel(Text(placeholder))
          .accessibilityValue(Text(""))
          .popover(isPresented: $isChoosing) {
            VStack {
#if os(iOS)
              ScrollView {
                GSCalendarInput(selection: pending, range: range, label: placeholder)
                  .datePickerStyle(.graphical)
              }
              .frame(idealHeight: 360, maxHeight: 420)
#else
              GSCalendarInput(selection: pending, range: range, label: placeholder)
                .datePickerStyle(.graphical)
#endif
              HStack {
                Button(role: .cancel) { isChoosing = false } label: {
                  Image(systemName: "xmark").accessibilityLabel(Text("Cancel"))
                }
                Spacer()
                Button {
                  let chosen = pending.wrappedValue
                  isChoosing = false
                  if selection == nil { selection = chosen }
                } label: {
                  Image(systemName: "checkmark").accessibilityLabel(Text("Confirm"))
                }
                .keyboardShortcut(.defaultAction)
              }
              .buttonStyle(.bordered)
              .fixedSize(horizontal: false, vertical: true)
              .layoutPriority(1)
            }
            .padding()
#if os(iOS)
            .presentationDetents([.large])
#endif
          }
        }
      }
      .frame(maxWidth: .infinity, minHeight: 55,
             alignment: Alignment(horizontal: alignment, vertical: .center))
      .background(background)
      .overlay {
        GSRoundedBorder(color: .constant(color))
          .allowsHitTesting(false)
      }
  }
}

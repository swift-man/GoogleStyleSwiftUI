//
//  GSSecureField.swift
//  GoogleStyleUI
//
//  Created by SwiftMan on 2023/01/15.
//

import SwiftUI

public struct GSSecureField: View {
  private enum Layout {
    static let minimumHeight: CGFloat = 55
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
  private var offsetY: GSPlaceholder.OffsetY
  
  private let placeholder: String
  private let editingPlaceholder: String
  private let description: String
  private let background: Color
  private let limit: Int

  /// Google style secure input with floating placeholder and max length support.
  ///
  /// The `limit` value controls the maximum character count.
  /// If a non-positive value is provided, the effective limit is normalized to `1`.
  public init(text: Binding<String>,
              placeholder: String,
              editingPlaceholder: String = "",
              limit: Int = 100,
              isFocused: FocusState<Bool>.Binding,
              errorMessage: Binding<String>,
              description: String = "",
              background: Color = .background) {
    
    self._text = text
    self.limit = GSLimitPolicy.normalizedLimit(limit)
    self._errorMessage = errorMessage
    self.placeholder = placeholder
    self._color = State(initialValue: GSInputColorPolicy.color(errorMessage: errorMessage.wrappedValue,
                                                               isFocused: isFocused.wrappedValue))
    self._offsetY = State(initialValue: text.wrappedValue.isEmpty && !isFocused.wrappedValue ? .center : .top)
    self.isFocused = isFocused
    self.description = description
    self.background = background
    self.editingPlaceholder = editingPlaceholder
  }

  public var body: some View {
    VStack {
      // 큰 글씨에서는 테두리에 걸친 라벨이 입력 글자를 가리므로 입력창 위에 따로 둡니다.
      if dynamicTypeSize.isAccessibilitySize {
        Text(placeholder)
          .font(.caption)
          .foregroundColor(offsetY == .top ? color : GSColorStyle.normal.color)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, alignment: .leading)
          .accessibilityHidden(true)
      }

      ZStack {
        GSRoundedBorder(color: $color)
        if !dynamicTypeSize.isAccessibilitySize {
          GSPlaceholder(placeholder: placeholder,
                        offsetY: $offsetY,
                        foregroundColor: $color,
                        background: background,
                        floatingYOffset: GSFloatingLabelMetrics.centeredYOffset(containerHeight: Layout.minimumHeight))
          .accessibilityHidden(true)
        }
        GSLimitedLengthSecureField(text: $text,
                                   limit: limit)
        .modifier(GSTextFieldModifier(isFocused: isFocused,
                                      text: $text,
                                      errorMessage: $errorMessage,
                                      color: $color,
                                      offsetY: $offsetY))
        .accessibilityLabel(Text(placeholder))
        .accessibilityHint(Text(editingPlaceholder))
        GSEditingPlaceholder(text: $text,
                             editingPlaceholder: editingPlaceholder,
                             offsetY: $offsetY)
        .accessibilityHidden(true)
      }
      .frame(minHeight: Layout.minimumHeight)
      .fixedSize(horizontal: false, vertical: true)
      
      if !errorMessage.isEmpty {
        GSErrorMessage(errorMessage: errorMessage)
      } else {
        if !description.isEmpty {
          GSText(description: description)
        }
      }
    }
  }
}

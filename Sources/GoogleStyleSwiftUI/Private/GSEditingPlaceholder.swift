//
//  GSEditingPlaceholder.swift
//  GoogleStyleUI
//
//  Created by SwiftMan on 2023/01/19.
//

import SwiftUI

struct GSEditingPlaceholder: View {
  
  private let editingPlaceholder: String
  
  @Binding
  private var text: String
  
  @Binding
  private var offsetY: GSPlaceholder.OffsetY
  
  init(text: Binding<String>,
       editingPlaceholder: String,
       offsetY: Binding<GSPlaceholder.OffsetY>) {
    self._text = text
    self._offsetY = offsetY
    self.editingPlaceholder = editingPlaceholder
  }

  var body: some View {
    if !editingPlaceholder.isEmpty && text.isEmpty && offsetY == .top {
      // offset 은 줄바꿈 너비에 들어가지 않으므로, 긴 힌트가 테두리를 넘지 않도록 여백을 씁니다.
      Text(editingPlaceholder)
        .foregroundColor(GSColorStyle.normal.color)
        .padding(.leading, 17)
        .padding(.trailing, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
}

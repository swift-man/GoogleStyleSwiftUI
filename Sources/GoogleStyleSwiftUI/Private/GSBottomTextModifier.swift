//
//  GSBottomTextModifier.swift
//  GoogleStyleUI
//
//  Created by SwiftMan on 2023/01/16.
//

import SwiftUI

struct GSBottomTextModifier: ViewModifier {
  private static let lineHeight: CGFloat = 18
  private static let top: CGFloat = 4
  private static let bottom: CGFloat = 18
  static let totalHeight = top + lineHeight + bottom

  func body(content: Content) -> some View {
    content
      .frame(height: Self.lineHeight)
      .padding(EdgeInsets(top: Self.top,
                          leading: 0,
                          bottom: Self.bottom,
                          trailing: 0))
  }
}

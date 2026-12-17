import SwiftUI

struct GSInputContainerModifier: ViewModifier {
  private enum Layout {
    static let cornerRadius: CGFloat = 12
  }

  let background: Color?
  var verticalPadding: CGFloat = GSInputContainerMetrics.verticalPadding

  @ViewBuilder
  func body(content: Content) -> some View {
    if let background {
      content
        .padding(.horizontal, GSInputContainerMetrics.horizontalPadding)
        .padding(.vertical, verticalPadding)
        .background(background, in: RoundedRectangle(cornerRadius: Layout.cornerRadius, style: .continuous))
    } else {
      content
    }
  }
}

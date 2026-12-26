import SwiftUI

/// Lays out the date control and its visible label without replacing the focused control.
struct GSDateFieldLayout: Layout {
  let floating: Bool
  let accessibilitySize: Bool

  private let inset = GSFloatingLabelMetrics.floatingHorizontalOffset

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let width = proposal.width.flatMap { $0.isFinite ? $0 : nil }
      ?? max(subviews[0].sizeThatFits(.unspecified).width,
             subviews[1].sizeThatFits(.unspecified).width + 2 * inset)
    let metrics = measure(width: width, subviews: subviews)
    return CGSize(width: width, height: metrics.fieldHeight + metrics.topInset)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    let metrics = measure(width: bounds.width, subviews: subviews)
    subviews[0].place(at: CGPoint(x: bounds.minX, y: bounds.minY + metrics.topInset),
                      proposal: ProposedViewSize(width: bounds.width, height: metrics.fieldHeight))
    let labelY = floating ? bounds.minY : bounds.midY - metrics.label.height / 2
    subviews[1].place(at: CGPoint(x: bounds.minX + inset, y: labelY),
                      proposal: ProposedViewSize(metrics.label))
  }

  private func measure(width: CGFloat, subviews: Subviews) -> (fieldHeight: CGFloat, topInset: CGFloat, label: CGSize) {
    let available = max(0, width - 2 * inset)
    let label = subviews[1].sizeThatFits(ProposedViewSize(width: available, height: nil))
    let field = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil))
    if !floating {
      return (max(field.height, label.height + 24), 0, label)
    }
    let separate = accessibilitySize || label.height > 24 || subviews[1].sizeThatFits(.unspecified).width > available
    // Center a floating label on the border while keeping its top inside the layout.
    return (field.height, separate ? label.height + 4 : label.height / 2, label)
  }
}

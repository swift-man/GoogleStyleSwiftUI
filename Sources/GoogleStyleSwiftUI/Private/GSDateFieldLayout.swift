import SwiftUI

/// Subviews are the field, its border mask, and the visible label, in drawing order.
struct GSDateFieldLayout: Layout {
  let floating: Bool
  let accessibilitySize: Bool

  private let inset = GSFloatingLabelMetrics.floatingHorizontalOffset
  private let collapsedLabelVerticalPadding: CGFloat = 12
  private let maxOverlappingLabelHeight: CGFloat = 24

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let width = proposal.width.flatMap { $0.isFinite ? $0 : nil }
      ?? max(subviews[0].sizeThatFits(.unspecified).width,
             subviews[2].sizeThatFits(.unspecified).width + 2 * inset)
    let metrics = measure(width: width, subviews: subviews)
    return CGSize(width: width, height: metrics.fieldHeight + metrics.topInset)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    let metrics = measure(width: bounds.width, subviews: subviews)
    subviews[0].place(at: CGPoint(x: bounds.minX, y: bounds.minY + metrics.topInset),
                      proposal: ProposedViewSize(width: bounds.width, height: metrics.fieldHeight))
    let labelY = floating ? bounds.minY : bounds.midY - metrics.label.height / 2
    // Only cover the border underneath the label, never the surrounding container.
    let maskSize = metrics.overlapsBorder
      ? CGSize(width: metrics.label.width, height: metrics.label.height / 2)
      : .zero
    subviews[1].place(at: CGPoint(x: bounds.minX + inset, y: bounds.minY + metrics.topInset),
                      proposal: ProposedViewSize(maskSize))
    subviews[2].place(at: CGPoint(x: bounds.minX + inset, y: labelY),
                      proposal: ProposedViewSize(metrics.label))
  }

  private struct Metrics {
    let fieldHeight: CGFloat
    let topInset: CGFloat
    let label: CGSize
    let overlapsBorder: Bool
  }

  private func measure(width: CGFloat, subviews: Subviews) -> Metrics {
    let available = max(0, width - 2 * inset)
    let label = subviews[2].sizeThatFits(ProposedViewSize(width: available, height: nil))
    let field = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil))
    if !floating {
      return Metrics(fieldHeight: max(field.height, label.height + 2 * collapsedLabelVerticalPadding), topInset: 0,
                     label: label, overlapsBorder: false)
    }
    let separate = accessibilitySize || label.height > maxOverlappingLabelHeight
      || subviews[2].sizeThatFits(.unspecified).width > available
    // Center a floating label on the border while keeping its top inside the layout.
    return Metrics(fieldHeight: field.height, topInset: separate ? label.height + 4 : label.height / 2,
                   label: label, overlapsBorder: !separate)
  }
}

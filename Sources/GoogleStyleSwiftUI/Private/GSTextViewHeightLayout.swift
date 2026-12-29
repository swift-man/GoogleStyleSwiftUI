#if os(macOS)
import SwiftUI

/// Measure the complete field so wrapped labels, supporting text and container
/// padding count toward both the minimum and the preferred height.
struct GSTextViewHeightLayout: Layout {
  let limit: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    guard let field = subviews.first else { return .zero }
    let ideal = field.sizeThatFits(.init(width: proposal.width, height: nil))
    let minimum = field.sizeThatFits(.init(width: proposal.width, height: 0))
    let available = min(limit, proposal.height ?? .infinity)
    return CGSize(width: ideal.width, height: max(minimum.height, min(available, ideal.height)))
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    subviews.first?.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(bounds.size))
  }
}
#endif

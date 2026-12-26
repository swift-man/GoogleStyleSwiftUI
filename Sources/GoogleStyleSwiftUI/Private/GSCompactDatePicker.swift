#if os(iOS)
import SwiftUI
import UIKit

struct GSCompactDatePicker: UIViewRepresentable {
  @Binding var selection: Date
  @Binding var isEditing: Bool
  let alignment: HorizontalAlignment
  let range: ClosedRange<Date>?
  let label: String

  func makeCoordinator() -> Coordinator {
    Coordinator(self)
  }

  func makeUIView(context: Context) -> UIDatePicker {
    let picker = UIDatePicker()
    picker.datePickerMode = .date
    picker.preferredDatePickerStyle = .compact
    picker.addTarget(context.coordinator, action: #selector(Coordinator.opened), for: .editingDidBegin)
    picker.addTarget(context.coordinator, action: #selector(Coordinator.closed), for: .editingDidEnd)
    picker.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .valueChanged)
    return picker
  }

  func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIDatePicker, context: Context) -> CGSize? {
    // Measure the compact date control without compressing its localized date label.
    let natural = uiView.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude,
                                             height: CGFloat.greatestFiniteMagnitude))
    let width = max(120, natural.width, uiView.intrinsicContentSize.width)
    return CGSize(width: min(proposal.width ?? width, width), height: max(34, natural.height))
  }

  func updateUIView(_ picker: UIDatePicker, context: Context) {
    context.coordinator.parent = self
    switch alignment {
    case .leading: picker.contentHorizontalAlignment = .leading
    case .trailing: picker.contentHorizontalAlignment = .trailing
    default: picker.contentHorizontalAlignment = .center
    }
    picker.accessibilityLabel = label
    picker.isEnabled = context.environment.isEnabled
    let environment = context.environment
    if picker.locale != environment.locale { picker.locale = environment.locale }
    if picker.calendar != environment.calendar { picker.calendar = environment.calendar }
    if picker.timeZone != environment.timeZone { picker.timeZone = environment.timeZone }
    if picker.minimumDate != range?.lowerBound || picker.maximumDate != range?.upperBound {
      picker.minimumDate = nil
      picker.maximumDate = range?.upperBound
      picker.minimumDate = range?.lowerBound
    }
    if picker.date != selection { picker.setDate(selection, animated: false) }
  }

  final class Coordinator: NSObject {
    var parent: GSCompactDatePicker

    init(_ parent: GSCompactDatePicker) {
      self.parent = parent
    }

    @objc func opened() { parent.isEditing = true }
    @objc func closed() { parent.isEditing = false }
    @objc func changed(_ picker: UIDatePicker) { parent.selection = picker.date }
  }
}
#endif

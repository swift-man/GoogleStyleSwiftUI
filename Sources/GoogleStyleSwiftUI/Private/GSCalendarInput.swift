import SwiftUI

enum GSDateSelectionPolicy {
  static func clamped(_ date: Date, to range: ClosedRange<Date>?) -> Date {
    guard let range else { return date }
    return min(max(date, range.lowerBound), range.upperBound)
  }
}

struct GSCalendarInput: View {
  @Binding var selection: Date
  let range: ClosedRange<Date>?
  let label: String

  var body: some View {
    Group {
      if let range {
        DatePicker(label, selection: $selection, in: range, displayedComponents: .date)
      } else {
        DatePicker(label, selection: $selection, displayedComponents: .date)
      }
    }
    .labelsHidden()
  }
}

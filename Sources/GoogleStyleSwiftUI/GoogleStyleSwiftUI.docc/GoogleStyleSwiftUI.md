# GoogleStyleSwiftUI

Build Google-style SwiftUI input components with floating placeholders, validation messaging, and length limits.

## Overview

`GoogleStyleSwiftUI` provides reusable SwiftUI form components for text input and date selection.

Use ``GSDatePicker`` to select a date without a time control. Pass an inclusive date range with `in:` to limit the available dates.
Use an optional date binding to start without a selection. Set `alignment` to `.leading`, `.center` (the default), or `.trailing` to position the date independently of its label.
Tap anywhere in an empty field to open the calendar. Confirm the displayed date with the checkmark, or dismiss the calendar to keep the selection empty.

To localize the VoiceOver labels for the first selection, add the keys `Cancel` and `Confirm` to the host app's default `Localizable` string catalog. Without translations, VoiceOver uses the English keys.

Use ``GSTextField`` for standard text input and ``GSSecureField`` for password input. Use ``GSMultilineTextField`` when you want SwiftUI's multiline `TextField(axis: .vertical)` behavior, and use ``GSTextView`` for long-form `TextEditor`-based editing.

All text input components share the same public design goals:

- Floating placeholder behavior
- Validation error message support
- Optional editing placeholder text
- Safe length-limit normalization
- Swift Package Manager integration

```swift
import SwiftUI
import GoogleStyleSwiftUI

struct ContentView: View {
  @State private var text = ""
  @State private var errorMessage = ""
  @FocusState private var isFocused: Bool

  var body: some View {
    GSTextField(text: $text,
                limit: 100,
                placeholder: "Name",
                editingPlaceholder: "Enter your name",
                isFocused: $isFocused,
                errorMessage: $errorMessage)
  }
}
```

## Topics

### Date Selection

- ``GSDatePicker``

### Text Input

- ``GSTextField``
- ``GSSecureField``
- ``GSMultilineTextField``
- ``GSTextView``

### Text Editing Alias

- ``GSTextEditor``

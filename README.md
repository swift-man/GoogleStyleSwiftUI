# GoogleStyleSwiftUI


![Badge](https://img.shields.io/badge/swift-white.svg?style=flat-square&logo=Swift)
![Badge](https://img.shields.io/badge/SwiftUI-001b87.svg?style=flat-square&logo=Swift&logoColor=black)
![Badge - Version](https://img.shields.io/badge/Version-1.1.0-1177AA?style=flat-square)
![Badge - Swift Package Manager](https://img.shields.io/badge/SPM-Supported-orange?style=flat-square)
![Badge - Platform](https://img.shields.io/badge/platform-macOS_13.0|iOS_16.0-yellow?style=flat-square)
![Badge - License](https://img.shields.io/badge/license-MIT-black?style=flat-square)

## Feature
* [x] TextField
* [x] SecureField
* [x] Multiline TextField
* [x] TextEditor / TextView
* [x] TextField - limitCount, prompt
* [x] Refactor - SecureField
* [ ] Fix - padding()
* [ ] Picker
* [x] DatePicker
* [ ] DatePicker - Lunar Segment
* [ ] Configure Style Appearance - Color, Font
* [x] Swift Package Manager

![Image](https://drive.google.com/uc?export=view&id=1hMiMVD3qbRP6fWTKKsp4H7ASxYneAo1M)  

## Requirements
* iOS 16.0+
* macOS 13.0+
* Swift 6.0+

## Documentation
* [DocC Documentation](https://swift-man.github.io/docs/GoogleStyleSwiftUI/documentation/googlestyleswiftui/)

## Installation
```swift
dependencies: [
  .package(url: "https://github.com/swift-man/GoogleStyleSwiftUI.git", from: "1.1.0")
]
```

Add `GoogleStyleSwiftUI` to your target dependencies.

## DatePicker
`GSDatePicker`는 날짜만 선택합니다. `in:`을 생략하면 날짜 범위를 제한하지 않습니다.
오류 메시지가 있으면 설명 대신 표시합니다. `Date?`를 사용하면 미선택 상태에서 라벨만 표시됩니다.
초기 날짜가 필요한 경우 `Date` 바인딩도 사용할 수 있습니다.
선택한 날짜는 양 끝을 포함한 `in:` 범위 안에 있어야 합니다. 범위를 변경할 때 기존 날짜가
새 범위를 벗어나면 같은 시점에 유효한 날짜로 변경하거나, `Date?`라면 `nil`로 초기화하세요.
`alignment`로 날짜의 가로 정렬을 지정합니다. 기본값은 `.center`이며 `.leading`과 `.trailing`도 지원합니다.
라벨과 미선택 문구의 위치는 유지됩니다.
긴 미선택 문구는 필드 안에서 줄바꿈되며 필드 높이도 함께 늘어납니다.
날짜가 표시될 때 라벨이 한 줄에 들어가지 않거나 높이가 24pt를 넘으면 필드 위 별도 행으로 옮깁니다.
접근성 글자 크기에서는 항상 별도 행에 표시합니다.
미선택 필드를 누르면 시스템 달력이 열립니다. 체크 표시를 누르면 현재 날짜를 확정하고,
취소하거나 달력을 닫으면 미선택 상태를 유지합니다. 선택한 날짜는 기본 날짜 선택기로 수정할 수 있습니다.

첫 선택 화면의 VoiceOver 버튼 이름은 앱의 기본 문자열 카탈로그(`Localizable.xcstrings`)에서
`Cancel`과 `Confirm` 키를 찾습니다. 한국어 번역은 각각 `취소`, `확인`으로 등록하세요.
번역이 없으면 영어 키가 그대로 표시됩니다.

```swift
import SwiftUI
import GoogleStyleSwiftUI

struct BirthdayView: View {
  @State private var birthday: Date? = nil
  @State private var upperBound = Date.now
  @State private var errorMessage = ""

  var body: some View {
    GSDatePicker(selection: $birthday,
                 in: Date.distantPast...upperBound,
                 placeholder: "생년월일",
                 alignment: .leading,
                 errorMessage: $errorMessage,
                 description: "오늘까지의 날짜를 선택하세요.")
  }
}
```

## TextField
`limit` 기본값은 `100`이며, `0` 이하 값은 안전한 최소값인 `1`로 정규화됩니다.

```swift
import SwiftUI
import GoogleStyleSwiftUI

struct ContentView: View {
  @State var text = ""
  @State var errorMessage = ""
  @FocusState var isFocused: Bool

  var body: some View {
    GSTextField(text: $text,
                limit: 10,
                placeholder: "사용자 이름",
                editingPlaceholder: "10자리",
                isFocused: $isFocused,
                errorMessage: $errorMessage,
                description: "문자, 숫자, 마침표를 사용할 수 있습니다.")
      .padding(EdgeInsets(top: 0,
                        leading: 10,
                        bottom: 0,
                        trailing: 10))
  }
}
```

## Multiline TextField
`GSMultilineTextField`는 iOS 16 이상, macOS 13 이상에서 세로 확장 입력을 지원합니다.

```swift
import SwiftUI
import GoogleStyleSwiftUI

struct MemoView: View {
  @State var text = ""
  @State var errorMessage = ""
  @FocusState var isFocused: Bool

  var body: some View {
    GSMultilineTextField(text: $text,
                         limit: 4000,
                         placeholder: "내용",
                         editingPlaceholder: "엔터로 줄바꿈",
                         isFocused: $isFocused,
                         errorMessage: $errorMessage,
                         lineLimit: 1...8)
  }
}
```

## TextView
`GSTextView`는 SwiftUI `TextEditor` 기반의 긴 본문 입력을 지원합니다. SwiftUI 이름을 선호하면 `GSTextEditor` alias를 사용할 수 있습니다.

```swift
import SwiftUI
import GoogleStyleSwiftUI

struct ArticleView: View {
  @State var text = ""
  @State var errorMessage = ""
  @FocusState var isFocused: Bool

  var body: some View {
    GSTextView(text: $text,
               limit: 4000,
               placeholder: "본문",
               editingPlaceholder: "내용을 입력하세요.",
               isFocused: $isFocused,
               errorMessage: $errorMessage,
               description: "긴 문장을 입력할 수 있습니다.",
               minHeight: 140)
  }
}
```

macOS에서는 `GSTextView(...).fittingContent(maxHeight: 160).font(.system(size: 16))`으로
입력한 줄 수에 따라 높이를 조절할 수 있습니다. 한 줄일 때 테두리 안의 위아래 여백이 같고
자동 줄바꿈과 마지막 빈 줄도 높이에 반영됩니다. 최대 높이에 도달하면 내부에서 스크롤합니다.
부모가 더 작은 높이를 제안하면 그 높이를 상한으로 사용합니다. 빈 입력칸 안에 접힌 라벨도
상한을 적용받지만, 테두리에 걸치거나 별도 행에 표시되는 라벨은 최소 높이에 포함됩니다.
최대 높이는 배경 여백과 오류 또는 설명 영역을 포함하며, 공간이 부족할 때는 한 줄과 안내 문구를
표시하는 데 필요한 높이를 우선합니다. 이 모드에서는 생성자의 `minHeight`를 대체합니다.
가로 스크롤처럼 너비가 제한되지 않는 곳에서는 줄바꿈을 위해 `.frame(width: 300)`처럼 너비를 지정하세요.

## SecureField
```swift
import SwiftUI
import GoogleStyleSwiftUI

struct ContentView: View {
  @State var text = ""
  @State var errorMessage = ""
  @FocusState var isFocused: Bool

  var body: some View {
    GSSecureField(text: $text,
                  placeholder: "비밀번호",
                  isFocused: $isFocused,
                  errorMessage: $errorMessage)
  }
}
```

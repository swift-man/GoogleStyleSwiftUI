#if os(iOS)
import SwiftUI
import Testing
import UIKit
@testable import GoogleStyleSwiftUI

@MainActor
struct GSTextFieldLayoutTests {
  @Test(arguments: [DynamicTypeSize.large, .xxxLarge, .accessibility1, .accessibility5], [false, true])
  func fieldHasRoomForOneLine(size: DynamicTypeSize, isSecure: Bool) throws {
    let height = fittingHeight(FieldHost(isSecure: isSecure), size: size)
    let line = fittingHeight(Text(verbatim: "가Ag"), size: size)
    // 입력 글자의 위아래 여백은 10씩입니다.
    #expect(height + 1 >= line + 20)
  }

  @Test(arguments: [false, true])
  func defaultSizeKeepsTheOriginalHeight(isSecure: Bool) {
    #expect(abs(fittingHeight(FieldHost(isSecure: isSecure), size: .large) - 55) < 1)
  }

  @Test
  func longErrorMessageWrapsInsteadOfBeingCut() {
    let short = fittingHeight(FieldHost(errorMessage: "짧은 오류"), size: .large)
    let long = fittingHeight(
      FieldHost(errorMessage: "닉네임은 앞뒤 공백을 제거한 뒤 1~20자로 입력해 주세요. 다른 닉네임을 입력해 주세요."),
      size: .large)
    #expect(long > short + 10)
  }

  private func fittingHeight(_ view: some View, size: DynamicTypeSize) -> CGFloat {
    UIHostingController(rootView: view.environment(\.dynamicTypeSize, size))
      .sizeThatFits(in: CGSize(width: 320, height: CGFloat.greatestFiniteMagnitude)).height
  }
}

private struct FieldHost: View {
  var isSecure = false
  var errorMessage = ""
  @FocusState private var focused: Bool

  var body: some View {
    if isSecure {
      GSSecureField(text: .constant("Hello"), placeholder: "비밀번호",
                    isFocused: $focused, errorMessage: .constant(errorMessage))
    } else {
      GSTextField(text: .constant("Hello"), placeholder: "닉네임",
                  isFocused: $focused, errorMessage: .constant(errorMessage))
    }
  }
}
#endif

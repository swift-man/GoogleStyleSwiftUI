//
//  GSInputContainerMetrics.swift
//  GoogleStyleUI
//

import CoreGraphics

/// The padding an input adds around its content when it is given a
/// `containerBackground`.
///
/// Use these values when you measure or size a container-backed input
/// yourself, so the measurement keeps up with the package.
public enum GSInputContainerMetrics {
  /// Padding on the leading and trailing edges.
  public static let horizontalPadding: CGFloat = 16
  /// Padding on the top and bottom edges at standard text sizes.
  /// `GSTextView` uses less at accessibility text sizes.
  public static let verticalPadding: CGFloat = 16
}

//
//  ToastSnapshotTests.swift
//  DesignLibrary
//
//  Created by ialbuquerque on 16/10/2026.
//

import SnapshotTesting
import SwiftUI
import Testing
import UIKit
@testable import DesignLibrary

@MainActor
@Suite
struct ToastSnapshotTests {
    /// Liquid Glass blurs slightly differently between runs (channel deltas of a few units).
    private static let perceptualPrecision: Float = 0.98
    private static let phone = ViewImageConfig.iPhone13
    private static let tablet = ViewImageConfig.iPadPro12_9(.portrait)
    private static let styles: [ToastStyle] = [
        .success(title: "Saved", message: "Your changes have been saved."),
        .info(message: "A message without a title, long enough to wrap onto a second line on a phone."),
        .warning(title: "Low battery", message: "Location tracking may stop."),
        .error(title: "Something went wrong", message: "Please try again.")
    ]

    @Test
    func toastStylesLight() {
        assertSnapshot(
            of: toastStack(),
            as: .image(drawHierarchyInKeyWindow: true, perceptualPrecision: Self.perceptualPrecision, layout: .sizeThatFits, traits: UITraitCollection(userInterfaceStyle: .light)))
    }

    @Test
    func toastStylesDark() {
        assertSnapshot(
            of: toastStack(),
            as: .image(drawHierarchyInKeyWindow: true, perceptualPrecision: Self.perceptualPrecision, layout: .sizeThatFits, traits: UITraitCollection(userInterfaceStyle: .dark)))
    }

    @Test
    func toastStylesLargeText() {
        assertSnapshot(
            of: toastStack().dynamicTypeSize(.accessibility3),
            as: .image(drawHierarchyInKeyWindow: true, perceptualPrecision: Self.perceptualPrecision, layout: .sizeThatFits))
    }

    @Test
    func toastPresenterCompactWidth() {
        assertSnapshot(of: presentedToast(), as: .image(drawHierarchyInKeyWindow: true, perceptualPrecision: Self.perceptualPrecision, layout: .device(config: Self.phone)))
    }

    @Test
    func toastPresenterRegularWidth() {
        assertSnapshot(of: presentedToast(), as: .image(drawHierarchyInKeyWindow: true, perceptualPrecision: Self.perceptualPrecision, layout: .device(config: Self.tablet)))
    }

    private func toastStack() -> some View {
        VStack(spacing: .empty) {
            ForEach(Self.styles, id: \.self) { style in
                ToastView(model: .init(style: style, shouldDismiss: { }))
            }
        }
        .frame(width: Self.phone.size?.width)
        .fixedSize(horizontal: false, vertical: true)
        .background(Color(uiColor: .systemBackground))
    }

    private func presentedToast() -> some View {
        LinearGradient(colors: [.blue, .orange], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            .toast(Self.styles[0], onDismiss: { })
    }
}

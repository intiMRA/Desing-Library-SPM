//
//  View+Toast.swift
//  DesignLibrary
//
//  Created by ialbuquerque on 16/10/2026.
//

import SwiftUI

public extension View {
    func toast(_ style: ToastStyle?, onDismiss: @escaping () -> Void) -> some View {
        modifier(ToastPresenter(style: style, onDismiss: onDismiss))
    }
}

private struct ToastPresenter: ViewModifier {
    private static let regularWidthFraction: CGFloat = 0.5

    let style: ToastStyle?
    let onDismiss: () -> Void

    @State private var containerWidth: CGFloat?

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var usesRegularLayout: Bool {
        horizontalSizeClass == .regular
    }
    #else
    private let usesRegularLayout = true
    #endif

    private var toastMaxWidth: CGFloat? {
        guard usesRegularLayout, let containerWidth else { return nil }
        return containerWidth * Self.regularWidthFraction
    }

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { width in
                containerWidth = width
            }
            .overlay(alignment: .bottom) {
                if let style {
                    ToastView(model: .init(style: style, shouldDismiss: onDismiss))
                        .frame(maxWidth: toastMaxWidth)
                        .id(style)
                }
            }
    }
}

#Preview {
    Color.gray.opacity(0.2)
        .ignoresSafeArea()
        .toast(.info(title: "title", message: "message"), onDismiss: { })
}

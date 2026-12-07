//
//  SwiftUIView.swift
//  DesignLibrary
//
//  Created by Inti Albuquerque on 19/09/2025.
//
import SwiftUI

extension View {
    @ViewBuilder
    func conditionalGlass(in shape: some Shape, tint: Color? = nil, legacyColor: Color? = nil) -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            if let tint {
                self
                    .glassEffect(.regular.tint(tint), in: shape)
            }
            else {
                self
                    .glassEffect(.regular, in: shape)
            }
        } else {
            if let legacyColor {
                self
                    .background(legacyColor, in: shape)
            }
            else {
                self
            }
        }
    }
}

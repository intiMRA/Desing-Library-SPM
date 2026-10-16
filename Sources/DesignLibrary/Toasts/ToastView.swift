//
//  ToastView.swift
//  DesignLibrary
//
//  Created by ialbuquerque on 18/03/2025.
//

import SwiftUI

public struct ToastView: View {
    let model: ToastModel
    
    public init(model: ToastModel) {
        self.model = model
    }
    
    private static let cornerRadius: CGFloat = 32
    private static let borderWidth: CGFloat = 2
    private static let glassTintOpacity: CGFloat = 0.2
    private static let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .circular)

    /// The window background on each platform; the fallback when glass is unavailable.
    private static var systemBackground: Color {
        #if canImport(UIKit)
        Color(uiColor: .systemBackground)
        #else
        Color(nsColor: .windowBackgroundColor)
        #endif
    }

    public var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .center) {
                    model.style.icon
                        .renderingMode(.template)
                        .foregroundStyle(model.style.color)
                        .padding(.horizontal, .xSmall)
                    
                    VStack(alignment: .leading, spacing: .xxxSmall) {
                        if let title = model.style.title {
                            Text(title)
                                .font(.headline)
                                .foregroundStyle(Color(.text))
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        
                        Text(model.style.message)
                            .font(.body)
                            .foregroundStyle(Color(.text))
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    Spacer()
                    
                    Button {
                        model.shouldDismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(model.style.color)
                    }
                }
                .padding()
                .conditionalGlass(
                    in: Self.shape,
                    tint: model.style.color.opacity(Self.glassTintOpacity),
                    legacyColor: Self.systemBackground)
                .overlay(
                    Self.shape
                        .stroke(model.style.color, lineWidth: Self.borderWidth)
                        .shadow(color: Color(.shadow).opacity(0.25), radius: 2, x: 1, y: 1)
                )
                .padding(.all, .large)

        }
        .task {
            await model.dismissAfterTimeout()
        }
    }
}

#Preview {
    VStack {
        
    }
    .sheet(isPresented: .constant(true)) {
        if #available(iOS 16.4, macOS 13.3, *) {
            VStack {
                ToastView(model: .init(style: .success(title: "title", message: "message"), shouldDismiss: { }))
                
                ToastView(model: .init(style: .info(title: "title", message: "message"), shouldDismiss: { }))
                
                ToastView(model: .init(style: .warning(title: "title", message: "message"), shouldDismiss: { }))
                
                ToastView(model: .init(style: .error(title: "title", message: "message"), shouldDismiss: { }))
            }
            .background(Color.clear)
            .presentationBackground(Color.clear)
        } else {
            // Fallback on earlier versions
        }
    }
}

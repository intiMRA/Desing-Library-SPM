//
//  LottieView.swift
//
//
//  Created by ialbuquerque on 22/05/23.
//

import SwiftUI
import Lottie

/// Whether the system is currently showing a light appearance, on whichever platform this
/// is compiled for.
private var isLightAppearance: Bool {
    #if canImport(UIKit)
    return UITraitCollection.current.userInterfaceStyle == .light
    #else
    return NSApplication.shared.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) != .darkAqua
    #endif
}

public enum DesignAnimations {
    //loading
    case jumpLoading
    case skipLoading
    case pigeonLoading
    case fountain
    case standardLoading
    
    var animationName: String {
        switch self {
        case .jumpLoading:
            return "jumpLoading"
        case .skipLoading:
            return isLightAppearance ? "skippingLoadingLight" : "skippingLoadingDark"
        case .pigeonLoading:
            return isLightAppearance ? "pigeonLoadingLight" : "pigeonLoadingDark"
        case .fountain:
            return isLightAppearance ? "fountainAnimationLight" : "fountainAnimationDark"
        case .standardLoading:
            return isLightAppearance ? "standardLoading" : "standardLoadingDark"
            
        }
    }
}

#if canImport(UIKit)
public struct LottieView: UIViewRepresentable {
    let lottieFile: DesignAnimations
    let loopMode: LottieLoopMode
    
    let animationView = LottieAnimationView()
    
    public init(lottieFile: DesignAnimations, loopMode: LottieLoopMode = .loop) {
        self.lottieFile = lottieFile
        self.loopMode = loopMode
    }
    
    public func makeUIView(context: Context) -> some UIView {
        let view = UIView(frame: .zero)
        attach(to: view)
        return view
    }
 
    public func updateUIView(_ uiView: UIViewType, context: Context) {}

    private func attach(to view: UIView) {
        animationView.animation = LottieAnimation.named(lottieFile.animationName, bundle: .module)
        animationView.contentMode = .scaleAspectFit
        animationView.loopMode = loopMode
        animationView.play()
 
        view.addSubview(animationView)
 
        animationView.translatesAutoresizingMaskIntoConstraints = false
        animationView.heightAnchor.constraint(equalTo: view.heightAnchor).isActive = true
        animationView.widthAnchor.constraint(equalTo: view.widthAnchor).isActive = true
    }
}
#else
public struct LottieView: NSViewRepresentable {
    let lottieFile: DesignAnimations
    let loopMode: LottieLoopMode
    
    let animationView = LottieAnimationView()
    
    public init(lottieFile: DesignAnimations, loopMode: LottieLoopMode = .loop) {
        self.lottieFile = lottieFile
        self.loopMode = loopMode
    }
    
    public func makeNSView(context: Context) -> some NSView {
        let view = NSView(frame: .zero)

        animationView.animation = LottieAnimation.named(lottieFile.animationName, bundle: .module)
        animationView.contentMode = .scaleAspectFit
        animationView.loopMode = loopMode
        animationView.play()
 
        view.addSubview(animationView)
 
        animationView.translatesAutoresizingMaskIntoConstraints = false
        animationView.heightAnchor.constraint(equalTo: view.heightAnchor).isActive = true
        animationView.widthAnchor.constraint(equalTo: view.widthAnchor).isActive = true
 
        return view
    }
 
    public func updateNSView(_ nsView: NSViewType, context: Context) {}
}
#endif

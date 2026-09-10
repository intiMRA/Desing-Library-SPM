//
//  Icon.swift
//  
//
//  Created by ialbuquerque on 4/06/23.
//

import Foundation
import SwiftUI

public enum IconNames: String {
    case list, bag, chevron, tick
}

public struct Icon: View {
    let iconName: IconNames
    let size: IconSize
    let color: Color
    
    public init(
        iconName: IconNames,
        size: IconSize = .standard,
        // `.primary` is black in light and white in dark on every platform, which is what the
        // trait-collection check was reproducing by hand — and UIKit does not exist on macOS.
        color: Color = .primary) {
            self.iconName = iconName
            self.size = size
            self.color = color
    }
    public var body: some View {
        Image(iconName.rawValue, bundle: .module)
            .icon(size: size, color: color)
    }
}

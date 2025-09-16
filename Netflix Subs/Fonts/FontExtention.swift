//
//  Helper.swift
//  Netflix Subs
//
//  Created by HaiDeR AwAn on 16/09/2025.
//

import Foundation
import SwiftUI

extension Color {
    static let customValueColor = Color(hex: "#1C1E22")
    static let customValueGrayColor = Color(hex: "#636A79")
    static let customTitleColor = Color(hex: "#636A79")
}

extension Text {
    
    func graphik(size: CGFloat = 18, style: AppFontStyle = .regular, color: Color = .customTitleColor) -> Text {
        
        switch style {
            
        case .regular:
            return font(.custom("GraphikTrial-Regular", size: size))
                .foregroundColor(color)
            
        case .medium:
            return font(.custom("GraphikTrial-Medium", size: size))
                .foregroundColor(color)
            
            
        case .bold:
            return font(.custom("GraphikTrial-Bold", size: size))
                .foregroundColor(color)
            
        case .semiBold:
            return font(.custom("GraphikTrial-Semibold", size: size))
                .foregroundColor(color)
            
        case .black:
            return font(.custom("GraphikTrial-Black", size: size))
                .foregroundColor(color)
            
        }
    }
}

enum AppFontStyle {
    
    /// 300
    case regular
    
    /// 400
    case medium
    
    /// 500
    case bold
    
    /// 700
    case semiBold
    
    /// 900
    case black
}

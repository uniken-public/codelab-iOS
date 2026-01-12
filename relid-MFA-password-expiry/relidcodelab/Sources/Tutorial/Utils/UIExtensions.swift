//
//  UIExtensions.swift
//  relidcodelab
//
//  UI utility extensions for animations
//
// Note: UIColor hex extension is in Sources/Uniken/Utils/UIColor+Extensions.swift
//

import UIKit

// MARK: - UIView Extension (Shake Animation)

extension UIView {
    /// Shake animation for error feedback
    func shake() {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.6
        animation.values = [-20, 20, -15, 15, -10, 10, -5, 5, 0]
        layer.add(animation, forKey: "shake")
    }
}

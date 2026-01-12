//
//  PaddedLabel.swift
//  relidcodelab
//
//  Purpose: UILabel subclass with internal padding support
//  Used for password policy display to match React Native padding style
//

import UIKit

/// UILabel with internal padding support
/// Matches React Native's padding: 16 style
@IBDesignable
class PaddedLabel: UILabel {

    /// Padding insets for the label
    @IBInspectable var topInset: CGFloat = 16.0
    @IBInspectable var bottomInset: CGFloat = 16.0
    @IBInspectable var leftInset: CGFloat = 16.0
    @IBInspectable var rightInset: CGFloat = 16.0

    var insets: UIEdgeInsets {
        return UIEdgeInsets(top: topInset, left: leftInset, bottom: bottomInset, right: rightInset)
    }

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        var size = super.intrinsicContentSize
        size.width += leftInset + rightInset
        size.height += topInset + bottomInset
        return size
    }

    override var bounds: CGRect {
        didSet {
            // Ensure multiline text wraps correctly
            preferredMaxLayoutWidth = bounds.width - (leftInset + rightInset)
        }
    }
}

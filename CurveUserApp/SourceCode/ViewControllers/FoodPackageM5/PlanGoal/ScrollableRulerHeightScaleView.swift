////
////  ScrollableRulerHeightScaleView.swift
////  CurveUserApp
////
////  Created by fluper on 21/10/24.
////
/////
//  Ruler.swift
//  verticalScale
//
//  Created by Navanindra Vats on 16/10/24.
//

import Foundation
import UIKit

protocol RulerViewDelegate: AnyObject {
    func rulerView(_ rulerView: RulerView, didChangeValue value: Int)
}

class RulerView: UIView {
    
    // Constants
    private let majorTickHeight: CGFloat = 30.0
    private let minorTickHeight: CGFloat = 15.0
    private let tickSpacing: CGFloat = 10.0
    private let majorTickInterval: Int = 5

    // Variables to track current unit and value range
    var minValue: Int = 50
    var maxValue: Int = 450
    var isMetric: Bool = true
    var rulerColor: UIColor = .green
    weak var delegate: RulerViewDelegate?

    // To hold the value indicator (arrow or line)
    let indicatorView = UIView()

    // Current value shown by the ruler
    private(set) var currentValue: Int = 50 {
        didSet {
            delegate?.rulerView(self, didChangeValue: currentValue)
        }
    }
    // Used to track the vertical scroll offset
    private var scrollOffset: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        setupIndicator()
        setupGestureRecognizer()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
        setupIndicator()
        setupGestureRecognizer()
    }
    
    func setValue(_ value: Int) {
            currentValue = max(min(value, maxValue), minValue)
            let ticksFromMin = currentValue - minValue
            scrollOffset = CGFloat(ticksFromMin) * tickSpacing
            setNeedsDisplay()
        }

    // Setup indicator view in the middle
    private func setupIndicator() {
        indicatorView.backgroundColor = .green
        indicatorView.frame = CGRect(x: 0, y: self.bounds.midY - 1, width: self.bounds.width, height: 2)
        self.addSubview(indicatorView)
    }

    // Setup gesture recognizer to detect panning
    private func setupGestureRecognizer() {
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture(_:)))
        self.addGestureRecognizer(panGesture)
    }

    // Handle panning on the ruler
    @objc private func handlePanGesture(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: self)

        // Update the scroll offset based on the drag
        scrollOffset -= translation.y
        gesture.setTranslation(.zero, in: self)

        // Correct the calculation for the total scrollable range
        let totalScrollableHeight = CGFloat(maxValue - minValue) * tickSpacing
        let maxScrollOffset = totalScrollableHeight - (bounds.height / 2)

        // Ensure scroll offset doesn't exceed bounds
        scrollOffset = max(min(scrollOffset, maxScrollOffset), 0)

        // Update the current value based on the scroll position
        updateCurrentValue()

        // Redraw the view
        setNeedsDisplay()
    }

    // Update the current value based on the scroll offset
    private func updateCurrentValue() {
        let ticksFromCenter = scrollOffset / tickSpacing
        let calculatedValue = minValue + Int(round(ticksFromCenter))
        currentValue = max(min(calculatedValue, maxValue), minValue)
    }

    // Draw the ruler and labels
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.setStrokeColor(rulerColor.cgColor)
        context.setLineWidth(2.0)
        let totalTicks = maxValue - minValue
        // Draw the ruler lines
        for tick in 0...totalTicks {
            let yPosition = rect.height / 2 - scrollOffset + (CGFloat(tick) * tickSpacing) // Adjusted for scrolling

            // Draw major and minor ticks
            if tick % majorTickInterval == 0 {
                context.move(to: CGPoint(x: rect.maxX - majorTickHeight, y: yPosition))
                context.addLine(to: CGPoint(x: rect.maxX, y: yPosition))
                
                let label = "\(minValue + tick)"
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 12),
                    .foregroundColor: UIColor.darkGray
                ]
                let textSize = label.size(withAttributes: attributes)
                let textRect = CGRect(x: rect.maxX - majorTickHeight - textSize.width - 4, y: yPosition - textSize.height / 2, width: textSize.width, height: textSize.height)
                label.draw(in: textRect, withAttributes: attributes)
            } else {
                context.move(to: CGPoint(x: rect.maxX - minorTickHeight, y: yPosition))
                context.addLine(to: CGPoint(x: rect.maxX, y: yPosition))
            }
        }
        
        context.strokePath()
    }

    // Ensure the indicator stays in the middle of the view
    override func layoutSubviews() {
        super.layoutSubviews()
        indicatorView.frame = CGRect(x: 0, y: self.bounds.midY - 1, width: self.bounds.width, height: 2)
    }
    
    // Update the ruler based on a new value
    func updateValue(_ value: Int) {
        currentValue = max(min(value, maxValue), minValue)
        let ticksFromMin = currentValue - minValue
        scrollOffset = CGFloat(ticksFromMin) * tickSpacing
        setNeedsDisplay()
    }
}

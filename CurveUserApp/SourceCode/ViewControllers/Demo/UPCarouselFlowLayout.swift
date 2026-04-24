//
//  UPCarouselFlowLayout.swift
//  UPCarouselFlowLayoutDemo
//
//  Created by Paul Ulric on 23/06/2016.
//  Copyright © 2016 Paul Ulric. All rights reserved.
//

import UIKit

public enum UPCarouselFlowLayoutSpacingMode {
    case fixed(spacing: CGFloat)
    case overlap(visibleOffset: CGFloat)
}

open class UPCarouselFlowLayout: UICollectionViewFlowLayout {
    
    fileprivate struct LayoutState {
        var size: CGSize
        var direction: UICollectionView.ScrollDirection
        func isEqual(_ otherState: LayoutState) -> Bool {
            return self.size.equalTo(otherState.size) && self.direction == otherState.direction
        }
    }
    
    @IBInspectable open var sideItemScale: CGFloat = 1.0
    @IBInspectable open var sideItemAlpha: CGFloat = 1.0
    @IBInspectable open var sideItemShift: CGFloat = 0.0
    open var spacingMode = UPCarouselFlowLayoutSpacingMode.fixed(spacing: 12)
    
    fileprivate var state = LayoutState(size: CGSize.zero, direction: .horizontal)
    
    override open func prepare() {
        super.prepare()
        let currentState = LayoutState(size: self.collectionView!.bounds.size, direction: self.scrollDirection)
        
        if !self.state.isEqual(currentState) {
            self.setupCollectionView()
            self.updateLayout()
            self.state = currentState
        }
        
        centerInitialContentOffset()
    }
    
    fileprivate func setupCollectionView() {
        guard let collectionView = self.collectionView else { return }
        if collectionView.decelerationRate != UIScrollView.DecelerationRate.fast {
            collectionView.decelerationRate = UIScrollView.DecelerationRate.fast
        }
    }
    
    fileprivate func updateLayout() {
        guard let collectionView = self.collectionView else { return }
        
        let collectionSize = collectionView.bounds.size
        let isHorizontal = (self.scrollDirection == .horizontal)
        
        let yInset = (collectionSize.height - self.itemSize.height) / 2
        let xInset = (collectionSize.width - self.itemSize.width) / 2
        self.sectionInset = UIEdgeInsets(top: yInset, left: xInset, bottom: yInset, right: xInset)
        
        let side = isHorizontal ? self.itemSize.width : self.itemSize.height
        let scaledItemOffset =  (side - side * self.sideItemScale) / 2
        switch self.spacingMode {
        case .fixed(let spacing):
            self.minimumLineSpacing = spacing - scaledItemOffset
        case .overlap(let visibleOffset):
            let fullSizeSideItemOverlap = visibleOffset + scaledItemOffset
            let inset = isHorizontal ? xInset : yInset
            self.minimumLineSpacing = inset - fullSizeSideItemOverlap
        }
    }
    
    override open func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        return true
    }
    
    override open func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let superAttributes = super.layoutAttributesForElements(in: rect),
              let attributes = NSArray(array: superAttributes, copyItems: true) as? [UICollectionViewLayoutAttributes]
        else { return nil }
        return attributes.map({ self.transformLayoutAttributes($0) })
    }
    
    fileprivate func transformLayoutAttributes(_ attributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
        guard let collectionView = self.collectionView else { return attributes }
        let isHorizontal = (self.scrollDirection == .horizontal)
        
        let collectionCenter = isHorizontal ? collectionView.frame.size.width / 2 : collectionView.frame.size.height / 2
        let offset = isHorizontal ? collectionView.contentOffset.x : collectionView.contentOffset.y
        let normalizedCenter = (isHorizontal ? attributes.center.x : attributes.center.y) - offset
        
        let maxDistance = (isHorizontal ? self.itemSize.width : self.itemSize.height) + self.minimumLineSpacing
        let distance = min(abs(collectionCenter - normalizedCenter), maxDistance)
        let ratio = (maxDistance - distance) / maxDistance
        
        let alpha = ratio * (1 - self.sideItemAlpha) + self.sideItemAlpha
        let scale = ratio * (1 - self.sideItemScale) + self.sideItemScale
        let shift = (1 - ratio) * self.sideItemShift
        attributes.alpha = alpha
        attributes.transform3D = CATransform3DScale(CATransform3DIdentity, scale, scale, 1)
        attributes.zIndex = Int(alpha * 10)
        
        if isHorizontal {
            attributes.center.y += shift
        } else {
            attributes.center.x += shift
        }
        
        return attributes
    }
    
    override open func targetContentOffset(forProposedContentOffset proposedContentOffset: CGPoint, withScrollingVelocity velocity: CGPoint) -> CGPoint {
        guard let collectionView = collectionView else { return super.targetContentOffset(forProposedContentOffset: proposedContentOffset, withScrollingVelocity: velocity) }
        
        let isHorizontal = (self.scrollDirection == .horizontal)
        let midSide = (isHorizontal ? collectionView.bounds.size.width : collectionView.bounds.size.height) / 2
        let proposedContentOffsetCenterOrigin = (isHorizontal ? proposedContentOffset.x : proposedContentOffset.y) + midSide
        
        let layoutAttributes = self.layoutAttributesForElements(in: collectionView.bounds) ?? []
        let closest = layoutAttributes.min { (attributes1, attributes2) -> Bool in
            let distance1 = abs((isHorizontal ? attributes1.center.x : attributes1.center.y) - proposedContentOffsetCenterOrigin)
            let distance2 = abs((isHorizontal ? attributes2.frame.minY : attributes2.center.y) - proposedContentOffsetCenterOrigin)
            if velocity.x >= 0{
                return distance1 < distance2
            }else{
               return distance1 > distance2
            }
            return true
        }
        
        guard let targetAttributes = closest else { return super.targetContentOffset(forProposedContentOffset: proposedContentOffset, withScrollingVelocity: velocity) }
        
        if isHorizontal {
            return CGPoint(x: floor(targetAttributes.center.x - midSide), y: proposedContentOffset.y)
        } else {
            return CGPoint(x: proposedContentOffset.x, y: floor(targetAttributes.center.y - midSide))
        }
    }
    
    private func adjustForInfiniteScrolling() {
        guard let collectionView = self.collectionView else { return }
        let contentWidth = collectionView.contentSize.width
        let contentHeight = collectionView.contentSize.height
        
        let centerOffsetX = (contentWidth - collectionView.bounds.size.width) / 2.0
        let centerOffsetY = (contentHeight - collectionView.bounds.size.height) / 2.0
        
        if collectionView.contentOffset.x < 0 {
            collectionView.contentOffset.x = centerOffsetX
        } else if collectionView.contentOffset.x > contentWidth - collectionView.bounds.size.width {
            collectionView.contentOffset.x = centerOffsetX
        }
        
        if collectionView.contentOffset.y < 0 {
            collectionView.contentOffset.y = centerOffsetY
        } else if collectionView.contentOffset.y > contentHeight - collectionView.bounds.size.height {
            collectionView.contentOffset.y = centerOffsetY
        }
    }
    
    private func centerInitialContentOffset() {
        guard let collectionView = self.collectionView else { return }
        let itemCount = collectionView.numberOfItems(inSection: 0)
        
        if itemCount == 0 { return } // No items to display
        
        // Defer centering to ensure the layout is ready
        DispatchQueue.main.async {
            if collectionView.contentOffset == .zero {
                let initialItemIndex = itemCount / 2
                let initialIndexPath = IndexPath(item: initialItemIndex, section: 0)
                
                if self.scrollDirection == .horizontal {
                    if let attributes = self.layoutAttributesForItem(at: initialIndexPath) {
                        let targetOffsetX = attributes.center.x - collectionView.bounds.size.width / 2
                        collectionView.setContentOffset(CGPoint(x: targetOffsetX, y: 0), animated: false)
                    }
                } else {
                    if let attributes = self.layoutAttributesForItem(at: initialIndexPath) {
                        let targetOffsetY = attributes.center.y - collectionView.bounds.size.height / 2
                        collectionView.setContentOffset(CGPoint(x: 0, y: targetOffsetY), animated: false)
                    }
                }
            }
        }
    }
}

//
//  IntrinsicCollectionView.swift
//  YetAnotherWeather
//
//  Created by vladukha on 20.02.2026.
//
import UIKit

// Subclassing for self sizing collection view
final class IntrinsicCollectionView: UICollectionView {

    override var intrinsicContentSize: CGSize {
        layoutIfNeeded()
        return contentSize
    }

    override func reloadData() {
        super.reloadData()
        invalidateIntrinsicContentSize()
    }
}

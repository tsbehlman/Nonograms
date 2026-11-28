//
//  Vector.swift
//  Pattern Painter
//
//  Created by Trevor Behlman on 9/22/25.
//

import CoreGraphics
import simd
import SwiftUI

typealias Vec2 = SIMD2<CGFloat.NativeType>

extension Vec2 {
    init<Number: BinaryInteger>(_ x: Number, _ y: Number) {
        self.init(CGFloat(x), CGFloat(y))
    }

    init(_ cgPoint: CGPoint) {
        self.init(cgPoint.x, cgPoint.y)
    }

    init(_ cgSize: CGSize) {
        self.init(cgSize.width, cgSize.height)
    }
}

extension CGPoint {
    init(_ vec2: Vec2) {
        self.init(x: vec2.x, y: vec2.y)
    }
}

extension CGSize {
    init(_ vec2: Vec2) {
        self.init(width: vec2.x, height: vec2.y)
    }
}

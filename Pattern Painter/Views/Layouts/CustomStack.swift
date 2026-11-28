//
//  CustomStack.swift
//  Pattern Painter
//
//  Created by Trevor Behlman on 11/27/26.
//

import SwiftUI

struct CustomStack: Layout {
    let axis: Axis
    let alignment: Alignment
    let spacing: CGFloat
    let reversed: Bool

    init(reversed: Bool = false, axis: Axis, alignment: Alignment = .center, spacing: CGFloat = 0) {
        self.axis = axis
        self.alignment = alignment
        self.spacing = spacing
        self.reversed = reversed
    }

    enum StackSubview {
        case spacer
        case subview(size: CGSize)
    }

    struct Cache {
        var numSpacers: CGFloat
        var totalContentSize: CGSize
        var totalSpacing: CGFloat
        var maxContentSize: CGSize
        var views: [StackSubview] = []
    }

    func makeCache(subviews: Subviews) -> Cache {
        var numSpacers = 0
        var totalContentSize: Vec2 = .zero
        var maxContentSize: CGSize = .zero
        let views: [StackSubview] = subviews.map { subview in
            if subview.priority == -.infinity {
                numSpacers += 1
                return .spacer
            } else {
                let size = subview.sizeThatFits(.infinity)
                totalContentSize += Vec2(size)
                maxContentSize.width = max(maxContentSize.width, size.width)
                maxContentSize.height = max(maxContentSize.height, size.height)
                return .subview(size: size)
            }
        }
        let totalSpacing = max(0, CGFloat(subviews.count - numSpacers - 1)) * spacing
        return Cache(numSpacers: CGFloat(numSpacers), totalContentSize: CGSize(totalContentSize), totalSpacing: totalSpacing, maxContentSize: maxContentSize, views: views)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        if axis == .horizontal {
            let preferredSize = CGSize(width: cache.totalContentSize.width + cache.totalSpacing, height: cache.maxContentSize.height)
            return CGSize(
                width: proposal.width ?? preferredSize.width,
                height: preferredSize.height.isFinite ? preferredSize.height : proposal.height ?? .infinity
            )
        } else {
            let preferredSize = CGSize(width: cache.maxContentSize.width, height: cache.totalContentSize.height + cache.totalSpacing)
            return CGSize(
                width: preferredSize.width.isFinite ? preferredSize.width : proposal.width ?? .infinity,
                height: proposal.height ?? preferredSize.height
            )
        }
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        let anchor: UnitPoint = axis == .horizontal
            ? alignment.vertical.anchor
            : alignment.horizontal.anchor

        let spacerSize = max(0, axis == .horizontal
             ? (bounds.width - cache.totalContentSize.width - cache.totalSpacing) / cache.numSpacers
             : (bounds.height - cache.totalContentSize.height - cache.totalSpacing) / cache.numSpacers
        )

        let orderedSubviews = reversed
            ? zip(AnyCollection(cache.views.reversed()), AnyCollection(subviews.reversed()))
            : zip(AnyCollection(cache.views), AnyCollection(subviews))

        var point = bounds.pointAt(anchor)

        if axis == .horizontal {
            point.x = bounds.minX
        } else {
            point.y = bounds.minY
        }

        let childProposal = ProposedViewSize(
            width: cache.maxContentSize.width.isFinite ? cache.maxContentSize.width : bounds.width,
            height: cache.maxContentSize.height.isFinite ? cache.maxContentSize.height : bounds.height
        )

        for (view, subview) in orderedSubviews {
            if axis == .horizontal {
                if case .subview(let size) = view {
                    subview.place(at: point, anchor: anchor, proposal: childProposal)
                    point.x += size.width + spacing
                } else {
                    point.x += spacerSize
                }
            } else {
                if case .subview(let size) = view {
                    subview.place(at: point, anchor: anchor, proposal: childProposal)
                    point.y += size.height + spacing
                } else {
                    point.y += spacerSize
                }
            }
        }
    }

    static var layoutProperties: LayoutProperties {
        var properties = LayoutProperties()
        properties.stackOrientation = .horizontal // or .vertical
        return properties
    }
}

extension HorizontalAlignment {
    var anchor: UnitPoint {
        switch self {
        case .leading: .topLeading
        case .center: .top
        case .trailing: .topTrailing
        default: .center
        }
    }
}

extension VerticalAlignment {
    var anchor: UnitPoint {
        switch self {
        case .top: .topLeading
        case .center: .leading
        case .bottom: .bottomLeading
        default: .center
        }
    }
}

extension CGRect {
    func pointAt(_ unit: UnitPoint) -> CGPoint {
        CGPoint(x: origin.x + width * unit.x, y: origin.y + height * unit.y)
    }
}

#Preview {
    VStack {
        Spacer()
        VStack {
            HStack(alignment: .center, spacing: 12) {
                Text("A")
                Spacer()
                Text("B")
                Text("C")
            }.background(.cyan)
            CustomStack(reversed: false, axis: .horizontal, alignment: .center, spacing: 12) {
                Text("A")
                Spacer()
                Text("B")
                Text("C")
            }.background(.cyan)
            CustomStack(reversed: true, axis: .horizontal, alignment: .center, spacing: 12) {
                Text("A")
                Text("B")
                Spacer()
                Text("C")
            }.background(.cyan)
        }
        HStack {
            VStack(alignment: .center, spacing: 12) {
                Text("A")
                Spacer()
                Text("B")
                Text("C")
            }.background(.cyan)
            CustomStack(reversed: false, axis: .vertical, alignment: .center, spacing: 12) {
                Text("A")
                Spacer()
                Text("B")
                Text("C")
            }.background(.cyan)
            CustomStack(reversed: true, axis: .vertical, alignment: .center, spacing: 12) {
                Text("A")
                Text("B")
                Spacer()
                Text("C")
            }.background(.cyan)
        }
        Spacer()
    }
}

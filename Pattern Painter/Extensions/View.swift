//
//  View.swift
//  Pattern Painter
//
//  Created by Trevor Behlman on 8/7/25.
//

import SwiftUI

extension View {
    func when(_ condition: Bool, @ViewBuilder body: (Self) -> some View) -> some View {
        if condition {
            return AnyView(body(self))
        } else {
            return AnyView(self)
        }
    }

    func when(_ condition: Bool, @ViewBuilder then thenView: (Self) -> some View, @ViewBuilder else elseView: (Self) -> some View) -> some View {
        if condition {
            return AnyView(thenView(self))
        } else {
            return AnyView(elseView(self))
        }
    }
}

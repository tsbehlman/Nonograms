//
//  EnvironmentValues.swift
//  Pattern Painter
//
//  Created by Trevor Behlman on 7/8/25.
//

import SwiftUI

let defaultGameState = GameState()

struct Orientation {
    let axis: Axis
    let flipped: Bool
}

extension EnvironmentValues {
    @Entry var gameState = defaultGameState
    @Entry var puzzleMetrics = PuzzleMetrics(
        width: 5,
        height: 5,
        tileSize: AppDefaults.tileSize
    )
    @Entry var minPuzzleMetrics = PuzzleMetrics(
        width: 5,
        height: 5,
        tileSize: AppDefaults.minTileSize
    )
    @Entry var orientation = Orientation(axis: .vertical, flipped: false)
}

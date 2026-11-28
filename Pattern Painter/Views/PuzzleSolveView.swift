//
//  PuzzleSolveView.swift
//  Pattern Painter
//
//  Created by Trevor Behlman on 6/4/25.
//

import SwiftUI

private let gradientSize: CGFloat = 0.0625

struct PuzzleSolveView: View {
    @Binding var gameState: GameState
    @State var fitsView: Bool = false
    @State var showSettings = false
    @State var showNewGame = false

    @Environment(\.orientation) var orientation

    var controlBackground: LinearGradient {
        let colors = [
            Color(UIColor.systemBackground.withAlphaComponent(0)),
            Color(UIColor.systemBackground),
        ]
        let startValue: CGFloat = orientation.flipped ? 1 : 0
        let endValue: CGFloat = orientation.flipped ? startValue - gradientSize : startValue + gradientSize

        if orientation.axis == .horizontal {
            return LinearGradient(colors: colors, startPoint: UnitPoint(x: startValue, y: 0), endPoint: UnitPoint(x: endValue, y: 0))
        } else {
            return LinearGradient(colors: colors, startPoint: UnitPoint(x: 0, y: startValue), endPoint: UnitPoint(x: 0, y: endValue))
        }
    }

    var body: some View {
        CustomStack(reversed: orientation.flipped, axis: orientation.axis, alignment: .center, spacing: 0) {
            Spacer()
            Spacer()
            VStack(alignment: .center) {
                PuzzleMetricsProvider {
                    PuzzleGridView(fitsView: $fitsView)
                }
            }
                .when(orientation.axis == .horizontal, then: {
                    $0.frame(maxHeight: .infinity)
                }, else: {
                    $0.frame(maxWidth: .infinity)
                })
            ControlView(gameState: $gameState, fitsView: fitsView, showSettings: $showSettings, showNewGame: $showNewGame)
                .when(orientation.axis == .horizontal, then: {
                    $0
                        .padding(.horizontal, 24)
                        .padding(.vertical, 16)
                        .frame(maxHeight: 512)
                }, else: {
                    $0
                        .padding(.horizontal, 16)
                        .padding(.vertical, 24)
                        .frame(maxWidth: 512)
                })
                .background(controlBackground)
            Spacer()
                .background(Color(UIColor.systemBackground).containerRelativeFrame(.horizontal))
        }
            .ignoresSafeArea(.all)
            .environment(\.gameState, gameState)
            .sheet(isPresented: $showSettings) {
                SettingsView(gameState: $gameState)
                    .presentationDetents([.medium])
            }
            .sheet(isPresented: $showNewGame) {
                NewGameSheetView(gameState: $gameState)
            }
    }
}

#Preview {
    @Previewable @State var gameState = GameState().newGame(width: 5, height: 5, difficulty: .medium, validate: false)
    PuzzleSolveView(gameState: $gameState)
}

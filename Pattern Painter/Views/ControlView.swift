//
//  ControlView.swift
//  Pattern Painter
//
//  Created by Trevor Behlman on 6/2/25.
//

import SwiftUI

struct ControlModeButton: View {
    @Binding var mode: InteractionMode
    let control: TileState

    var body: some View {
        ControlButton(active: mode.tileState == control, disabled: false, bordered: false) {
            Group {
                if control == .blocked {
                    BlockedTileIcon()
                        .padding(2)
                } else {
                    FilledTileIcon()
                }
            }
        }
            .onTapGesture {
                mode = .fill(control)
            }
    }
}

struct ControlView: View {
    @StateObject var keyboardObserver = KeyboardObserver()
    @Binding var gameState: GameState
    let fitsView: Bool
    @Binding var showSettings: Bool
    @Binding var showNewGame: Bool
    @State var showClearDialog = false

    @Environment(\.orientation) var orientation

    var body: some View {
        CustomStack(reversed: orientation.axis == .horizontal, axis: orientation.axis.opposing, spacing: 12) {
            StaggeredStack(angle: .degrees(-45), spacing: 16) {
                ControlIconButton(icon: "gearshape")
                    .onTapGesture {
                        showSettings = true
                    }
                ControlIconButton(icon: "arrow.2.circlepath")
                    .when(gameState.isSolved) {
                        $0.background(RippleView())
                    }
                    .onTapGesture {
                        showNewGame = true
                    }
                ControlIconButton(icon: "questionmark")
                    .when(gameState.isEmpty) {
                        $0.background(RippleView())
                    }
                    .onTapGesture {
                        gameState.showHint()
                    }
            }
            Spacer()
            StaggeredStack(angle: .degrees(45), spacing: 16) {
                ControlModeButton(mode: $gameState.mode, control: .filled)
                ControlModeButton(mode: $gameState.mode, control: .blocked)
                ControlIconButton(icon: "arrow.up.and.down.and.arrow.left.and.right", active: gameState.mode.tileState == nil, bordered: false)
                    .onTapGesture {
                        gameState.mode = .move
                    }
            }
                .traceBackground(padding: 7, curvature: 21) {
                    $0.stroke(Color.primary.opacity(0.375)).fill(Color.primary.opacity(0.25))
                }
                .overlay(alignment: .bottom) {
                    HStack {
                        ControlIconButton(icon: "arrow.uturn.left", disabled: !gameState.hasUndo, size: .small)
                            .onTapGesture {
                                gameState.undo()
                            }
                            .onLongPressGesture {
                                if gameState.hasUndo {
                                    showClearDialog = true
                                }
                            }
                            .confirmationDialog("resetDialogTitle", isPresented: $showClearDialog, actions: {
                                Button(action: {
                                    gameState.clear()
                                    showClearDialog = false
                                }, label: {
                                    Text("resetDialogConfirm")
                                })
                                Button(action: {
                                    showClearDialog = false
                                }, label: {
                                    Text("resetDialogCancel")
                                })
                            }, message: {
                                Text("resetDialogTitle")
                            })
                        Spacer()
                        ControlIconButton(icon: "arrow.uturn.right", disabled: !gameState.hasRedo, size: .small)
                            .onTapGesture {
                                gameState.redo()
                            }
                    }
                }
        }
        .onChange(of: keyboardObserver.modifiers.contains(.option)) { _, isOptionPressed in
            if isOptionPressed {
                gameState.mode = .fill(.blocked)
            } else {
                gameState.mode = .fill(.filled)
            }
        }
    }
}

#Preview {
    @Previewable @State var gameState = GameState()
    @Previewable @State var showSettings = false
    @Previewable @State var showNewGame = false

    ControlView(gameState: $gameState, fitsView: false, showSettings: $showSettings, showNewGame: $showNewGame)
        .padding()
}

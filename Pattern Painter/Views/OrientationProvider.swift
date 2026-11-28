//
//  OrientationProvider.swift
//  Pattern Painter
//
//  Created by Trevor Behlman on 11/28/26.
//

import SwiftUI

final class OrientationState: ObservableObject {
    @Published var orientation: Orientation

    private var observer: NSObjectProtocol?
    private var supportedOrientations: Set<UIDeviceOrientation> = Set()

    init() {
        orientation = OrientationState.orientation
        let interfaceOrientations = Bundle.main.infoDictionary?["UISupportedInterfaceOrientations"] as? [String] ?? []
        for orientation in interfaceOrientations {
            if orientation == "UIInterfaceOrientationPortrait" {
                supportedOrientations.insert(.portrait)
            } else if orientation == "UIInterfaceOrientationPortraitUpsideDown" {
                supportedOrientations.insert(.portraitUpsideDown)
            } else if orientation == "UIInterfaceOrientationLandscapeLeft" {
                // Device orientation and interface orientation are reversed on the landscape axis
                supportedOrientations.insert(.landscapeRight)
            } else if orientation == "UIInterfaceOrientationLandscapeRight" {
                supportedOrientations.insert(.landscapeLeft)
            }
        }
        observer = NotificationCenter.default.addObserver(forName: UIDevice.orientationDidChangeNotification, object: nil, queue: OperationQueue.main) { [weak self] _ in
            guard let self, supportedOrientations.contains(UIDevice.current.orientation) else { return }
            self.orientation = OrientationState.orientation
        }
    }

    static var orientation: Orientation {
        let currentOrientation = UIDevice.current.orientation
        return Orientation(
            axis: currentOrientation.isLandscape
                ? .horizontal
                : .vertical,
            flipped: currentOrientation == .landscapeRight || currentOrientation == .portraitUpsideDown
         )
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }
}

struct OrientationProvider<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @StateObject var orientationState = OrientationState()

    var body: some View {
        content().environment(\.orientation, orientationState.orientation)
    }
}

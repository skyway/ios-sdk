//
//  RepresentableCameraPreviewView.swift
//
//  Created by Naoto Takahashi on 2022/12/26.
//  Copyright © 2025 NTT DOCOMO BUSINESS, Inc. All rights reserved.
//

import SkyWayRoom
import SwiftUI

struct RepresentableCameraPreviewView: UIViewRepresentable {
    typealias Context = UIViewRepresentableContext<Self>
    func makeUIView(context: Context) -> CameraPreviewView {
        return CameraPreviewView()
    }

    func updateUIView(_ uiView: CameraPreviewView, context: Context) {
        CameraVideoSource.shared().attach(uiView)
    }

    static func dismantleUIView(_ uiView: CameraPreviewView, coordinator: ()) {
        CameraVideoSource.shared().detach(uiView)
    }
}

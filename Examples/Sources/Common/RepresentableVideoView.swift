//
//  RepresentableVideoView.swift
//
//  Created by Naoto Takahashi on 2022/12/26.
//  Copyright © 2025 NTT DOCOMO BUSINESS, Inc. All rights reserved.
//

import SkyWayRoom
import SwiftUI

struct RepresentableVideoView: UIViewRepresentable {
    typealias UIViewType = VideoView
    typealias Context = UIViewRepresentableContext<Self>
    class Coordinator: NSObject {
        let view: RepresentableVideoView
        init(view: RepresentableVideoView) {
            self.view = view
        }
    }
    var stream: VideoStreamProtocol
    func makeUIView(context: Context) -> VideoView {
        let view = VideoView()
        view.videoContentMode = .scaleAspectFit
        return view
    }

    func updateUIView(_ uiView: VideoView, context: Context) {
        stream.attach(uiView)
    }

    func makeCoordinator() -> Coordinator {
        return Coordinator(view: self)
    }

    static func dismantleUIView(_ uiView: VideoView, coordinator: Coordinator) {
        coordinator.view.stream.detach(uiView)
    }
}

//
//  PipVideoView.swift
//  PictureInPictureExample
//
//  Copyright © 2026 NTT DOCOMO BUSINESS, Inc. All rights reserved.
//

import AVKit
import SkyWayRoom
import SwiftUI

/// 映像を描画し、PiP の開始元となる View（Local / Remote 共通）
struct PipVideoView: UIViewRepresentable {
    typealias UIViewType = VideoView
    typealias Context = UIViewRepresentableContext<Self>

    let stream: PipVideoStream
    /// 画面上の表示と PiP の両方を左右反転するかどうか
    var isMirrored = false
    /// バックグラウンドに移行した際に自動で PiP を開始するかどうか
    var autoStartsPictureInPicture = false
    /// PictureInPictureController の生成後に呼ばれる
    let onPipControllerReady: (PictureInPictureController) -> Void
    /// PiP の表示状態が変わった際に呼ばれる
    let onPipActiveChanged: (Bool) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(stream: stream, onPipActiveChanged: onPipActiveChanged)
    }

    func makeUIView(context: Context) -> VideoView {
        let view = VideoView()
        view.videoContentMode = .scaleAspectFit
        // 画面上に映像を描画する
        stream.videoStream.attach(view)

        // 画面上の View と、PiP で表示する Stream を渡して生成する
        // PiP のウィンドウに表示する映像は SDK が描画する
        let pipController = stream.makePipController(sourceView: view)
        // PiP の開始・終了などの通知を Coordinator で受け取る
        pipController.delegate = context.coordinator
        context.coordinator.pipController = pipController
        context.coordinator.videoView = view
        // 開始・終了を操作できるよう ViewModel に渡す
        onPipControllerReady(pipController)
        return view
    }

    func updateUIView(_ uiView: VideoView, context: Context) {
        let pipController = context.coordinator.pipController
        // 画面上は transform で、PiP は isMirrored で左右反転する
        uiView.transform = isMirrored ? CGAffineTransform(scaleX: -1, y: 1) : .identity
        pipController?.isMirrored = isMirrored
        // バックグラウンドに移行した際に自動で PiP を開始するかどうかを設定する
        pipController?.canStartPictureInPictureAutomaticallyFromInline = autoStartsPictureInPicture
    }

    static func dismantleUIView(_ uiView: VideoView, coordinator: Coordinator) {
        // View の破棄時に画面上の描画を中止する
        coordinator.stream.videoStream.detach(uiView)
    }

    final class Coordinator: NSObject, AVPictureInPictureControllerDelegate {
        let stream: PipVideoStream
        let onPipActiveChanged: (Bool) -> Void
        // updateUIView で設定を反映するために保持する
        var pipController: PictureInPictureController?
        // 画面上の VideoView。PiP 中に非表示にするために参照する
        weak var videoView: VideoView?

        init(stream: PipVideoStream, onPipActiveChanged: @escaping (Bool) -> Void) {
            self.stream = stream
            self.onPipActiveChanged = onPipActiveChanged
        }

        func pictureInPictureControllerWillStartPictureInPicture(
            _ pictureInPictureController: AVPictureInPictureController
        ) {
            // PiP 中は画面上の表示を隠すと、開始・終了時のアニメーションが自然になる
            videoView?.isHidden = true
            onPipActiveChanged(true)
        }

        func pictureInPictureControllerDidStopPictureInPicture(
            _ pictureInPictureController: AVPictureInPictureController
        ) {
            videoView?.isHidden = false
            onPipActiveChanged(false)
        }

        func pictureInPictureController(
            _ pictureInPictureController: AVPictureInPictureController,
            failedToStartPictureInPictureWithError error: Error
        ) {
            videoView?.isHidden = false
            onPipActiveChanged(false)
        }
    }
}

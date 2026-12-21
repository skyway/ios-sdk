//
//  PipVideoStream.swift
//  PictureInPictureExample
//
//  Copyright © 2026 NTT DOCOMO BUSINESS, Inc. All rights reserved.
//

import SkyWayRoom
import UIKit

/// PiP で表示する Stream
enum PipVideoStream {
    case local(LocalVideoStream)
    case remote(RemoteVideoStream)

    /// 画面上の描画に使う Stream（attach / detach は Local / Remote 共通）
    var videoStream: VideoStreamProtocol {
        switch self {
        case .local(let stream): return stream
        case .remote(let stream): return stream
        }
    }

    /// 画面上の View と、PiP で表示する Stream を渡して PictureInPictureController を生成する
    func makePipController(sourceView: UIView) -> PictureInPictureController {
        switch self {
        case .local(let stream):
            return PictureInPictureController(sourceView: sourceView, stream: stream)
        case .remote(let stream):
            return PictureInPictureController(sourceView: sourceView, stream: stream)
        }
    }
}

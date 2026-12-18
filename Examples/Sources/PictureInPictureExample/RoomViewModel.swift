//
//  RoomViewModel.swift
//  PictureInPictureExample
//
//  Copyright © 2026 NTT DOCOMO BUSINESS, Inc. All rights reserved.
//

import Foundation
import SkyWayRoom

/// PiP で表示する映像
enum PipTarget {
    /// 自分の映像（LocalVideoStream）
    case local
    /// 相手の映像（RemoteVideoStream）
    case remote
}

@MainActor
final class RoomViewModel: ObservableObject, RoomDelegate {
    @Published var localVideoStream: LocalVideoStream?
    @Published var remoteVideoStream: RemoteVideoStream?
    /// Room に入室しているかどうか
    @Published var isJoined = false
    /// 入室・退出の処理中かどうか
    @Published var isBusy = false

    /// PiP で表示中の映像。PiP を表示していない間は nil
    @Published var activePipTarget: PipTarget?
    /// PipVideoView が生成した PictureInPictureController
    private var pipControllers: [PipTarget: PictureInPictureController] = [:]

    private var localAudioStream: LocalAudioStream?
    private var room: Room?
    private var localRoomMember: LocalRoomMember?
    private var isContextReady = false

    func start(roomName: String) async {
        isBusy = true
        defer { isBusy = false }

        // SkyWayのセットアップ
        if !isContextReady {
            let contextOptions: ContextOptions = .init()
            contextOptions.logLevel = .trace
            do {
                try await Context.setupForDev(
                    withAppId: SkyWayCredentials.appId,
                    secretKey: SkyWayCredentials.secretKey,
                    options: contextOptions)
                isContextReady = true
            } catch {
                print("[PictureInPicture] Setup failed. Check appId and secretKey.")
                return
            }
        }

        // Roomの作成
        let roomInit: Room.InitOptions = .init()
        roomInit.name = roomName
        guard let room = try? await Room.findOrCreate(with: roomInit) else {
            print("[PictureInPicture] Creating room failed.")
            return
        }

        // Roomへの参加
        let memberInit: Room.MemberInitOptions = .init()
        memberInit.name = "member_\(UUID().uuidString)"
        guard let member = try? await room.join(with: memberInit) else {
            print("[PictureInPicture] Join failed.")
            try? await room.dispose()
            return
        }
        self.room = room
        localRoomMember = member
        isJoined = true

        // カメラからの映像取得とUIへの表示
        if let camera = CameraVideoSource.supportedCameras().first(where: { $0.position == .front })
        {
            try? await CameraVideoSource.shared().startCapturing(with: camera, options: nil)
        } else {
            print("[PictureInPicture] Supported camera is not found.")
        }
        let videoStream = CameraVideoSource.shared().createStream()
        localVideoStream = videoStream

        // マイクからの音声取得
        let audioStream = MicrophoneAudioSource().createStream()
        localAudioStream = audioStream

        // StreamのPublish
        _ = try? await member.publish(videoStream, options: nil)
        _ = try? await member.publish(audioStream, options: nil)

        // Room内でStreamがPublishされるとroom(_:didPublishStreamOf:)が呼ばれるようにdelegateを登録します
        room.delegate = self

        // 入室時に他のMemberのPublicationをSubscribeします
        for publication in room.publications {
            await subscribe(publication)
        }
    }

    // Room内のMemberがPublishしているPublicationをSubscribeします
    private func subscribe(_ publication: RoomPublication) async {
        // 自身のPublicationは除く
        if publication.publisher == localRoomMember {
            return
        }
        guard
            let subscription = try? await localRoomMember?.subscribe(
                publicationId: publication.id, options: nil)
        else {
            return
        }
        // Videoの場合はremoteVideoStreamを更新して描画します
        if let videoStream = subscription.stream as? RemoteVideoStream {
            self.remoteVideoStream = videoStream
        }
    }

    // MARK: - PiP

    /// PipVideoView が生成した PictureInPictureController を保持する
    func setPipController(_ controller: PictureInPictureController, for target: PipTarget) {
        pipControllers[target] = controller
    }

    /// PiP の表示状態を activePipTarget に反映する
    func setPipActive(_ isActive: Bool, for target: PipTarget) {
        if isActive {
            activePipTarget = target
        } else if activePipTarget == target {
            // 別の映像の PiP が始まった後に届いた終了通知では、状態を戻さない
            activePipTarget = nil
        }
    }

    /// PiP を手動で開始する
    func startPictureInPicture(_ target: PipTarget) {
        guard let pipController = pipControllers[target],
            pipController.isPictureInPicturePossible
        else {
            return
        }
        pipController.startPictureInPicture()
    }

    /// PiP を手動で終了する
    func stopPictureInPicture() {
        guard let activePipTarget else { return }
        pipControllers[activePipTarget]?.stopPictureInPicture()
    }

    /// 通話を終了する
    func leave() async {
        isBusy = true
        defer { isBusy = false }

        // 退出処理より先に PiP を終了し、最後のフレームで止まった PiP ウィンドウが残らないようにする
        stopPictureInPicture()
        activePipTarget = nil

        // 映像の表示をやめる。PipVideoView とともに PictureInPictureController も解放する
        pipControllers.removeAll()
        remoteVideoStream = nil
        localVideoStream = nil
        localAudioStream = nil

        room?.delegate = nil
        try? await localRoomMember?.leave()
        try? await room?.dispose()
        CameraVideoSource.shared().stopCapturing()
        localRoomMember = nil
        room = nil
        isJoined = false
    }

    // MARK: - RoomDelegate

    nonisolated func room(_ room: Room, didPublishStreamOf publication: RoomPublication) {
        Task {
            await subscribe(publication)
        }
    }
}

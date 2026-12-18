//
//  ContentView.swift
//  PictureInPictureExample
//
//  Copyright © 2026 NTT DOCOMO BUSINESS, Inc. All rights reserved.
//

import SkyWayRoom
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = RoomViewModel()
    @State private var roomName: String = ""

    var body: some View {
        VStack {
            HStack {
                TextField("Room name", text: $roomName)
                    .textFieldStyle(.roundedBorder)
                    .disabled(viewModel.isJoined)

                if viewModel.isJoined {
                    Button("Leave") {
                        Task {
                            await viewModel.leave()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                } else {
                    Button("Join") {
                        Task {
                            await viewModel.start(roomName: roomName)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(roomName.isEmpty)
                }
            }
            .disabled(viewModel.isBusy)

            // 自分の映像
            ZStack {
                if let stream = viewModel.localVideoStream {
                    PipVideoView(
                        stream: .local(stream),
                        // 前面カメラの映像を鏡のように表示する
                        isMirrored: true,
                        onPipControllerReady: { viewModel.setPipController($0, for: .local) },
                        onPipActiveChanged: { viewModel.setPipActive($0, for: .local) }
                    )
                    // Stream が切り替わったら PipVideoView を作り直す
                    .id(ObjectIdentifier(stream))
                }

                // PiP 中は画面上の映像を非表示にし、代わりの表示を出す
                if viewModel.activePipTarget == .local {
                    Text("Picture in Picture で表示中")
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)

            // 相手の映像
            ZStack {
                if let stream = viewModel.remoteVideoStream {
                    PipVideoView(
                        stream: .remote(stream),
                        // バックグラウンドに移行した際に自動で PiP を開始する
                        // 自分の映像を PiP で表示している間は、相手の映像に切り替わらないよう無効にする
                        autoStartsPictureInPicture: viewModel.activePipTarget != .local,
                        onPipControllerReady: { viewModel.setPipController($0, for: .remote) },
                        onPipActiveChanged: { viewModel.setPipActive($0, for: .remote) }
                    )
                    .id(ObjectIdentifier(stream))
                }

                if viewModel.activePipTarget == .remote {
                    Text("Picture in Picture で表示中")
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)

            // PiP の操作ボタン
            HStack {
                if viewModel.activePipTarget == nil {
                    Button("PiP (Local)") {
                        viewModel.startPictureInPicture(.local)
                    }
                    .disabled(viewModel.localVideoStream == nil)

                    Button("PiP (Remote)") {
                        viewModel.startPictureInPicture(.remote)
                    }
                    .disabled(viewModel.remoteVideoStream == nil)
                } else {
                    Button("PiP を終了") {
                        viewModel.stopPictureInPicture()
                    }
                }
            }
            .buttonStyle(.bordered)
            .disabled(!PictureInPictureController.isPictureInPictureSupported)
        }
        .padding()
    }
}

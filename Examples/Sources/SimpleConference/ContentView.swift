//
//  ContentView.swift
//  SimpleConference
//
//  Created by Naoto Takahashi on 2023/01/17.
//  Copyright © 2025 NTT DOCOMO BUSINESS, Inc. All rights reserved.
//

import SkyWayRoom
import SwiftUI

struct ContentView: View {
    @ObservedObject var skyway: SkyWayViewModel = .init()
    @State var showingAlert: Bool = false
    @State var alertMessage: String = ""
    @State var roomNameText: String = ""
    @State var joinButtonTitle: String = "Join"
    @State var isP2P: Bool = true
    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack {
                        Image(systemName: isP2P ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(isP2P ? .green : .gray)
                        Text("P2P")
                    }.onTapGesture {
                        if !isP2P && !skyway.isJoined {
                            isP2P = !isP2P
                        }
                    }
                    HStack {
                        Image(systemName: !isP2P ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(!isP2P ? .green : .gray)
                        Text("SFU")
                    }.onTapGesture {
                        if isP2P && !skyway.isJoined {
                            isP2P = !isP2P
                        }
                    }
                }
                Section {
                    TextField("Enter Room name", text: $roomNameText)
                    HStack {
                        Spacer()
                        Text(joinButtonTitle)
                        Spacer()
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if skyway.isJoined {
                            Task {
                                joinButtonTitle = "Leaving..."
                                try? await skyway.leave()
                                joinButtonTitle = "Join"
                            }
                        } else {
                            if roomNameText.isEmpty {
                                alertMessage = "Room名を入力してください。"
                                showingAlert = true
                                return
                            }
                            Task {
                                joinButtonTitle = "Joining..."
                                guard let _ = try? await skyway.joinRoom(roomName: roomNameText)
                                else {
                                    return
                                }
                                joinButtonTitle = "Leave"
                                do {
                                    try await skyway.publishStreams(
                                        type: isP2P ? .P2P : .SFU, includeDataStream: false)
                                } catch {
                                    print("[App] Failed to publish streams: \(error)")
                                    return
                                }
                                for pub in skyway.remotePublications {
                                    guard let _ = try? await skyway.subscribe(publication: pub)
                                    else {
                                        return
                                    }
                                }
                            }
                        }
                    }
                } header: {
                    Text("Join Room")
                }
                Section {
                    RepresentableCameraPreviewView()
                        .aspectRatio(9 / 16, contentMode: .fit)
                        .padding()
                } header: {
                    Text("Your video")
                }
                Section {
                    ForEach(skyway.localSubscriptions.filter({ $0.stream is RemoteVideoStream })) {
                        sub in
                        VStack {
                            let videoStream = sub.stream as! RemoteVideoStream
                            RepresentableVideoView(stream: videoStream)
                                .aspectRatio(4 / 3, contentMode: .fit)
                                .background(Color.black)
                                .padding()
                            // SFUでPublishされた映像は、受信するエンコード設定を切り替えられます
                            if sub.publication?.type == .SFU {
                                Button {
                                    skyway.changePreferredEncoding(
                                        subscriptionId: sub.id, encodingId: skyway.highEncodeId)
                                } label: {
                                    Text("High")
                                        .frame(width: 200)
                                }.buttonStyle(.bordered)

                                Button {
                                    skyway.changePreferredEncoding(
                                        subscriptionId: sub.id, encodingId: skyway.lowEncodeId)
                                } label: {
                                    Text("Low")
                                        .frame(width: 200)
                                }.buttonStyle(.bordered)
                            }
                        }
                    }
                } header: {
                    Text("Subscribing video")
                }
            }
            .navigationTitle("SkyWay Example: Simple Conference")
            .navigationBarTitleDisplayMode(.inline)
        }.onAppear {
            Task {
                do {
                    skyway.isAutoSubscribing = true
                    try await skyway.setup()
                } catch {
                    alertMessage = "Setupに失敗しました。\nAuthTokenが正しく生成されているか確認してください。"
                    showingAlert = true
                }
            }
        }.alert(isPresented: $showingAlert) {
            Alert(title: Text(alertMessage))
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

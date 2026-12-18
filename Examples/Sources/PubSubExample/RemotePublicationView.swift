//
//  RemotePublicationView.swift
//
//  Created by Naoto Takahashi on 2023/01/16.
//  Copyright © 2025 NTT DOCOMO BUSINESS, Inc. All rights reserved.
//

import SkyWayRoom
import SwiftUI

struct RemotePublicationView: View {
    var skyway: SkyWayViewModel
    var publication: RoomPublication
    @State var subscription: RoomSubscription?
    var isSubscribed: Bool {
        return subscription != nil
    }
    var body: some View {
        HStack {
            Image(systemName: isSubscribed ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isSubscribed ? .green : .gray)
            let publisherId = publication.publisher?.id ?? "unknown"
            Text("\(publication.contentType.toString())\npublished by \(publisherId)")
                .font(.caption2)
            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture {
            Task {
                do {
                    if let sub = subscription {
                        try await skyway.unsubscribe(subscriptionId: sub.id)
                        subscription = nil
                    } else {
                        subscription = try await skyway.subscribe(publication: publication)
                    }
                } catch {
                    print("[App] Failed to change subscription: \(error)")
                }
            }
        }
    }
}

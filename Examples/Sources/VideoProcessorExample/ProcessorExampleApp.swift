//
//  VideoProcessorExampleApp.swift
//  VideoProcessorExample
//
//  Copyright © 2026 NTT DOCOMO BUSINESS, Inc. All rights reserved.
//

import SwiftUI

@main
struct VideoProcessorExampleApp: App {
    @State var isSimulator: Bool = false
    var body: some Scene {
        WindowGroup {
            ProcessorContentView()
                #if targetEnvironment(simulator)
                    .onAppear {
                        isSimulator = true
                    }.alert(isPresented: $isSimulator) {
                        Alert(title: Text("本サンプルはiPhone Simulatorをサポートしていません。実機から起動してください。"))
                    }
                #endif
        }
    }
}

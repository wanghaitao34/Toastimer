//
//  ToastimerApp.swift
//  Toastimer
//
//  Created by Hector on 2026/2/19.
//

import SwiftUI

@main
struct ToastimerApp: App {
    @State private var recordStore = RecordStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(recordStore)
        }
    }
}

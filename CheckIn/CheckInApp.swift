//
//  CheckInApp.swift
//  CheckIn
//
//  Created by Matheus Mendes on 10/23/26.
//

import SwiftUI
import FirebaseCore

@main
struct CheckInApp: App {
    @StateObject private var env: AppEnvironment

    init() {
        // Reads GoogleService-Info.plist. Must run before any Firebase call,
        // and AppEnvironment's services call Firestore.firestore(), so configure first.
        FirebaseApp.configure()
        _env = StateObject(wrappedValue: AppEnvironment())
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(env)          // the same env, fixing main's double-instance bug
                .task { await env.restoreSession() }
        }
    }
}

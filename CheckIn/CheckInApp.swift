//
//  CheckInApp.swift
//  CheckIn
//
//  Created by Matheus Mendes on 10/23/26.
//

import SwiftUI

@main
struct CheckInApp: App {
    @StateObject private var env = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(AppEnvironment())
        }
    }
}

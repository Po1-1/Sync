//
//  asyncApp.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 28/04/26.
//

import SwiftUI

@main
struct asyncApp: App {
    @StateObject private var viewModel = AppViewModel()
    
    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environmentObject(viewModel)
        }
    }
}

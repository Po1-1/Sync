//
//  ContentView.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 28/04/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject var viewModel = AppViewModel()
    
    var body: some View {
        Group {
            if viewModel.isAuthenticated {
                if viewModel.activeEvent == nil {
                    EventSelectionView()
                } else {
                    MainTabView()
                }
            } else {
                LoginView()
            }
        }
        .environmentObject(viewModel)
    }
}

#Preview {
    ContentView()
}

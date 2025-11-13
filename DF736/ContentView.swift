//
//  ContentView.swift
//  Lantern Valley Echo
//
//  Created by IGOR on 12/11/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameState = GameState()
    
    var body: some View {
        ZStack {
            if !gameState.userProgress.hasCompletedOnboarding {
                OnboardingView()
                    .environmentObject(gameState)
            } else {
                MainMenuView()
                    .environmentObject(gameState)
            }
        }
    }
}

#Preview {
    ContentView()
}

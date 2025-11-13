//
//  MainMenuView.swift
//  Lantern Valley Echo
//
//  Created by IGOR on 12/11/2025.
//

import SwiftUI

struct MainMenuView: View {
    @EnvironmentObject var gameState: GameState
    @State private var selectedGame: GameType? = nil
    @State private var showStatistics = false
    @State private var appearAnimation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "FCECC2")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Header
                        VStack(spacing: 8) {
                            // Sparks Display
                            HStack(spacing: 6) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 16))
                                    .foregroundColor(Color(hex: "F3A712"))
                                Text("\(gameState.userProgress.totalSparks)")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "3B2F2F"))
                                Text("Sparks")
                                    .font(.system(size: 16, weight: .regular))
                                    .foregroundColor(Color(hex: "3B2F2F").opacity(0.7))
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(hex: "F3A712").opacity(0.2))
                            )
                            .padding(.top, 80)
                        }
                        .scaleEffect(appearAnimation ? 1 : 0.9)
                        .opacity(appearAnimation ? 1 : 0)
                        
                        // Game Buttons
                        VStack(spacing: 20) {
                            GameButton(
                                title: "Word Builder",
                                icon: "textformat.abc",
                                description: "Build words from scattered letters"
                            ) {
                                selectedGame = .lightPath
                            }
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 20)
                            
                            GameButton(
                                title: "Space Defender",
                                icon: "triangle.fill",
                                description: "Shoot down incoming enemies"
                            ) {
                                selectedGame = .floatingShapes
                            }
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 20)
                            
                            GameButton(
                                title: "Spark Catcher",
                                icon: "sparkles",
                                description: "Catch falling sparks in your basket"
                            ) {
                                selectedGame = .rhythmSparks
                            }
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 20)
                            
                            // Statistics Button
                            Button(action: {
                                showStatistics = true
                            }) {
                                HStack {
                                    Image(systemName: "chart.bar.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(hex: "3B2F2F"))
                                    Text("Statistics")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(Color(hex: "3B2F2F"))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color(hex: "F3A712").opacity(0.5))
                                .cornerRadius(16)
                                .shadow(color: Color(hex: "3B2F2F").opacity(0.15), radius: 6, x: 0, y: 3)
                            }
                            .opacity(appearAnimation ? 1 : 0)
                            .offset(y: appearAnimation ? 0 : 20)
                        }
                        .padding(.horizontal, 30)
                        .padding(.top, 50)
                        .padding(.bottom, 40)
                    }
                }
                
                // Navigation Links
                NavigationLink(
                    destination: LightPathGameView(),
                    tag: .lightPath,
                    selection: $selectedGame
                ) { EmptyView() }
                
                NavigationLink(
                    destination: FloatingShapesGameView(),
                    tag: .floatingShapes,
                    selection: $selectedGame
                ) { EmptyView() }
                
                NavigationLink(
                    destination: RhythmSparksGameView(),
                    tag: .rhythmSparks,
                    selection: $selectedGame
                ) { EmptyView() }
                
                NavigationLink(
                    destination: StatisticsView(),
                    isActive: $showStatistics
                ) { EmptyView() }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appearAnimation = true
            }
        }
    }
}

struct GameButton: View {
    let title: String
    let icon: String
    let description: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(Color(hex: "3B2F2F"))
                    .frame(width: 50)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "3B2F2F"))
                    Text(description)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color(hex: "3B2F2F").opacity(0.7))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "3B2F2F").opacity(0.5))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .background(Color(hex: "F3A712"))
            .cornerRadius(16)
            .shadow(color: Color(hex: "3B2F2F").opacity(0.2), radius: 8, x: 0, y: 4)
        }
    }
}

enum GameType {
    case lightPath
    case floatingShapes
    case rhythmSparks
}


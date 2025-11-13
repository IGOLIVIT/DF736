//
//  StatisticsView.swift
//  Lantern Valley Echo
//
//  Created by IGOR on 12/11/2025.
//

import SwiftUI

struct StatisticsView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var gameState: GameState
    @State private var showResetAlert = false
    
    var body: some View {
        ZStack {
            Color(hex: "FCECC2")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "3B2F2F"))
                                .frame(width: 44, height: 44)
                                .background(Color(hex: "F3A712").opacity(0.3))
                                .cornerRadius(12)
                        }
                        
                        Spacer()
                        
                        Text("Statistics")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(hex: "3B2F2F"))
                        
                        Spacer()
                        
                        // Invisible spacer for symmetry
                        Color.clear
                            .frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 60)
                    .padding(.bottom, 30)
                    
                    // Stats Cards
                    VStack(spacing: 20) {
                        StatCard(
                            icon: "sparkles",
                            title: "Total Sparks Earned",
                            value: "\(gameState.userProgress.totalSparks)"
                        )
                        
                        StatCard(
                            icon: "gamecontroller.fill",
                            title: "Sessions Played",
                            value: "\(gameState.userProgress.sessionsPlayed)"
                        )
                        
                        StatCard(
                            icon: "chart.line.uptrend.xyaxis",
                            title: "Average Sparks per Session",
                            value: gameState.userProgress.sessionsPlayed > 0
                                ? String(format: "%.1f", Double(gameState.userProgress.totalSparks) / Double(gameState.userProgress.sessionsPlayed))
                                : "0.0"
                        )
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 40)
                    
                    // Divider
                    Rectangle()
                        .fill(Color(hex: "3B2F2F").opacity(0.1))
                        .frame(height: 1)
                        .padding(.horizontal, 30)
                        .padding(.bottom, 40)
                    
                    // Reset Button
                    Button(action: {
                        showResetAlert = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 18, weight: .semibold))
                            Text("Reset Progress")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: "3B2F2F"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "F3A712").opacity(0.4))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(hex: "3B2F2F").opacity(0.3), lineWidth: 2)
                        )
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 40)
                    
                    // Info text
                    Text("Resetting will clear all your earned sparks and session history")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color(hex: "3B2F2F").opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .alert(isPresented: $showResetAlert) {
            Alert(
                title: Text("Reset Progress"),
                message: Text("Are you sure you want to reset all your progress? This cannot be undone."),
                primaryButton: .destructive(Text("Reset")) {
                    gameState.resetProgress()
                },
                secondaryButton: .cancel()
            )
        }
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(Color(hex: "F3A712"))
            
            VStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "3B2F2F").opacity(0.7))
                    .multilineTextAlignment(.center)
                
                Text(value)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color(hex: "3B2F2F"))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(Color(hex: "F3A712").opacity(0.15))
        .cornerRadius(16)
        .shadow(color: Color(hex: "3B2F2F").opacity(0.1), radius: 8, x: 0, y: 4)
    }
}


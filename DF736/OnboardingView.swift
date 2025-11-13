//
//  OnboardingView.swift
//  Lantern Valley Echo
//
//  Created by IGOR on 12/11/2025.
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var gameState: GameState
    @State private var currentPage = 0
    @State private var opacity = 0.0
    @State private var scale = 0.8
    
    private let pages = [
        OnboardingPage(
            icon: "sparkles",
            title: "Welcome to the Valley",
            description: "Guide gentle light elements through serene and playful environments"
        ),
        OnboardingPage(
            icon: "lightbulb.fill",
            title: "Collect Light Sparks",
            description: "Earn sparks as you navigate through different interactive challenges"
        ),
        OnboardingPage(
            icon: "flame.fill",
            title: "Three Unique Journeys",
            description: "Explore paths, shapes, and rhythms in a warm, calming atmosphere"
        ),
        OnboardingPage(
            icon: "heart.fill",
            title: "Find Your Light",
            description: "Each moment is an invitation to curiosity and calm enjoyment"
        )
    ]
    
    var body: some View {
        ZStack {
            Color(hex: "FCECC2")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // Icon
                Image(systemName: pages[currentPage].icon)
                    .font(.system(size: 80))
                    .foregroundColor(Color(hex: "F3A712"))
                    .padding(.bottom, 40)
                    .opacity(opacity)
                    .scaleEffect(scale)
                
                // Title
                Text(pages[currentPage].title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color(hex: "3B2F2F"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 20)
                    .opacity(opacity)
                
                // Description
                Text(pages[currentPage].description)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(Color(hex: "3B2F2F").opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .lineSpacing(4)
                    .opacity(opacity)
                
                Spacer()
                
                // Page Indicators
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? Color(hex: "F3A712") : Color(hex: "3B2F2F").opacity(0.2))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 30)
                
                // Button
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            opacity = 0
                            scale = 0.8
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            currentPage += 1
                            withAnimation(.easeInOut(duration: 0.5)) {
                                opacity = 1
                                scale = 1
                            }
                        }
                    } else {
                        gameState.completeOnboarding()
                    }
                }) {
                    Text(currentPage < pages.count - 1 ? "Continue" : "Begin")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(hex: "3B2F2F"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "F3A712"))
                        .cornerRadius(16)
                        .shadow(color: Color(hex: "3B2F2F").opacity(0.2), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5)) {
                opacity = 1
                scale = 1
            }
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
}


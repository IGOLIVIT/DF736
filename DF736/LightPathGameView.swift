//
//  LightPathGameView.swift
//  Lantern Valley Echo
//
//  Created by IGOR on 12/11/2025.
//

import SwiftUI

struct LightPathGameView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var gameState: GameState
    
    @State private var currentLevel = 1
    @State private var targetWord = ""
    @State private var availableLetters: [LetterTile] = []
    @State private var selectedLetters: [LetterTile] = []
    @State private var score = 0
    @State private var wordsCompleted = 0
    @State private var gameOver = false
    @State private var showFeedback = false
    @State private var feedbackText = ""
    @State private var feedbackColor = Color(hex: "F3A712")
    @State private var sparksEarned = 0
    @State private var showLevelComplete = false
    
    private let totalLevels = 10
    
    // Words categorized by difficulty
    private let levelWords: [[String]] = [
        // Level 1 - 3 letter words
        ["SUN", "SKY", "DAY", "NEW", "WAY"],
        // Level 2 - 4 letter words
        ["FIRE", "GLOW", "CALM", "WARM", "HOPE"],
        // Level 3 - 4 letter words
        ["STAR", "MOON", "ECHO", "WAKE", "SING"],
        // Level 4 - 5 letter words
        ["LIGHT", "SPARK", "SHINE", "DREAM", "PEACE"],
        // Level 5 - 5 letter words
        ["MAGIC", "GRACE", "SMILE", "HEART", "TRUST"],
        // Level 6 - 6 letter words
        ["VALLEY", "GENTLE", "SPIRIT", "WONDER", "BRIGHT"],
        // Level 7 - 6 letter words
        ["SILENT", "WISDOM", "FLOWER", "NATURE", "SUMMER"],
        // Level 8 - 7 letter words
        ["LANTERN", "RADIANT", "HARMONY", "PEACEFUL"],
        // Level 9 - 7 letter words
        ["JOURNEY", "TWILIGHT", "ETERNAL", "FREEDOM"],
        // Level 10 - 8 letter words
        ["SERENITY", "TRANQUIL", "GLORIOUS", "GRACEFUL"]
    ]
    
    var currentWordList: [String] {
        levelWords[min(currentLevel - 1, levelWords.count - 1)]
    }
    
    var wordsPerLevel: Int {
        max(3, 6 - (currentLevel / 3)) // 5 words for early levels, 3 for later
    }
    
    var body: some View {
        ZStack {
            Color(hex: "FCECC2")
                .ignoresSafeArea()
            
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
                    
                    VStack(spacing: 4) {
                        Text("Word Builder")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(hex: "3B2F2F"))
                        HStack(spacing: 8) {
                            Text("Level \(currentLevel)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "F3A712"))
                            Text("•")
                                .foregroundColor(Color(hex: "3B2F2F").opacity(0.5))
                            Text("\(wordsCompleted)/\(wordsPerLevel)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "3B2F2F").opacity(0.7))
                        }
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "F3A712"))
                        Text("\(score)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "3B2F2F"))
                    }
                    .frame(width: 70, height: 44)
                    .background(Color(hex: "F3A712").opacity(0.3))
                    .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 20)
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Selected Letters Area
                        VStack(spacing: 12) {
                            Text("Build a word from letters:")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color(hex: "3B2F2F").opacity(0.7))
                                .padding(.top, 20)
                            
                            HStack(spacing: 8) {
                                ForEach(0..<targetWord.count, id: \.self) { index in
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(hex: "F3A712").opacity(0.2))
                                            .frame(width: 50, height: 60)
                                        
                                        if index < selectedLetters.count {
                                            Text(String(selectedLetters[index].letter))
                                                .font(.system(size: 28, weight: .bold))
                                                .foregroundColor(Color(hex: "3B2F2F"))
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 10)
                        
                        // Available Letters
                        VStack(spacing: 12) {
                            Text("Tap letters in order:")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "3B2F2F").opacity(0.6))
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(availableLetters) { tile in
                                    LetterTileView(tile: tile) {
                                        selectLetter(tile)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            Button(action: checkWord) {
                                Text("Submit Word")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "3B2F2F"))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color(hex: "F3A712"))
                                    .cornerRadius(16)
                            }
                            .disabled(selectedLetters.count != targetWord.count)
                            .opacity(selectedLetters.count == targetWord.count ? 1 : 0.5)
                            
                            Button(action: clearSelection) {
                                Text("Clear")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "3B2F2F"))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color(hex: "F3A712").opacity(0.3))
                                    .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal, 30)
                        .padding(.bottom, 40)
                    }
                }
                
                // Feedback Overlay
                if showFeedback {
                    ZStack {
                        Color.black.opacity(0.3)
                            .ignoresSafeArea()
                        
                        Text(feedbackText)
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(feedbackColor)
                            .padding(30)
                            .background(Color(hex: "FCECC2"))
                            .cornerRadius(20)
                            .shadow(radius: 10)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            
            // Level Complete Overlay
            if showLevelComplete {
                ZStack {
                    Color.black.opacity(0.5)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 60))
                            .foregroundColor(Color(hex: "F3A712"))
                        
                        Text("Level \(currentLevel) Complete!")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color(hex: "3B2F2F"))
                        
                        if currentLevel < totalLevels {
                            Button(action: {
                                nextLevel()
                            }) {
                                Text("Next Level")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "3B2F2F"))
                                    .frame(width: 200, height: 56)
                                    .background(Color(hex: "F3A712"))
                                    .cornerRadius(16)
                            }
                        }
                    }
                    .padding(40)
                    .background(Color(hex: "FCECC2"))
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.3), radius: 20)
                    .padding(.horizontal, 40)
                }
            }
            
            // Game Over Overlay
            if gameOver {
                ZStack {
                    Color.black.opacity(0.5)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 60))
                            .foregroundColor(Color(hex: "F3A712"))
                        
                        Text("All Levels Complete!")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color(hex: "3B2F2F"))
                        
                        Text("You earned \(sparksEarned) Sparks")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(Color(hex: "3B2F2F").opacity(0.8))
                        
                        HStack(spacing: 16) {
                            Button(action: {
                                presentationMode.wrappedValue.dismiss()
                            }) {
                                Text("Menu")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "3B2F2F"))
                                    .frame(width: 120, height: 50)
                                    .background(Color(hex: "F3A712").opacity(0.6))
                                    .cornerRadius(12)
                            }
                            
                            Button(action: {
                                resetGame()
                            }) {
                                Text("Play Again")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "3B2F2F"))
                                    .frame(width: 120, height: 50)
                                    .background(Color(hex: "F3A712"))
                                    .cornerRadius(12)
                            }
                        }
                        .padding(.top, 10)
                    }
                    .padding(40)
                    .background(Color(hex: "FCECC2"))
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.3), radius: 20)
                    .padding(.horizontal, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            startGame()
        }
    }
    
    func startGame() {
        score = 0
        currentLevel = 1
        wordsCompleted = 0
        gameOver = false
        loadNewWord()
    }
    
    func loadNewWord() {
        targetWord = currentWordList.randomElement() ?? "SPARK"
        selectedLetters = []
        
        // Create shuffled letters
        var letters = targetWord.map { String($0) }
        letters.shuffle()
        
        availableLetters = letters.enumerated().map { index, letter in
            LetterTile(letter: Character(letter), isUsed: false, originalIndex: index)
        }
    }
    
    func selectLetter(_ tile: LetterTile) {
        if tile.isUsed { return }
        
        if let index = availableLetters.firstIndex(where: { $0.id == tile.id }) {
            availableLetters[index].isUsed = true
            selectedLetters.append(tile)
        }
    }
    
    func clearSelection() {
        selectedLetters = []
        for index in availableLetters.indices {
            availableLetters[index].isUsed = false
        }
    }
    
    func checkWord() {
        let builtWord = selectedLetters.map { String($0.letter) }.joined()
        
        if builtWord == targetWord {
            // Correct!
            score += targetWord.count * currentLevel // Bonus for higher levels
            wordsCompleted += 1
            
            feedbackText = "Perfect! ✨"
            feedbackColor = Color(hex: "F3A712")
            showFeedback = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                showFeedback = false
                
                if wordsCompleted >= wordsPerLevel {
                    // Level complete
                    if currentLevel < totalLevels {
                        showLevelComplete = true
                    } else {
                        endGame()
                    }
                } else {
                    loadNewWord()
                }
            }
        } else {
            // Wrong
            feedbackText = "Try Again"
            feedbackColor = Color(hex: "3B2F2F")
            showFeedback = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                showFeedback = false
                clearSelection()
            }
        }
    }
    
    func nextLevel() {
        currentLevel += 1
        wordsCompleted = 0
        showLevelComplete = false
        loadNewWord()
    }
    
    func endGame() {
        gameOver = true
        sparksEarned = max(score, 1)
        gameState.addSparks(sparksEarned)
    }
    
    func resetGame() {
        gameOver = false
        showLevelComplete = false
        startGame()
    }
}

struct LetterTile: Identifiable {
    let id = UUID()
    let letter: Character
    var isUsed: Bool
    let originalIndex: Int
}

struct LetterTileView: View {
    let tile: LetterTile
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(String(tile.letter))
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(tile.isUsed ? Color(hex: "3B2F2F").opacity(0.3) : Color(hex: "3B2F2F"))
                .frame(width: 70, height: 70)
                .background(tile.isUsed ? Color(hex: "F3A712").opacity(0.1) : Color(hex: "F3A712").opacity(0.4))
                .cornerRadius(12)
                .shadow(color: Color(hex: "3B2F2F").opacity(tile.isUsed ? 0 : 0.1), radius: 4)
        }
        .disabled(tile.isUsed)
    }
}

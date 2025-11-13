//
//  RhythmSparksGameView.swift
//  Lantern Valley Echo
//
//  Created by IGOR on 12/11/2025.
//

import SwiftUI

struct RhythmSparksGameView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var gameState: GameState
    
    @State private var currentLevel = 1
    @State private var basketPosition: CGFloat = 0
    @State private var fallingSparks: [FallingSpark] = []
    @State private var score = 0
    @State private var missed = 0
    @State private var gameOver = false
    @State private var spawnTimer: Timer?
    @State private var moveTimer: Timer?
    @State private var sparksEarned = 0
    @State private var gameAreaSize: CGSize = .zero
    @State private var sparksCaught = 0
    @State private var showLevelComplete = false
    
    private let totalLevels = 10
    
    // Level configuration
    var spawnInterval: Double {
        max(0.3, 0.7 - (Double(currentLevel) * 0.04)) // Faster spawning
    }
    
    var normalSparkSpeed: CGFloat {
        2.0 + (CGFloat(currentLevel) * 0.2) // Faster falling
    }
    
    var fastSparkSpeed: CGFloat {
        normalSparkSpeed * 1.6
    }
    
    var maxMissed: Int {
        max(5, 12 - currentLevel) // Fewer mistakes allowed
    }
    
    var sparksToCatch: Int {
        15 + (currentLevel * 5) // More sparks to catch per level
    }
    
    var goldenSparkChance: Double {
        min(0.25, 0.05 + (Double(currentLevel) * 0.02)) // More golden sparks
    }
    
    var body: some View {
        ZStack {
            Color(hex: "FCECC2")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        stopGame()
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
                        Text("Spark Catcher")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(hex: "3B2F2F"))
                        HStack(spacing: 8) {
                            Text("Level \(currentLevel)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "F3A712"))
                            Text("•")
                                .foregroundColor(Color(hex: "3B2F2F").opacity(0.5))
                            Text("\(sparksCaught)/\(sparksToCatch)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "3B2F2F").opacity(0.7))
                        }
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        Text("Miss: \(missed)/\(maxMissed)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: "3B2F2F").opacity(0.7))
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "F3A712"))
                            Text("\(score)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "3B2F2F"))
                        }
                    }
                    .frame(width: 80, height: 44)
                    .background(Color(hex: "F3A712").opacity(0.3))
                    .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 20)
                
                // Game Area
                GeometryReader { geometry in
                    ZStack(alignment: .topLeading) {
                        // Falling Sparks
                        ForEach(fallingSparks) { spark in
                            SparkView(spark: spark)
                                .offset(x: spark.position.x - 15, y: spark.position.y - 15)
                        }
                        
                        // Basket
                        VStack(spacing: 0) {
                            Spacer()
                            ZStack {
                                // Basket body
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(hex: "F3A712"))
                                    .frame(width: 80, height: 20)
                                
                                // Basket sides
                                HStack(spacing: 70) {
                                    Rectangle()
                                        .fill(Color(hex: "F3A712"))
                                        .frame(width: 5, height: 30)
                                    Rectangle()
                                        .fill(Color(hex: "F3A712"))
                                        .frame(width: 5, height: 30)
                                }
                                .offset(y: 15)
                            }
                            .offset(x: basketPosition)
                            .padding(.bottom, 40)
                        }
                        .frame(width: geometry.size.width, height: geometry.size.height)
                    }
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                if !gameOver && !showLevelComplete {
                                    let newPosition = value.location.x - geometry.size.width / 2
                                    basketPosition = max(-geometry.size.width / 2 + 50, min(geometry.size.width / 2 - 50, newPosition))
                                }
                            }
                    )
                    .onAppear {
                        gameAreaSize = geometry.size
                        startGame(in: geometry.size)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                
                // Instructions
                if fallingSparks.isEmpty && !gameOver && !showLevelComplete {
                    Text("Drag basket to catch falling sparks")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(hex: "3B2F2F").opacity(0.7))
                        .padding(.bottom, 30)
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
                        Image(systemName: missed >= maxMissed ? "xmark.circle.fill" : "sparkles")
                            .font(.system(size: 60))
                            .foregroundColor(Color(hex: "F3A712"))
                        
                        Text(missed >= maxMissed ? "Game Over" : "All Levels Complete!")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color(hex: "3B2F2F"))
                        
                        Text("Caught: \(score) sparks")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(Color(hex: "3B2F2F").opacity(0.8))
                        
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
    }
    
    func startGame(in size: CGSize) {
        gameOver = false
        score = 0
        currentLevel = 1
        missed = 0
        sparksCaught = 0
        sparksEarned = 0
        fallingSparks = []
        basketPosition = 0
        gameAreaSize = size
        showLevelComplete = false
        
        startLevel(in: size)
    }
    
    func startLevel(in size: CGSize) {
        fallingSparks = []
        
        // Spawn falling sparks
        spawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { _ in
            if !gameOver && !showLevelComplete {
                let randomX = CGFloat.random(in: 30...(gameAreaSize.width - 30))
                
                // Determine spark type based on level
                let sparkType: SparkType
                let randomValue = Double.random(in: 0...1)
                if randomValue < goldenSparkChance {
                    sparkType = .golden
                } else if randomValue < (goldenSparkChance + 0.3) {
                    sparkType = .fast
                } else {
                    sparkType = .normal
                }
                
                let newSpark = FallingSpark(
                    position: CGPoint(x: randomX, y: 0),
                    type: sparkType
                )
                fallingSparks.append(newSpark)
            }
        }
        
        // Move sparks and check catches
        moveTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            if !gameOver && !showLevelComplete {
                // Move sparks down
                for index in fallingSparks.indices {
                    let speed = fallingSparks[index].type == .fast ? fastSparkSpeed : normalSparkSpeed
                    fallingSparks[index].position.y += speed
                }
                
                // Check if spark reached bottom
                let reachedBottom = fallingSparks.filter { $0.position.y > gameAreaSize.height }
                if !reachedBottom.isEmpty {
                    missed += reachedBottom.count
                    fallingSparks.removeAll { $0.position.y > gameAreaSize.height }
                    
                    if missed >= maxMissed {
                        endGame()
                    }
                }
                
                // Check catches
                let basketX = gameAreaSize.width / 2 + basketPosition
                let basketY = gameAreaSize.height - 50
                
                for spark in fallingSparks {
                    let distance = sqrt(
                        pow(spark.position.x - basketX, 2) +
                        pow(spark.position.y - basketY, 2)
                    )
                    if distance < 50 {
                        score += spark.type.points
                        sparksCaught += 1
                        fallingSparks.removeAll { $0.id == spark.id }
                        
                        // Check level complete
                        if sparksCaught >= sparksToCatch {
                            completeLevel()
                        }
                    }
                }
            }
        }
    }
    
    func completeLevel() {
        stopGame()
        if currentLevel < totalLevels {
            showLevelComplete = true
        } else {
            endGame()
        }
    }
    
    func nextLevel() {
        currentLevel += 1
        sparksCaught = 0
        missed = 0
        showLevelComplete = false
        startLevel(in: gameAreaSize)
    }
    
    func endGame() {
        gameOver = true
        sparksEarned = max(score, 1)
        gameState.addSparks(sparksEarned)
        stopGame()
    }
    
    func stopGame() {
        spawnTimer?.invalidate()
        moveTimer?.invalidate()
        spawnTimer = nil
        moveTimer = nil
    }
    
    func resetGame() {
        stopGame()
        gameOver = false
        showLevelComplete = false
        score = 0
        currentLevel = 1
        missed = 0
        sparksCaught = 0
        sparksEarned = 0
        fallingSparks = []
        basketPosition = 0
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            startLevel(in: gameAreaSize)
        }
    }
}

struct FallingSpark: Identifiable {
    let id = UUID()
    var position: CGPoint
    let type: SparkType
}

enum SparkType: CaseIterable {
    case normal
    case golden
    case fast
    
    var points: Int {
        switch self {
        case .normal: return 1
        case .golden: return 3
        case .fast: return 2
        }
    }
    
    var color: Color {
        switch self {
        case .normal: return Color(hex: "F3A712")
        case .golden: return Color(hex: "F3A712").opacity(1.0)
        case .fast: return Color(hex: "3B2F2F").opacity(0.6)
        }
    }
    
    var size: CGFloat {
        switch self {
        case .normal: return 30
        case .golden: return 40
        case .fast: return 25
        }
    }
}

struct SparkView: View {
    let spark: FallingSpark
    @State private var rotation = 0.0
    
    var body: some View {
        Image(systemName: spark.type == .golden ? "star.fill" : "sparkle")
            .font(.system(size: spark.type.size))
            .foregroundColor(spark.type.color)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
            }
    }
}

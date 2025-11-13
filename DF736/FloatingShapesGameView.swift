//
//  FloatingShapesGameView.swift
//  Lantern Valley Echo
//
//  Created by IGOR on 12/11/2025.
//

import SwiftUI

struct FloatingShapesGameView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var gameState: GameState
    
    @State private var currentLevel = 1
    @State private var shipPosition: CGFloat = 0
    @State private var bullets: [Bullet] = []
    @State private var enemies: [Enemy] = []
    @State private var score = 0
    @State private var gameOver = false
    @State private var enemyTimer: Timer?
    @State private var moveTimer: Timer?
    @State private var sparksEarned = 0
    @State private var gameAreaSize: CGSize = .zero
    @State private var lives = 3
    @State private var enemiesKilled = 0
    @State private var showLevelComplete = false
    
    private let totalLevels = 10
    
    // Level configuration
    var enemySpawnInterval: Double {
        max(0.4, 1.5 - (Double(currentLevel) * 0.12)) // Faster spawning each level
    }
    
    var enemySpeed: CGFloat {
        1.5 + (CGFloat(currentLevel) * 0.3) // Faster enemies each level
    }
    
    var maxEnemiesOnScreen: Int {
        min(12, 4 + currentLevel) // More enemies each level
    }
    
    var enemiesToKill: Int {
        10 + (currentLevel * 3) // More enemies to kill per level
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
                        Text("Space Defender")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(hex: "3B2F2F"))
                        HStack(spacing: 8) {
                            Text("Level \(currentLevel)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "F3A712"))
                            Text("•")
                                .foregroundColor(Color(hex: "3B2F2F").opacity(0.5))
                            Text("\(enemiesKilled)/\(enemiesToKill)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "3B2F2F").opacity(0.7))
                        }
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        HStack(spacing: 4) {
                            ForEach(0..<lives, id: \.self) { _ in
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(Color(hex: "F3A712"))
                            }
                        }
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "F3A712"))
                            Text("\(score)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "3B2F2F"))
                        }
                    }
                    .frame(width: 70, height: 44)
                    .background(Color(hex: "F3A712").opacity(0.3))
                    .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 20)
                
                // Game Area
                GeometryReader { geometry in
                    ZStack(alignment: .topLeading) {
                        // Enemies
                        ForEach(enemies) { enemy in
                            Circle()
                                .fill(Color(hex: "3B2F2F").opacity(0.7))
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Image(systemName: "circle.fill")
                                        .font(.system(size: 8))
                                        .foregroundColor(Color(hex: "F3A712").opacity(0.5))
                                )
                                .offset(x: enemy.position.x - 15, y: enemy.position.y - 15)
                        }
                        
                        // Bullets
                        ForEach(bullets) { bullet in
                            Circle()
                                .fill(Color(hex: "F3A712"))
                                .frame(width: 8, height: 8)
                                .offset(x: bullet.position.x - 4, y: bullet.position.y - 4)
                        }
                        
                        // Ship
                        VStack(spacing: 0) {
                            Spacer()
                            Image(systemName: "triangle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(Color(hex: "F3A712"))
                                .rotationEffect(.degrees(180))
                                .offset(x: shipPosition)
                                .padding(.bottom, 40)
                        }
                        .frame(width: geometry.size.width, height: geometry.size.height)
                    }
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .contentShape(Rectangle())
                    .simultaneousGesture(
                        TapGesture()
                            .onEnded { _ in
                                if !gameOver && !showLevelComplete {
                                    shoot()
                                }
                            }
                    )
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                if !gameOver && !showLevelComplete {
                                    let newPosition = value.location.x - geometry.size.width / 2
                                    shipPosition = max(-geometry.size.width / 2 + 30, min(geometry.size.width / 2 - 30, newPosition))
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
                if enemies.isEmpty && !gameOver && !showLevelComplete {
                    Text("Drag to move • Tap to shoot")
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
                        Image(systemName: lives > 0 ? "sparkles" : "xmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(Color(hex: "F3A712"))
                        
                        Text(lives > 0 ? "All Levels Complete!" : "Game Over")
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
    }
    
    func startGame(in size: CGSize) {
        gameOver = false
        score = 0
        currentLevel = 1
        lives = 3
        sparksEarned = 0
        enemiesKilled = 0
        bullets = []
        enemies = []
        shipPosition = 0
        gameAreaSize = size
        showLevelComplete = false
        
        startLevel(in: size)
    }
    
    func startLevel(in size: CGSize) {
        bullets = []
        enemies = []
        
        // Spawn enemies
        enemyTimer = Timer.scheduledTimer(withTimeInterval: enemySpawnInterval, repeats: true) { _ in
            if !gameOver && !showLevelComplete && enemies.count < maxEnemiesOnScreen {
                let randomX = CGFloat.random(in: 30...(gameAreaSize.width - 30))
                let newEnemy = Enemy(position: CGPoint(x: randomX, y: 0))
                enemies.append(newEnemy)
            }
        }
        
        // Move everything
        moveTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            if !gameOver && !showLevelComplete {
                // Move bullets up
                for index in bullets.indices {
                    bullets[index].position.y -= 5
                }
                bullets.removeAll { $0.position.y < 0 }
                
                // Move enemies down
                for index in enemies.indices {
                    enemies[index].position.y += enemySpeed
                }
                
                // Check if enemy reached bottom
                if let enemyAtBottom = enemies.first(where: { $0.position.y > gameAreaSize.height }) {
                    enemies.removeAll { $0.id == enemyAtBottom.id }
                    lives -= 1
                    if lives <= 0 {
                        endGame()
                    }
                }
                
                // Check collisions
                for bullet in bullets {
                    for enemy in enemies {
                        let distance = sqrt(
                            pow(bullet.position.x - enemy.position.x, 2) +
                            pow(bullet.position.y - enemy.position.y, 2)
                        )
                        if distance < 20 {
                            score += 10 * currentLevel // More points for higher levels
                            enemiesKilled += 1
                            bullets.removeAll { $0.id == bullet.id }
                            enemies.removeAll { $0.id == enemy.id }
                            
                            // Check level complete
                            if enemiesKilled >= enemiesToKill {
                                completeLevel()
                            }
                            break
                        }
                    }
                }
            }
        }
    }
    
    func shoot() {
        let bulletX = gameAreaSize.width / 2 + shipPosition
        let bulletY = gameAreaSize.height - 60
        let newBullet = Bullet(position: CGPoint(x: bulletX, y: bulletY))
        bullets.append(newBullet)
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
        enemiesKilled = 0
        showLevelComplete = false
        startLevel(in: gameAreaSize)
    }
    
    func endGame() {
        gameOver = true
        sparksEarned = max(score / 10, 1)
        gameState.addSparks(sparksEarned)
        stopGame()
    }
    
    func stopGame() {
        enemyTimer?.invalidate()
        moveTimer?.invalidate()
        enemyTimer = nil
        moveTimer = nil
    }
    
    func resetGame() {
        stopGame()
        gameOver = false
        showLevelComplete = false
        score = 0
        currentLevel = 1
        lives = 3
        sparksEarned = 0
        enemiesKilled = 0
        bullets = []
        enemies = []
        shipPosition = 0
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            startLevel(in: gameAreaSize)
        }
    }
}

struct Bullet: Identifiable {
    let id = UUID()
    var position: CGPoint
}

struct Enemy: Identifiable {
    let id = UUID()
    var position: CGPoint
}

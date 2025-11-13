//
//  Models.swift
//  Lantern Valley Echo
//
//  Created by IGOR on 12/11/2025.
//

import Foundation
import Combine

struct UserProgress: Codable {
    var totalSparks: Int = 0
    var sessionsPlayed: Int = 0
    var hasCompletedOnboarding: Bool = false
    
    static func load() -> UserProgress {
        if let data = UserDefaults.standard.data(forKey: "UserProgress"),
           let progress = try? JSONDecoder().decode(UserProgress.self, from: data) {
            return progress
        }
        return UserProgress()
    }
    
    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: "UserProgress")
        }
    }
    
    static func reset() {
        UserDefaults.standard.removeObject(forKey: "UserProgress")
    }
}

class GameState: ObservableObject {
    @Published var userProgress: UserProgress
    
    init() {
        self.userProgress = UserProgress.load()
    }
    
    func addSparks(_ amount: Int) {
        userProgress.totalSparks += amount
        userProgress.sessionsPlayed += 1
        userProgress.save()
    }
    
    func completeOnboarding() {
        userProgress.hasCompletedOnboarding = true
        userProgress.save()
    }
    
    func resetProgress() {
        UserProgress.reset()
        userProgress = UserProgress()
    }
}


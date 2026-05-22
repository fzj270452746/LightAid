//
//  RoundScore.swift
//  LightAid
//

import Foundation

struct RoundScore: Codable, Equatable, Identifiable {
    let id: String
    var scores: [String: Int]

    init(id: String = UUID().uuidString, scores: [String: Int] = [:]) {
        self.id = id
        self.scores = scores
    }
}

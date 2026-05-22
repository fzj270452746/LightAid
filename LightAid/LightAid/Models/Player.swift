//
//  Player.swift
//  LightAid
//

import Foundation

struct Player: Codable, Equatable, Identifiable {
    let id: String
    var name: String

    static func defaultPlayers(count: Int) -> [Player] {
        (1...count).map { index in
            Player(id: UUID().uuidString, name: "Player \(index)")
        }
    }
}

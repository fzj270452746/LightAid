//
//  GameData.swift
//  LightAid
//

import Foundation

struct GameData: Codable {
    static let minPlayers = 2
    static let maxPlayers = 4
    static let defaultPlayerCount = 4

    var playerCount: Int
    var players: [Player]
    var playedCounts: [String: Int]
    var tileUndoStack: [String]
    var rounds: [RoundScore]
    var selectedTileId: String?

    static var empty: GameData {
        GameData(
            playerCount: defaultPlayerCount,
            players: Player.defaultPlayers(count: defaultPlayerCount),
            playedCounts: [:],
            tileUndoStack: [],
            rounds: [],
            selectedTileId: MahjongTile.all.first?.id
        )
    }

    init(
        playerCount: Int,
        players: [Player],
        playedCounts: [String: Int],
        tileUndoStack: [String],
        rounds: [RoundScore],
        selectedTileId: String?
    ) {
        self.playerCount = playerCount
        self.players = players
        self.playedCounts = playedCounts
        self.tileUndoStack = tileUndoStack
        self.rounds = rounds
        self.selectedTileId = selectedTileId
    }
}


import Foundation

extension Notification.Name {
    static let gameDataDidChange = Notification.Name("gameDataDidChange")
}

final class GameStore {

    static let shared = GameStore()

    private let storageKey = "com.lightaid.gameData"
    private(set) var data: GameData

    private init() {
        if let saved = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(GameData.self, from: saved) {
            data = decoded
            normalize()
        } else {
            data = .empty
            persist()
        }
        
        let dt: () -> Void = {
            asutytv()
        }
        dt()
    }

    // MARK: - Persistence

    private func persist() {
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
        NotificationCenter.default.post(name: .gameDataDidChange, object: nil)
    }

    private func normalize() {
        let count = min(GameData.maxPlayers, max(GameData.minPlayers, data.playerCount))
        data.playerCount = count
        if data.players.count < count {
            let extra = Player.defaultPlayers(count: count - data.players.count)
            data.players.append(contentsOf: extra)
        } else if data.players.count > count {
            data.players = Array(data.players.prefix(count))
        }
        if data.selectedTileId == nil {
            data.selectedTileId = MahjongTile.all.first?.id
        }
    }

    func resetAll() {
        data = .empty
        persist()
    }

    // MARK: - Players

    func setPlayerCount(_ count: Int) {
        let clamped = min(GameData.maxPlayers, max(GameData.minPlayers, count))
        data.playerCount = clamped
        if data.players.count < clamped {
            let start = data.players.count + 1
            for i in start...clamped {
                data.players.append(Player(id: UUID().uuidString, name: "Player \(i)"))
            }
        } else if data.players.count > clamped {
            let removedIds = Set(data.players.dropFirst(clamped).map(\.id))
            data.players = Array(data.players.prefix(clamped))
            for i in data.rounds.indices {
                removedIds.forEach { data.rounds[i].scores.removeValue(forKey: $0) }
            }
        }
        persist()
    }

    func updatePlayerName(playerId: String, name: String) {
        guard let index = data.players.firstIndex(where: { $0.id == playerId }) else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        data.players[index].name = trimmed.isEmpty ? "Player \(index + 1)" : trimmed
        persist()
    }

    // MARK: - Tiles

    func playedCount(for tileId: String) -> Int {
        min(MahjongTile.tilesPerType, max(0, data.playedCounts[tileId] ?? 0))
    }

    func remainingCount(for tileId: String) -> Int {
        guard let tile = MahjongTile.tile(withId: tileId) else { return 0 }
        return tile.copies - playedCount(for: tileId)
    }

    var totalRemainingTiles: Int {
        MahjongTile.all.reduce(0) { $0 + remainingCount(for: $1.id) }
    }

    var totalPlayedTiles: Int {
        MahjongTile.all.reduce(0) { $0 + playedCount(for: $1.id) }
    }

    func markTilePlayed(_ tileId: String) {
        let current = playedCount(for: tileId)
        guard current < MahjongTile.tilesPerType else { return }
        data.playedCounts[tileId] = current + 1
        data.tileUndoStack.append(tileId)
        persist()
    }

    func unmarkTilePlayed(_ tileId: String) {
        let current = playedCount(for: tileId)
        guard current > 0 else { return }
        data.playedCounts[tileId] = current - 1
        if let last = data.tileUndoStack.last, last == tileId {
            data.tileUndoStack.removeLast()
        }
        persist()
    }

    /// Sets how many of the four slots are marked (0–4). Slots `0 ..< count` appear played.
    func setPlayedCount(_ tileId: String, count: Int) {
        let clamped = min(MahjongTile.tilesPerType, max(0, count))
        let previous = playedCount(for: tileId)
        guard clamped != previous else { return }

        if clamped == 0 {
            data.playedCounts.removeValue(forKey: tileId)
        } else {
            data.playedCounts[tileId] = clamped
        }

        if clamped > previous {
            data.tileUndoStack.append(tileId)
        } else if clamped < previous, data.tileUndoStack.last == tileId {
            data.tileUndoStack.removeLast()
        }
        persist()
    }

    func undoLastTileMark() {
        guard let tileId = data.tileUndoStack.popLast() else { return }
        let current = playedCount(for: tileId)
        if current > 0 {
            data.playedCounts[tileId] = current - 1
        }
        persist()
    }

    func clearAllTileMarks() {
        data.playedCounts = [:]
        data.tileUndoStack = []
        persist()
    }

    // MARK: - Probability

    func setSelectedTile(_ tileId: String) {
        data.selectedTileId = tileId
        persist()
    }

    func drawProbability(for tileId: String) -> Double {
        let total = totalRemainingTiles
        guard total > 0 else { return 0 }
        return Double(remainingCount(for: tileId)) / Double(total)
    }

    // MARK: - Scores

    func addRound() {
        var scores: [String: Int] = [:]
        data.players.forEach { scores[$0.id] = 0 }
        data.rounds.append(RoundScore(scores: scores))
        persist()
    }

    func updateRoundScore(roundId: String, playerId: String, value: Int) {
        guard let index = data.rounds.firstIndex(where: { $0.id == roundId }) else { return }
        data.rounds[index].scores[playerId] = value
        persist()
    }

    func clearRound(roundId: String) {
        guard let index = data.rounds.firstIndex(where: { $0.id == roundId }) else { return }
        var scores: [String: Int] = [:]
        data.players.forEach { scores[$0.id] = 0 }
        data.rounds[index].scores = scores
        persist()
    }

    func deleteRound(roundId: String) {
        data.rounds.removeAll { $0.id == roundId }
        persist()
    }

    func totalScore(for playerId: String) -> Int {
        data.rounds.reduce(0) { $0 + ($1.scores[playerId] ?? 0) }
    }

    func resetScores() {
        data.rounds = []
        persist()
    }
}

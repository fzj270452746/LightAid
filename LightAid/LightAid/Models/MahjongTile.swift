//
//  MahjongTile.swift
//  LightAid
//

import Foundation

enum TileSuit: String, Codable, CaseIterable {
    case characters
    case bamboos
    case dots
    case honors
}

struct MahjongTile: Codable, Equatable, Hashable {
    let id: String
    let displayName: String
    let imageName: String
    let suit: TileSuit
    let copies: Int

    static let tilesPerType = 4

    static let all: [MahjongTile] = {
        var list: [MahjongTile] = []
        for n in 1...9 {
            list.append(MahjongTile(
                id: "ww\(n)",
                displayName: "\(n) Characters",
                imageName: "ww \(n)",
                suit: .characters,
                copies: tilesPerType
            ))
        }
        for n in 1...9 {
            list.append(MahjongTile(
                id: "tt\(n)",
                displayName: "\(n) Bamboos",
                imageName: "tt \(n)",
                suit: .bamboos,
                copies: tilesPerType
            ))
        }
        for n in 1...9 {
            list.append(MahjongTile(
                id: "tong\(n)",
                displayName: "\(n) Dots",
                imageName: "tong \(n)",
                suit: .dots,
                copies: tilesPerType
            ))
        }
        let honors: [(String, String, String)] = [
            ("dong", "East", "dong "),
            ("nan", "South", "nan"),
            ("xi", "West", "xi"),
            ("bei", "North", "bei"),
            ("zhong", "Red Dragon", "zhong"),
            ("fa", "Green Dragon", "fa"),
            ("bai", "White Dragon", "bai")
        ]
        for (id, name, image) in honors {
            list.append(MahjongTile(
                id: id,
                displayName: name,
                imageName: image,
                suit: .honors,
                copies: tilesPerType
            ))
        }
        return list
    }()

    static func tile(withId id: String) -> MahjongTile? {
        all.first { $0.id == id }
    }
}

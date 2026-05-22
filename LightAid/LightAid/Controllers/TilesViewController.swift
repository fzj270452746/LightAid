//
//  TilesViewController.swift
//  LightAid
//

import UIKit

final class TilesViewController: ThemedViewController {

    private let store = GameStore.shared

    private let statsPanel = AppTheme.styledPanel()
    private let remainingLabel = AppTheme.bodyLabel(text: "Remaining: 136", size: 16, weight: .semibold)
    private let playedLabel = AppTheme.bodyLabel(text: "Played: 0", size: 16, weight: .semibold)
    private let undoButton = AppTheme.secondaryButton(title: "Undo")
    private let clearButton = AppTheme.secondaryButton(title: "Clear Tiles")

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 8, left: 12, bottom: 20, right: 12)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.backgroundColor = .clear
        cv.allowsSelection = false
        cv.delaysContentTouches = false
        cv.delegate = self
        cv.dataSource = self
        cv.register(MahjongTileCell.self, forCellWithReuseIdentifier: MahjongTileCell.reuseId)
        cv.register(
            TileSectionHeader.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: TileSectionHeader.reuseId
        )
        return cv
    }()

    private let sections: [(String, TileSuit)] = [
        ("Characters (Wan)", .characters),
        ("Bamboos (Tiao)", .bamboos),
        ("Dots (Tong)", .dots),
        ("Honors", .honors)
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tile Wall"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "New Game",
            style: .plain,
            target: self,
            action: #selector(newGameTapped)
        )
        observeGameData(selector: #selector(reloadData))
        setupUI()
        reloadData()
    }

    private func setupUI() {
        view.addSubview(statsPanel)
        statsPanel.addSubview(remainingLabel)
        statsPanel.addSubview(playedLabel)
        view.addSubview(undoButton)
        view.addSubview(clearButton)
        view.addSubview(collectionView)

        undoButton.addTarget(self, action: #selector(undoTapped), for: .touchUpInside)
        clearButton.addTarget(self, action: #selector(clearTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            statsPanel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            statsPanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statsPanel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            remainingLabel.topAnchor.constraint(equalTo: statsPanel.topAnchor, constant: 12),
            remainingLabel.leadingAnchor.constraint(equalTo: statsPanel.leadingAnchor, constant: 16),
            playedLabel.topAnchor.constraint(equalTo: remainingLabel.bottomAnchor, constant: 6),
            playedLabel.leadingAnchor.constraint(equalTo: statsPanel.leadingAnchor, constant: 16),
            playedLabel.bottomAnchor.constraint(equalTo: statsPanel.bottomAnchor, constant: -12),
            undoButton.topAnchor.constraint(equalTo: statsPanel.bottomAnchor, constant: 10),
            undoButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            clearButton.centerYAnchor.constraint(equalTo: undoButton.centerYAnchor),
            clearButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.topAnchor.constraint(equalTo: undoButton.bottomAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func reloadData() {
        updateStats()
        refreshVisibleCells()
    }

    private func updateStats() {
        remainingLabel.text = "Remaining: \(store.totalRemainingTiles)"
        playedLabel.text = "Played: \(store.totalPlayedTiles)"
        undoButton.isEnabled = !store.data.tileUndoStack.isEmpty
        undoButton.alpha = undoButton.isEnabled ? 1 : 0.5
    }

    private func refreshVisibleCells() {
        for indexPath in collectionView.indexPathsForVisibleItems {
            guard let cell = collectionView.cellForItem(at: indexPath) as? MahjongTileCell else { continue }
            let tile = tiles(in: indexPath.section)[indexPath.item]
            cell.configure(tile: tile, played: store.playedCount(for: tile.id))
        }
    }

    @objc private func undoTapped() {
        store.undoLastTileMark()
    }

    @objc private func clearTapped() {
        let alert = UIAlertController(
            title: "Clear Tile Marks",
            message: "Reset all played tile marks?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Clear", style: .destructive) { _ in
            self.store.clearAllTileMarks()
        })
        present(alert, animated: true)
    }

    @objc private func newGameTapped() {
        confirmNewGame(from: navigationItem.rightBarButtonItem?.value(forKey: "view") as? UIView)
    }

    private func tiles(in section: Int) -> [MahjongTile] {
        let suit = sections[section].1
        return MahjongTile.all.filter { $0.suit == suit }
    }
}

extension TilesViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, MahjongTileCellDelegate {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        sections.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        tiles(in: section).count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MahjongTileCell.reuseId,
            for: indexPath
        ) as! MahjongTileCell
        let tile = tiles(in: indexPath.section)[indexPath.item]
        cell.configure(tile: tile, played: store.playedCount(for: tile.id))
        cell.delegate = self
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: TileSectionHeader.reuseId,
            for: indexPath
        ) as! TileSectionHeader
        header.titleLabel.text = sections[indexPath.section].0
        return header
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: 32)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let columns: CGFloat = 2
        let horizontalInset: CGFloat = 24
        let spacing: CGFloat = 8
        let width = (collectionView.bounds.width - horizontalInset - spacing * (columns - 1)) / columns
        return CGSize(width: floor(width), height: 112)
    }

    func tileCell(_ cell: MahjongTileCell, didTapSlot index: Int, tileId: String) {
        let played = store.playedCount(for: tileId)
        let newCount: Int
        if index < played {
            // Tap a dimmed slot → unmark this slot and any after it (left-to-right order).
            newCount = index
        } else {
            // Tap a bright slot → mark through this slot (0…index).
            newCount = min(index + 1, MahjongTile.tilesPerType)
        }
        guard newCount != played else { return }
        store.setPlayedCount(tileId, count: newCount)
        updateStats()
        guard let indexPath = collectionView.indexPath(for: cell) else { return }
        let tile = tiles(in: indexPath.section)[indexPath.item]
        cell.configure(tile: tile, played: store.playedCount(for: tile.id))
    }
}

// MARK: - Section Header

final class TileSectionHeader: UICollectionReusableView {

    static let reuseId = "TileSectionHeader"

    let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 15, weight: .bold)
        label.textColor = AppTheme.gold
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

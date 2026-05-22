//
//  ProbabilityViewController.swift
//  LightAid
//

import UIKit

final class ProbabilityViewController: ThemedViewController {

    private let store = GameStore.shared

    private let resultPanel = AppTheme.styledPanel()
    private let tileNameLabel = AppTheme.bodyLabel(text: "Select a tile", size: 18, weight: .bold)
    private let probabilityLabel: UILabel = {
        let label = AppTheme.bodyLabel(text: "0.00%", size: 42, weight: .bold)
        label.textAlignment = .center
        label.textColor = AppTheme.gold
        return label
    }()
    private let formulaLabel = AppTheme.bodyLabel(
        text: "Remaining ÷ Wall Total",
        size: 13,
        weight: .medium
    )
    private let detailLabel = AppTheme.bodyLabel(text: "", size: 14)

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 6
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 4, left: 12, bottom: 16, right: 12)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.backgroundColor = .clear
        cv.delegate = self
        cv.dataSource = self
        cv.register(ProbabilityTileCell.self, forCellWithReuseIdentifier: ProbabilityTileCell.reuseId)
        return cv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Draw Odds"
        observeGameData(selector: #selector(reloadData))
        setupUI()
        reloadData()
    }

    private func setupUI() {
        formulaLabel.textColor = UIColor(white: 1, alpha: 0.6)
        formulaLabel.textAlignment = .center
        detailLabel.textAlignment = .center

        view.addSubview(resultPanel)
        resultPanel.addSubview(tileNameLabel)
        resultPanel.addSubview(probabilityLabel)
        resultPanel.addSubview(formulaLabel)
        resultPanel.addSubview(detailLabel)
        view.addSubview(collectionView)

        tileNameLabel.textAlignment = .center
        NSLayoutConstraint.activate([
            resultPanel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            resultPanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            resultPanel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tileNameLabel.topAnchor.constraint(equalTo: resultPanel.topAnchor, constant: 14),
            tileNameLabel.leadingAnchor.constraint(equalTo: resultPanel.leadingAnchor, constant: 12),
            tileNameLabel.trailingAnchor.constraint(equalTo: resultPanel.trailingAnchor, constant: -12),
            probabilityLabel.topAnchor.constraint(equalTo: tileNameLabel.bottomAnchor, constant: 4),
            probabilityLabel.centerXAnchor.constraint(equalTo: resultPanel.centerXAnchor),
            formulaLabel.topAnchor.constraint(equalTo: probabilityLabel.bottomAnchor, constant: 2),
            formulaLabel.leadingAnchor.constraint(equalTo: resultPanel.leadingAnchor, constant: 12),
            formulaLabel.trailingAnchor.constraint(equalTo: resultPanel.trailingAnchor, constant: -12),
            detailLabel.topAnchor.constraint(equalTo: formulaLabel.bottomAnchor, constant: 6),
            detailLabel.leadingAnchor.constraint(equalTo: resultPanel.leadingAnchor, constant: 12),
            detailLabel.trailingAnchor.constraint(equalTo: resultPanel.trailingAnchor, constant: -12),
            detailLabel.bottomAnchor.constraint(equalTo: resultPanel.bottomAnchor, constant: -14),
            collectionView.topAnchor.constraint(equalTo: resultPanel.bottomAnchor, constant: 10),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func reloadData() {
        collectionView.reloadData()
        updateResult()
    }

    private func updateResult() {
        guard let tileId = store.data.selectedTileId,
              let tile = MahjongTile.tile(withId: tileId) else {
            tileNameLabel.text = "Select a tile"
            probabilityLabel.text = "—"
            detailLabel.text = ""
            return
        }
        let remaining = store.remainingCount(for: tileId)
        let total = store.totalRemainingTiles
        let probability = store.drawProbability(for: tileId)

        tileNameLabel.text = tile.displayName
        if total == 0 {
            probabilityLabel.text = "0.00%"
            detailLabel.text = "No tiles left in the wall"
        } else {
            probabilityLabel.text = String(format: "%.2f%%", probability * 100)
            detailLabel.text = "\(remaining) left ÷ \(total) wall = \(String(format: "%.4f", probability))"
        }
    }
}

extension ProbabilityViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        MahjongTile.all.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ProbabilityTileCell.reuseId,
            for: indexPath
        ) as! ProbabilityTileCell
        let tile = MahjongTile.all[indexPath.item]
        let remaining = store.remainingCount(for: tile.id)
        let selected = store.data.selectedTileId == tile.id
        cell.configure(tile: tile, remaining: remaining, selected: selected)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let tile = MahjongTile.all[indexPath.item]
        store.setSelectedTile(tile.id)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let columns: CGFloat = 4
        let spacing: CGFloat = 6
        let inset: CGFloat = 24
        let width = (collectionView.bounds.width - inset - spacing * (columns - 1)) / columns
        return CGSize(width: floor(width), height: floor(width))
    }
}

//
//  MahjongTileCell.swift
//  LightAid
//

import UIKit

protocol MahjongTileCellDelegate: AnyObject {
    func tileCell(_ cell: MahjongTileCell, didTapSlot index: Int, tileId: String)
}

final class MahjongTileCell: UICollectionViewCell {

    static let reuseId = "MahjongTileCell"
    private static let minSlotSize: CGFloat = 44

    weak var delegate: MahjongTileCellDelegate?

    private var tileId = ""
    private var playedCount = 0

    private let nameLabel = UILabel()
    private var slotButtons: [UIButton] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        contentView.backgroundColor = AppTheme.panelFill
        contentView.layer.cornerRadius = 10
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = AppTheme.panelBorder.cgColor

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = .systemFont(ofSize: 11, weight: .medium)
        nameLabel.textColor = AppTheme.paleGold
        nameLabel.textAlignment = .center
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.7
        contentView.addSubview(nameLabel)

        let slotsStack = UIStackView()
        slotsStack.translatesAutoresizingMaskIntoConstraints = false
        slotsStack.axis = .vertical
        slotsStack.spacing = 6
        slotsStack.distribution = .fillEqually
        contentView.addSubview(slotsStack)

        for row in 0..<2 {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = 6
            rowStack.distribution = .fillEqually
            for col in 0..<2 {
                let index = row * 2 + col
                let button = UIButton(type: .custom)
                button.tag = index
                button.imageView?.contentMode = .scaleAspectFit
                button.contentHorizontalAlignment = .fill
                button.contentVerticalAlignment = .fill
                button.contentEdgeInsets = UIEdgeInsets(top: 4, left: 2, bottom: 4, right: 2)
                button.layer.cornerRadius = 5
                button.clipsToBounds = true
                button.addTarget(self, action: #selector(slotTapped(_:)), for: .touchUpInside)
                slotButtons.append(button)
                rowStack.addArrangedSubview(button)
                NSLayoutConstraint.activate([
                    button.heightAnchor.constraint(greaterThanOrEqualToConstant: Self.minSlotSize),
                    button.widthAnchor.constraint(greaterThanOrEqualToConstant: Self.minSlotSize)
                ])
            }
            slotsStack.addArrangedSubview(rowStack)
        }

        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            slotsStack.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            slotsStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            slotsStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            slotsStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4)
        ])
    }

    func configure(tile: MahjongTile, played: Int) {
        tileId = tile.id
        playedCount = played
        nameLabel.text = tile.displayName
        let image = UIImage(named: tile.imageName)
        for (index, button) in slotButtons.enumerated() {
            let isPlayed = index < played
            button.setImage(image, for: .normal)
            button.alpha = isPlayed ? 0.25 : 1
            button.backgroundColor = isPlayed
                ? UIColor(white: 0, alpha: 0.35)
                : UIColor(white: 1, alpha: 0.08)
            button.layer.borderWidth = isPlayed ? 0 : 1
            button.layer.borderColor = AppTheme.gold.withAlphaComponent(0.5).cgColor
        }
    }

    @objc private func slotTapped(_ sender: UIButton) {
        delegate?.tileCell(self, didTapSlot: sender.tag, tileId: tileId)
    }
}

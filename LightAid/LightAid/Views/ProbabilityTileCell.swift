//
//  ProbabilityTileCell.swift
//  LightAid
//

import UIKit

final class ProbabilityTileCell: UICollectionViewCell {

    static let reuseId = "ProbabilityTileCell"

    private let imageView = UIImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        contentView.layer.cornerRadius = 10
        contentView.layer.borderWidth = 2

        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 5
        imageView.clipsToBounds = true
        contentView.addSubview(imageView)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6)
        ])
    }

    func configure(tile: MahjongTile, remaining: Int, selected: Bool) {
        imageView.image = UIImage(named: tile.imageName)

        if selected {
            contentView.backgroundColor = UIColor(red: 0.9, green: 0.65, blue: 0.2, alpha: 0.25)
            contentView.layer.borderColor = AppTheme.gold.cgColor
        } else {
            contentView.backgroundColor = AppTheme.panelFill
            contentView.layer.borderColor = AppTheme.panelBorder.cgColor
        }
        imageView.alpha = remaining > 0 ? 1 : 0.35
    }
}

//
//  PlayerTableCell.swift
//  LightAid
//

import UIKit

final class PlayerTableCell: UITableViewCell {

    static let reuseId = "PlayerTableCell"

    let nameField: UITextField = {
        let field = UITextField()
        field.translatesAutoresizingMaskIntoConstraints = false
        field.font = .systemFont(ofSize: 16, weight: .medium)
        field.textColor = AppTheme.paleGold
        field.tintColor = AppTheme.gold
        field.borderStyle = .none
        field.returnKeyType = .done
        field.autocorrectionType = .no
        return field
    }()

    private let indexLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14, weight: .bold)
        label.textColor = AppTheme.gold
        label.textAlignment = .center
        label.backgroundColor = UIColor(white: 1, alpha: 0.1)
        label.layer.cornerRadius = 14
        label.clipsToBounds = true
        return label
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        selectionStyle = .none
        contentView.addSubview(indexLabel)
        contentView.addSubview(nameField)

        NSLayoutConstraint.activate([
            indexLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            indexLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            indexLabel.widthAnchor.constraint(equalToConstant: 28),
            indexLabel.heightAnchor.constraint(equalToConstant: 28),
            nameField.leadingAnchor.constraint(equalTo: indexLabel.trailingAnchor, constant: 12),
            nameField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            nameField.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    func configure(index: Int, name: String) {
        indexLabel.text = "\(index)"
        nameField.text = name
    }
}

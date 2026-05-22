//
//  ScoresViewController.swift
//  LightAid
//

import UIKit

final class ScoresViewController: ThemedViewController {

    private let store = GameStore.shared

    private let totalsPanel = AppTheme.styledPanel()
    private let totalsStack = UIStackView()
    private let addRoundButton = AppTheme.primaryButton(title: "+ Add Round")
    private let resetScoresButton = AppTheme.secondaryButton(title: "Reset Scores")
    private let tableView = UITableView(frame: .zero, style: .plain)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Scores"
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
        totalsStack.translatesAutoresizingMaskIntoConstraints = false
        totalsStack.axis = .vertical
        totalsStack.spacing = 6

        view.addSubview(totalsPanel)
        totalsPanel.addSubview(totalsStack)
        view.addSubview(addRoundButton)
        view.addSubview(resetScoresButton)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorColor = AppTheme.panelBorder
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ScoreRoundCell.self, forCellReuseIdentifier: ScoreRoundCell.reuseId)
        view.addSubview(tableView)

        addRoundButton.addTarget(self, action: #selector(addRound), for: .touchUpInside)
        resetScoresButton.addTarget(self, action: #selector(resetScores), for: .touchUpInside)

        NSLayoutConstraint.activate([
            totalsPanel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            totalsPanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            totalsPanel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            totalsStack.topAnchor.constraint(equalTo: totalsPanel.topAnchor, constant: 12),
            totalsStack.leadingAnchor.constraint(equalTo: totalsPanel.leadingAnchor, constant: 16),
            totalsStack.trailingAnchor.constraint(equalTo: totalsPanel.trailingAnchor, constant: -16),
            totalsStack.bottomAnchor.constraint(equalTo: totalsPanel.bottomAnchor, constant: -12),
            addRoundButton.topAnchor.constraint(equalTo: totalsPanel.bottomAnchor, constant: 10),
            addRoundButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            resetScoresButton.centerYAnchor.constraint(equalTo: addRoundButton.centerYAnchor),
            resetScoresButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.topAnchor.constraint(equalTo: addRoundButton.bottomAnchor, constant: 10),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func reloadData() {
        rebuildTotals()
        tableView.reloadData()
    }

    private func rebuildTotals() {
        totalsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let title = AppTheme.bodyLabel(text: "Total Winnings", size: 14, weight: .bold)
        totalsStack.addArrangedSubview(title)
        for player in store.data.players {
            let total = store.totalScore(for: player.id)
            let sign = total >= 0 ? "+" : ""
            let row = AppTheme.bodyLabel(
                text: "\(player.name): \(sign)\(total)",
                size: 15,
                weight: .medium
            )
            row.textColor = total >= 0 ? AppTheme.gold : UIColor(red: 1, green: 0.55, blue: 0.45, alpha: 1)
            totalsStack.addArrangedSubview(row)
        }
        if store.data.players.isEmpty {
            totalsStack.addArrangedSubview(AppTheme.bodyLabel(text: "No players", size: 14))
        }
    }

    @objc private func addRound() {
        store.addRound()
    }

    @objc private func resetScores() {
        let alert = UIAlertController(
            title: "Reset Scores",
            message: "Clear all rounds and totals?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { _ in
            self.store.resetScores()
        })
        present(alert, animated: true)
    }

    @objc private func newGameTapped() {
        confirmNewGame(from: navigationItem.rightBarButtonItem?.value(forKey: "view") as? UIView)
    }

    private func editRound(at index: Int) {
        let round = store.data.rounds[index]
        let sheet = UIAlertController(title: "Round \(index + 1)", message: nil, preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: "Edit Scores", style: .default) { _ in
            self.presentScoreEntry(for: round)
        })
        sheet.addAction(UIAlertAction(title: "Clear Round", style: .destructive) { _ in
            self.store.clearRound(roundId: round.id)
        })
        sheet.addAction(UIAlertAction(title: "Delete Round", style: .destructive) { _ in
            self.store.deleteRound(roundId: round.id)
        })
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let popover = sheet.popoverPresentationController {
            popover.sourceView = tableView
            popover.sourceRect = tableView.rectForRow(at: IndexPath(row: index, section: 0))
        }
        present(sheet, animated: true)
    }

    private func presentScoreEntry(for round: RoundScore) {
        let alert = UIAlertController(
            title: "Enter Scores",
            message: "Positive = win, negative = loss",
            preferredStyle: .alert
        )
        var fields: [UITextField] = []
        for player in store.data.players {
            alert.addTextField { field in
                field.placeholder = player.name
                field.keyboardType = .numbersAndPunctuation
                let value = round.scores[player.id] ?? 0
                field.text = value == 0 ? "" : "\(value)"
            }
            if let field = alert.textFields?.last {
                fields.append(field)
            }
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { _ in
            for (i, player) in self.store.data.players.enumerated() where i < fields.count {
                let text = fields[i].text ?? ""
                let value = Int(text) ?? 0
                self.store.updateRoundScore(roundId: round.id, playerId: player.id, value: value)
            }
        })
        present(alert, animated: true)
    }
}

extension ScoresViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        store.data.rounds.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ScoreRoundCell.reuseId, for: indexPath) as! ScoreRoundCell
        let round = store.data.rounds[indexPath.row]
        cell.configure(roundIndex: indexPath.row + 1, round: round, players: store.data.players, store: store)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        editRound(at: indexPath.row)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        80
    }
}

// MARK: - Round Cell

final class ScoreRoundCell: UITableViewCell {

    static let reuseId = "ScoreRoundCell"

    private let titleLabel = AppTheme.bodyLabel(text: "", size: 16, weight: .bold)
    private let editIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "square.and.pencil")
        imageView.tintColor = AppTheme.gold
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    private let editLabel = AppTheme.bodyLabel(text: "Edit", size: 13, weight: .medium)
    private let editHintStack = UIStackView()
    private let headerStack = UIStackView()
    private let detailStack = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = AppTheme.panelFill
        selectionStyle = .default
        accessoryType = .none

        editLabel.textColor = AppTheme.gold
        editLabel.setContentHuggingPriority(.required, for: .horizontal)

        editHintStack.translatesAutoresizingMaskIntoConstraints = false
        editHintStack.axis = .horizontal
        editHintStack.spacing = 4
        editHintStack.alignment = .center
        editHintStack.addArrangedSubview(editIcon)
        editHintStack.addArrangedSubview(editLabel)

        headerStack.translatesAutoresizingMaskIntoConstraints = false
        headerStack.axis = .horizontal
        headerStack.spacing = 8
        headerStack.alignment = .center
        headerStack.addArrangedSubview(titleLabel)
        let headerSpacer = UIView()
        headerSpacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        headerStack.addArrangedSubview(headerSpacer)
        headerStack.addArrangedSubview(editHintStack)

        let panel = UIView()
        panel.translatesAutoresizingMaskIntoConstraints = false
        panel.backgroundColor = .clear
        contentView.addSubview(panel)
        panel.addSubview(headerStack)

        detailStack.translatesAutoresizingMaskIntoConstraints = false
        detailStack.axis = .vertical
        detailStack.spacing = 4
        panel.addSubview(detailStack)

        NSLayoutConstraint.activate([
            editIcon.widthAnchor.constraint(equalToConstant: 18),
            editIcon.heightAnchor.constraint(equalToConstant: 18),
            panel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            panel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            panel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            panel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            headerStack.topAnchor.constraint(equalTo: panel.topAnchor),
            headerStack.leadingAnchor.constraint(equalTo: panel.leadingAnchor),
            headerStack.trailingAnchor.constraint(equalTo: panel.trailingAnchor),
            detailStack.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 6),
            detailStack.leadingAnchor.constraint(equalTo: panel.leadingAnchor),
            detailStack.trailingAnchor.constraint(equalTo: panel.trailingAnchor),
            detailStack.bottomAnchor.constraint(equalTo: panel.bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(roundIndex: Int, round: RoundScore, players: [Player], store: GameStore) {
        titleLabel.text = "Round \(roundIndex)"
        detailStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for player in players {
            let value = round.scores[player.id] ?? 0
            let sign = value >= 0 ? "+" : ""
            let label = AppTheme.bodyLabel(text: "\(player.name): \(sign)\(value)", size: 14)
            label.textColor = value >= 0 ? AppTheme.paleGold : UIColor(red: 1, green: 0.6, blue: 0.5, alpha: 1)
            detailStack.addArrangedSubview(label)
        }
    }
}

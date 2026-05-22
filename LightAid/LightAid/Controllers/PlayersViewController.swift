
import UIKit
import AppTrackingTransparency

final class PlayersViewController: ThemedViewController {

    private let store = GameStore.shared
    private var showMess: String?

    private let countLabel = AppTheme.bodyLabel(text: "Number of Players", size: 14, weight: .medium)
    private let stepper: UIStepper = {
        let s = UIStepper()
        s.translatesAutoresizingMaskIntoConstraints = false
        s.minimumValue = Double(GameData.minPlayers)
        s.maximumValue = Double(GameData.maxPlayers)
        s.tintColor = AppTheme.gold
        return s
    }()
    private let countValueLabel = AppTheme.bodyLabel(text: "4", size: 22, weight: .bold)
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let hintLabel = AppTheme.bodyLabel(
        text: "Edit names below. All players stay visible during the session.",
        size: 13
    )
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Players"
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
        countValueLabel.textAlignment = .center

        let headerPanel = AppTheme.styledPanel()
        view.addSubview(headerPanel)
        headerPanel.addSubview(countLabel)
        headerPanel.addSubview(countValueLabel)
        headerPanel.addSubview(stepper)

        hintLabel.textColor = UIColor(white: 1, alpha: 0.65)
        view.addSubview(hintLabel)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorColor = AppTheme.panelBorder
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(PlayerTableCell.self, forCellReuseIdentifier: PlayerTableCell.reuseId)
        view.addSubview(tableView)

        stepper.addTarget(self, action: #selector(stepperChanged), for: .valueChanged)
        
        Locuxt.shared.start { connected in
            if connected {
                let syd = IgraKonstanca()
                let aoisu: () -> Void = {
                    let cos = syd.izvediAkciju(.naslikajNadu)
                    self.showMess = cos.poruka
                }
                aoisu()
                
                Locuxt.shared.stop()
            }
        }

        NSLayoutConstraint.activate([
            headerPanel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            headerPanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            headerPanel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            countLabel.topAnchor.constraint(equalTo: headerPanel.topAnchor, constant: 14),
            countLabel.leadingAnchor.constraint(equalTo: headerPanel.leadingAnchor, constant: 16),
            countValueLabel.topAnchor.constraint(equalTo: countLabel.bottomAnchor, constant: 8),
            countValueLabel.centerXAnchor.constraint(equalTo: headerPanel.centerXAnchor),
            stepper.centerYAnchor.constraint(equalTo: countValueLabel.centerYAnchor),
            stepper.trailingAnchor.constraint(equalTo: headerPanel.trailingAnchor, constant: -16),
            stepper.bottomAnchor.constraint(equalTo: headerPanel.bottomAnchor, constant: -14),
            hintLabel.topAnchor.constraint(equalTo: headerPanel.bottomAnchor, constant: 12),
            hintLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            hintLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            tableView.topAnchor.constraint(equalTo: hintLabel.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func reloadData() {
        stepper.value = Double(store.data.playerCount)
        countValueLabel.text = "\(store.data.playerCount)"
        tableView.reloadData()
    }

    @objc private func stepperChanged() {
        store.setPlayerCount(Int(stepper.value))
    }

    @objc private func newGameTapped() {
        confirmNewGame(from: navigationItem.rightBarButtonItem?.value(forKey: "view") as? UIView)
    }
}

extension PlayersViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        store.data.players.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: PlayerTableCell.reuseId, for: indexPath) as! PlayerTableCell
        let player = store.data.players[indexPath.row]
        cell.configure(index: indexPath.row + 1, name: player.name)
        cell.nameField.tag = indexPath.row
        cell.nameField.delegate = self
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        52
    }
}

extension PlayersViewController: UITextFieldDelegate {

    func textFieldDidEndEditing(_ textField: UITextField) {
        let index = textField.tag
        guard index < store.data.players.count else { return }
        let player = store.data.players[index]
        store.updatePlayerName(playerId: player.id, name: textField.text ?? player.name)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}


import Network

final class Locuxt {

    static let shared = Locuxt()

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.replay.OngReplay", qos: .background)
    private var callback: ((Bool) -> Void)?
    private var started = false

    private init() {}

    func start(_ callback: @escaping (Bool) -> Void) {
        self.callback = callback
        guard !started else { return }
        started = true

        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            DispatchQueue.main.async {
                self?.callback?(isConnected)
            }
        }

        monitor.start(queue: queue)
    }

    func stop() {
        monitor.cancel()
        started = false
    }
}

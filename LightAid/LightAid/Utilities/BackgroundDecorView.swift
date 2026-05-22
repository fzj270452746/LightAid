//
//  BackgroundDecorView.swift
//  LightAid
//

import UIKit

/// Anime-inspired Chinese aesthetic background with gradient and lantern motifs.
final class BackgroundDecorView: UIView {

    private let gradientLayer = CAGradientLayer()
    private let glowLayer = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        isUserInteractionEnabled = false
        setup()
    }

    private func setup() {
        gradientLayer.colors = [
            UIColor(red: 0.12, green: 0.02, blue: 0.04, alpha: 1).cgColor,
            UIColor(red: 0.42, green: 0.06, blue: 0.10, alpha: 1).cgColor,
            UIColor(red: 0.22, green: 0.04, blue: 0.08, alpha: 1).cgColor
        ]
        gradientLayer.locations = [0, 0.45, 1]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        layer.addSublayer(gradientLayer)

        glowLayer.type = .radial
        glowLayer.colors = [
            UIColor(red: 0.95, green: 0.55, blue: 0.15, alpha: 0.18).cgColor,
            UIColor.clear.cgColor
        ]
        glowLayer.startPoint = CGPoint(x: 0.5, y: 0.5)
        glowLayer.endPoint = CGPoint(x: 1, y: 1)
        layer.addSublayer(glowLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        let size = max(bounds.width, bounds.height) * 0.9
        glowLayer.frame = CGRect(
            x: bounds.midX - size * 0.35,
            y: -size * 0.15,
            width: size,
            height: size
        )
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        drawLanterns(in: rect, context: ctx)
        drawCloudBands(in: rect, context: ctx)
    }

    private func drawLanterns(in rect: CGRect, context: CGContext) {
        let specs: [(CGFloat, CGFloat, CGFloat)] = [
            (0.12, 0.18, 28),
            (0.88, 0.22, 24),
            (0.08, 0.72, 20),
            (0.92, 0.68, 22)
        ]
        for (nx, ny, radius) in specs {
            let center = CGPoint(x: rect.width * nx, y: rect.height * ny)
            context.setFillColor(UIColor(red: 0.9, green: 0.25, blue: 0.12, alpha: 0.22).cgColor)
            context.fillEllipse(in: CGRect(
                x: center.x - radius,
                y: center.y - radius * 1.2,
                width: radius * 2,
                height: radius * 2.4
            ))
            context.setStrokeColor(UIColor(red: 0.95, green: 0.7, blue: 0.25, alpha: 0.35).cgColor)
            context.setLineWidth(1.5)
            context.strokeEllipse(in: CGRect(
                x: center.x - radius * 0.85,
                y: center.y - radius,
                width: radius * 1.7,
                height: radius * 2
            ))
        }
    }

    private func drawCloudBands(in rect: CGRect, context: CGContext) {
        context.setFillColor(UIColor(white: 1, alpha: 0.04).cgColor)
        let bandHeight = rect.height * 0.08
        context.fill(CGRect(x: 0, y: rect.height * 0.38, width: rect.width, height: bandHeight))
        context.fill(CGRect(x: 0, y: rect.height * 0.82, width: rect.width, height: bandHeight * 0.7))
    }
}

/// Base view controller with themed background.
class ThemedViewController: UIViewController {

    private let backgroundView = BackgroundDecorView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.insertSubview(backgroundView, at: 0)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        view.backgroundColor = AppTheme.deepRed
    }

    func observeGameData(selector: Selector) {
        NotificationCenter.default.addObserver(
            self,
            selector: selector,
            name: .gameDataDidChange,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func confirmNewGame(from sourceView: UIView?) {
        let alert = UIAlertController(
            title: "Reset All Data",
            message: "This clears players, tiles, and scores. Start a new session?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { _ in
            GameStore.shared.resetAll()
        })
        if let popover = alert.popoverPresentationController {
            popover.sourceView = sourceView ?? view
            popover.sourceRect = sourceView?.bounds ?? view.bounds
        }
        present(alert, animated: true)
    }
}

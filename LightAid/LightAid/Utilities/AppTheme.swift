//
//  AppTheme.swift
//  LightAid
//

import UIKit

enum AppTheme {

    static let crimson = UIColor(red: 0.55, green: 0.08, blue: 0.12, alpha: 1)
    static let deepRed = UIColor(red: 0.38, green: 0.05, blue: 0.08, alpha: 1)
    static let gold = UIColor(red: 0.85, green: 0.65, blue: 0.22, alpha: 1)
    static let paleGold = UIColor(red: 0.95, green: 0.88, blue: 0.72, alpha: 1)
    static let ink = UIColor(red: 0.12, green: 0.08, blue: 0.06, alpha: 1)
    static let panelFill = UIColor(white: 1, alpha: 0.12)
    static let panelBorder = UIColor(red: 0.9, green: 0.75, blue: 0.35, alpha: 0.45)

    static func applyNavigationBar(_ navigationBar: UINavigationBar) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = UIColor(red: 0.32, green: 0.04, blue: 0.06, alpha: 0.92)
        appearance.titleTextAttributes = [
            .foregroundColor: paleGold,
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: paleGold,
            .font: UIFont.systemFont(ofSize: 28, weight: .bold)
        ]
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance
        navigationBar.tintColor = gold
    }

    static func applyTabBar(_ tabBar: UITabBar) {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.28, green: 0.03, blue: 0.05, alpha: 0.98)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(white: 1, alpha: 0.45)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(white: 1, alpha: 0.45)
        ]
        appearance.stackedLayoutAppearance.selected.iconColor = gold
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: gold
        ]
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        tabBar.tintColor = gold
    }

    static func styledPanel() -> UIView {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = panelFill
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = panelBorder.cgColor
        return view
    }

    static func primaryButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.setTitleColor(deepRed, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        button.backgroundColor = gold
        button.layer.cornerRadius = 10
        button.contentEdgeInsets = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        return button
    }

    static func secondaryButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.setTitleColor(paleGold, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.backgroundColor = UIColor(white: 1, alpha: 0.08)
        button.layer.cornerRadius = 10
        button.layer.borderWidth = 1
        button.layer.borderColor = panelBorder.cgColor
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 14, bottom: 8, right: 14)
        return button
    }

    static func bodyLabel(text: String, size: CGFloat = 15, weight: UIFont.Weight = .regular) -> UILabel {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = text
        label.textColor = paleGold
        label.font = .systemFont(ofSize: size, weight: weight)
        label.numberOfLines = 0
        return label
    }
}

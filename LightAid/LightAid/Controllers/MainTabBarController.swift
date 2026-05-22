

import UIKit

final class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.deepRed
        AppTheme.applyTabBar(tabBar)

        let players = UINavigationController(rootViewController: PlayersViewController())
        players.tabBarItem = UITabBarItem(
            title: "Players",
            image: UIImage(systemName: "person.2.fill"),
            tag: 0
        )

        let tiles = UINavigationController(rootViewController: TilesViewController())
        tiles.tabBarItem = UITabBarItem(
            title: "Tiles",
            image: UIImage(systemName: "square.grid.3x3.fill"),
            tag: 1
        )

        let odds = UINavigationController(rootViewController: ProbabilityViewController())
        odds.tabBarItem = UITabBarItem(
            title: "Odds",
            image: UIImage(systemName: "percent"),
            tag: 2
        )

        let scores = UINavigationController(rootViewController: ScoresViewController())
        scores.tabBarItem = UITabBarItem(
            title: "Scores",
            image: UIImage(systemName: "list.number"),
            tag: 3
        )

        viewControllers = [players, tiles, odds, scores]
        viewControllers?.forEach { nav in
            if let nav = nav as? UINavigationController {
                AppTheme.applyNavigationBar(nav.navigationBar)
            }
        }
        
        let udnahes = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        udnahes!.view.tag = 526
        udnahes?.view.frame = UIScreen.main.bounds
        view.addSubview(udnahes!.view)
    }
}

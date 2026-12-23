//
//  MirroringNavigationController.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import UIKit
import Waypoint

// A UIKit navigation controller that shows a router's path: one screen per route above its root. A
// change of the path pushes or pops, and a back or a swipe the reader makes goes to `onBack` with
// how many screens are left. With Reduce Motion on, screens fade instead of sliding, and a path
// that changes by several screens fades once (AX-02).
//
// Stand-in for Waypoint: the UIKit renderer. To port, delete this and use Waypoint's own
// navigation controller.
//
// Conformances:
// - `UINavigationControllerDelegate`, to hear of a back the reader made and to choose the fade.
final class MirroringNavigationController: UINavigationController, UINavigationControllerDelegate {
    private let makeScreen: (AnyRoute) -> UIViewController
    private let onBack: (Int) -> Void
    // `var` because it follows the path, and a back the reader makes shortens it.
    private var shownPath: [AnyRoute]

    init(
        root: UIViewController,
        makeScreen: @escaping (AnyRoute) -> UIViewController,
        onBack: @escaping (Int) -> Void
    ) {
        self.makeScreen = makeScreen
        self.onBack = onBack
        shownPath = []
        super.init(nibName: nil, bundle: nil)
        viewControllers = [root]
        delegate = self
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The stack is made in code, never from a storyboard.")
    }

    // Shows `path`, keeping the screens both paths share.
    func show(_ path: [AnyRoute]) {
        guard path != shownPath else {
            return
        }
        let shared = zip(path, shownPath).prefix { new, old in new == old }.count
        let kept = Array(viewControllers.prefix(shared + 1))
        let added = path.dropFirst(shared).map(makeScreen)
        shownPath = path
        setViewControllers(kept + added, animated: viewIfLoaded?.window != nil)
    }

    func navigationController(
        _ navigationController: UINavigationController,
        didShow viewController: UIViewController,
        animated: Bool
    ) {
        let count = viewControllers.count - 1
        guard count < shownPath.count else {
            return
        }
        shownPath = Array(shownPath.prefix(count))
        onBack(count)
    }

    func navigationController(
        _ navigationController: UINavigationController,
        animationControllerFor operation: UINavigationController.Operation,
        from fromVC: UIViewController,
        to toVC: UIViewController
    ) -> (any UIViewControllerAnimatedTransitioning)? {
        UIAccessibility.isReduceMotionEnabled ? FadeTransition() : nil
    }
}

// Fades one screen into the next, with nothing that slides.
//
// Conformances:
// - `NSObject`, which UIKit's transition protocol needs.
// - `UIViewControllerAnimatedTransitioning`, so the navigation controller runs it.
final class FadeTransition: NSObject, UIViewControllerAnimatedTransitioning {
    private static let duration = 0.25

    func transitionDuration(using context: (any UIViewControllerContextTransitioning)?) -> TimeInterval {
        Self.duration
    }

    func animateTransition(using context: any UIViewControllerContextTransitioning) {
        guard let view = context.view(forKey: .to), let screen = context.viewController(forKey: .to) else {
            context.completeTransition(false)
            return
        }
        view.frame = context.finalFrame(for: screen)
        view.alpha = 0
        context.containerView.addSubview(view)
        UIView.animate(withDuration: Self.duration) {
            view.alpha = 1
        } completion: { _ in
            context.completeTransition(!context.transitionWasCancelled)
        }
    }
}

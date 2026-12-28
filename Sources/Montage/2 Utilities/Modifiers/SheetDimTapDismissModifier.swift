//
//  SheetDimTapDismissModifier.swift
//  Montage
//

import SwiftUI
import UIKit

/// 쓸어내려 닫기를 막은 시트에서 dim 탭으로 닫기만 되살린다.
///
/// `interactiveDismissDisabled`(UIKit `isModalInPresentation`)는 쓸어내리기와 dim 탭을 함께 막는다.
/// Android·웹 Montage는 핸들이 없어도 바깥을 탭하면 닫히므로, 시트 컨테이너에 탭 인식기를 따로 달아 맞춘다.
/// 시트 안쪽 탭은 받지 않는다.
struct SheetDimTapDismissModifier: ViewModifier {
    let isEnabled: Bool

    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content.background {
            if isEnabled {
                SheetDimTapRecognizerView { dismiss() }
                    .allowsHitTesting(false)
            }
        }
    }
}

private struct SheetDimTapRecognizerView: UIViewRepresentable {
    let onTap: () -> Void

    func makeUIView(context _: Context) -> AnchorView {
        AnchorView()
    }

    func updateUIView(_ view: AnchorView, context _: Context) {
        view.onTap = onTap
    }

    static func dismantleUIView(_ view: AnchorView, coordinator _: ()) {
        view.uninstall()
    }

    /// 시트 안에 놓여 자신을 띄운 시트의 컨테이너를 찾아 탭 인식기를 단다.
    final class AnchorView: UIView, UIGestureRecognizerDelegate {
        var onTap: (() -> Void)?

        private weak var sheetPresentationController: UIPresentationController?
        private lazy var recognizer: UITapGestureRecognizer = {
            let recognizer = UITapGestureRecognizer(target: self, action: #selector(handleTap))
            recognizer.delegate = self
            recognizer.cancelsTouchesInView = false
            return recognizer
        }()

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window == nil {
                uninstall()
            } else {
                install()
            }
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            // 창에 붙는 시점에 컨테이너가 아직 없으면 레이아웃 때 다시 시도한다.
            install()
        }

        func uninstall() {
            recognizer.view?.removeGestureRecognizer(recognizer)
            sheetPresentationController = nil
        }

        private func install() {
            guard sheetPresentationController == nil,
                  let presentationController = presentedViewController?.presentationController,
                  presentationController is UISheetPresentationController,
                  let containerView = presentationController.containerView
            else { return }
            containerView.addGestureRecognizer(recognizer)
            sheetPresentationController = presentationController
        }

        /// 이 뷰를 품은 뷰 컨트롤러 중 모달로 띄워진 것.
        private var presentedViewController: UIViewController? {
            var responder: UIResponder? = self
            while let current = responder {
                if let viewController = current as? UIViewController {
                    return sequence(first: viewController, next: \.parent)
                        .first { $0.presentingViewController != nil && $0.parent == nil }
                }
                responder = current.next
            }
            return nil
        }

        @objc private func handleTap() {
            onTap?()
        }

        func gestureRecognizer(_: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard let presentedView = sheetPresentationController?.presentedView,
                  let touchedView = touch.view
            else { return false }
            return !touchedView.isDescendant(of: presentedView)
        }

        func gestureRecognizer(
            _: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith _: UIGestureRecognizer
        ) -> Bool {
            true
        }
    }
}

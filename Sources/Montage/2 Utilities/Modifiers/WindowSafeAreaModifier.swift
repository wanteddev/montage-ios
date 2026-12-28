//
//  WindowSafeAreaModifier.swift
//  Montage
//
//  Created by 김삼열 on 10/28/26.
//  Copyright © 2026 WantedLab Inc. All rights reserved.
//

import SwiftUI
import UIKit

/// 뷰가 놓인 window의 safe area 인셋과 크기.
public struct WindowSafeAreaMetrics: Equatable {
    /// window의 safe area 인셋.
    public var insets: EdgeInsets
    /// window 크기에서 safe area 인셋을 뺀 크기.
    public var size: CGSize
    /// 가로로 지나는 접는 선(세로 반접힘)의 window 좌표 영역. 접는 선 주변 여백을 포함한다.
    ///
    /// iOS 27.1 이상에서 기기가 반쯤 접혀 접는 선이 가로로 지날 때만 값이 있다.
    var horizontalFoldFrame: CGRect?

    /// 가로로 지나는 접는 선 아래에서 safe area 아래쪽 인셋을 뺀 높이. 접는 선이 없으면 `nil`이다.
    var heightBelowHorizontalFold: CGFloat? {
        guard let horizontalFoldFrame else { return nil }
        let windowHeight = insets.top + size.height + insets.bottom
        return max(0, windowHeight - horizontalFoldFrame.maxY - insets.bottom)
    }

    /// - Parameters:
    ///   - insets: window의 safe area 인셋
    ///   - size: window 크기에서 safe area 인셋을 뺀 크기
    public init(insets: EdgeInsets, size: CGSize) {
        self.insets = insets
        self.size = size
    }

    /// 가장 최근에 읽은 window 값. 값을 받기 전 첫 프레임에 쓴다.
    static var lastRead: WindowSafeAreaMetrics? {
        WindowSafeAreaReader.lastMetrics
    }
}

/// 뷰가 놓인 window의 safe area 인셋을 담는 상태.
///
/// body 평가 중에 `UIWindow`의 safe area를 읽으면 AttributeGraph 순환이 생겨 화면 갱신이 멈출 수 있습니다.
/// 이 상태는 ``SwiftUI/View/readsWindowSafeArea(_:)``가 window에 붙은 UIKit 뷰의 콜백에서 읽은 값으로 갱신되므로
/// 렌더 중에 UIKit을 읽지 않습니다. 회전·창 크기 변경에 다시 갱신되고, 여러 window(멀티씬)에서는 각자 자기 window 값을 받습니다.
///
/// 값을 받기 전 첫 프레임에는 가장 최근에 읽은 window 값을 씁니다. 앱이 처음 그리는 화면만 0에서 시작합니다.
///
/// ```swift
/// @WindowSafeArea private var safeAreaInsets
///
/// var body: some View {
///     content
///         .padding(.bottom, safeAreaInsets.bottom)
///         .readsWindowSafeArea($safeAreaInsets)
/// }
/// ```
@propertyWrapper
public struct WindowSafeArea: DynamicProperty {
    @State private var insets: EdgeInsets

    /// 가장 최근에 읽은 window 값으로 시작합니다. 읽은 적이 없으면 0입니다.
    public init() {
        _insets = State(initialValue: WindowSafeAreaMetrics.lastRead?.insets ?? EdgeInsets())
    }

    /// window의 safe area 인셋.
    public var wrappedValue: EdgeInsets {
        get { insets }
        nonmutating set { insets = newValue }
    }

    /// ``SwiftUI/View/readsWindowSafeArea(_:)``에 넘길 바인딩.
    public var projectedValue: Binding<EdgeInsets> {
        $insets
    }
}

extension View {
    /// 이 뷰가 놓인 window의 safe area 인셋을 ``WindowSafeArea`` 상태에 넣습니다.
    ///
    /// - Parameter insets: ``WindowSafeArea``의 projected value(`$`)
    public func readsWindowSafeArea(_ insets: Binding<EdgeInsets>) -> some View {
        onWindowSafeAreaChange { insets.wrappedValue = $0.insets }
    }

    /// 이 뷰가 놓인 window의 safe area를 처음 한 번, 그리고 바뀔 때마다 알려 줍니다.
    ///
    /// 인셋만 필요하면 ``WindowSafeArea``와 ``readsWindowSafeArea(_:)``를 씁니다. 이 modifier는 safe area 크기까지
    /// 필요할 때 씁니다. window에 붙기 전에는 호출되지 않으므로 받기 전에 쓸 값을 정해 둡니다.
    ///
    /// - Parameter action: 바뀐 safe area를 받는 클로저
    public func onWindowSafeAreaChange(perform action: @escaping (WindowSafeAreaMetrics) -> Void) -> some View {
        background(WindowSafeAreaReader(action: action))
    }
}

private struct WindowSafeAreaReader: UIViewRepresentable {
    nonisolated(unsafe) static var lastMetrics: WindowSafeAreaMetrics?

    let action: (WindowSafeAreaMetrics) -> Void

    func makeUIView(context: Context) -> ReaderView {
        let view = ReaderView()
        view.isUserInteractionEnabled = false
        view.action = action
        return view
    }

    func updateUIView(_ uiView: ReaderView, context: Context) {
        uiView.action = action
    }

    final class ReaderView: UIView {
        var action: ((WindowSafeAreaMetrics) -> Void)?
        private var reportedValue: WindowSafeAreaMetrics?
        private var lastWindowSize: CGSize?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            reportIfChanged()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            reportIfChanged()
        }

        override func safeAreaInsetsDidChange() {
            super.safeAreaInsetsDidChange()
            reportIfChanged()
        }

        /// 레이아웃 콜백 안에서 SwiftUI 상태를 바로 바꾸지 않도록 다음 런루프에 넘긴다.
        ///
        /// 회전할 때는 window 크기가 먼저 바뀌고 인셋은 그 뒤에 바뀐다. 시트 안에서는 뷰 자신의 인셋이 그대로라
        /// 나중에 바뀐 window 인셋을 콜백으로 받지 못하므로, 넘긴 시점의 값을 읽고 회전이 끝날 즈음 한 번 더 읽는다.
        /// SwiftUI 시트에서는 회전 중에도 `transitionCoordinator`가 없어 끝나는 시점을 받을 수 없다.
        private func reportIfChanged() {
            guard let window else { return }
            WindowSafeAreaReader.lastMetrics = Self.metrics(of: window)
            DispatchQueue.main.async { [weak self] in
                self?.report()
            }
            guard window.bounds.size != lastWindowSize else { return }
            lastWindowSize = window.bounds.size
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.report()
            }
        }

        private func report() {
            guard let window else { return }
            let value = Self.metrics(of: window)
            WindowSafeAreaReader.lastMetrics = value
            guard value != reportedValue else { return }
            reportedValue = value
            action?(value)
        }

        private static func metrics(of window: UIWindow) -> WindowSafeAreaMetrics {
            var value = WindowSafeAreaMetrics(insets: window.safeAreaInsets.insets, size: window.safeAreaSize)
            value.horizontalFoldFrame = horizontalFoldFrame(in: window)
            return value
        }

        /// window에서 가로로 지나는 접는 선을 찾는다.
        ///
        /// 시트처럼 접는 선 아래로 옮겨지는 뷰에서 조회하면 옮긴 뒤 겹치지 않아 결과가 비므로 window에서 읽는다.
        /// `layoutSubviews`에서 불러야 접힘 상태가 바뀔 때 UIKit이 다시 레이아웃한다.
        /// `reservedRegions`는 iOS 27.1 SDK(UIKit 9127.0.85)부터 있어, 그보다 오래된 SDK로 빌드하면 항상 `nil`이다.
        private static func horizontalFoldFrame(in window: UIWindow) -> CGRect? {
            #if canImport(UIKit, _version: 9127.0.85)
            guard #available(iOS 27.1, *) else { return nil }
            return window.reservedRegions(kind: .division)
                .first { $0.frame.width > $0.frame.height }?
                .frame
            #else
            return nil
            #endif
        }
    }
}

//
//  ModalBottom.swift
//  Montage
//
//  Created by Sanghoon Ahn on 8/28/24.
//

import SwiftUI

/// 화면 하단에서 위로 올라오는 바텀 시트 모달 컴포넌트입니다.
///
/// 다양한 크기와 동작을 지원하며, 내비게이션 바·액션 영역·핸들을 설정할 수 있습니다.
///
/// 띄우는 방법은 두 가지입니다. 대개는
/// ``SwiftUI/View/bottomSheet(isPresented:isFullScreenCover:needHandle:dismissOnTapOutside:resize:contentVerticalPadding:contentHorizontalPadding:navigation:actionArea:onDismiss:_:)``
/// 수정자를 씁니다. 표시 애니메이션과 딤 처리까지 함께 해 줍니다.
///
/// ```swift
/// @State private var showBottomSheet = false
///
/// YourView()
///     .bottomSheet(
///         isPresented: $showBottomSheet,
///         resize: .flexible,
///         navigation: {
///             ModalNavigation()
///                 .title("제목")
///         },
///         actionArea: {
///             ActionArea(variant: .strong(main: .init(text: "확인", action: confirm)))
///         },
///         {
///             Text("바텀 시트 내용")
///         }
///     )
/// ```
///
/// 핸들이 없으면 아래로 쓸어내려도 닫히지 않습니다. 핸들이 있으면 쓸어내려 닫을 수 있습니다.
/// 바깥(dim)을 탭하면 핸들과 상관없이 닫힙니다.
///
/// `presentationDetents`·`interactiveDismissDisabled`처럼 SwiftUI 표준 시트 옵션을 함께
/// 얹어야 할 때는 이 타입을 직접 만들어 `.sheet` 안에 넣습니다. 수정자는 표시까지 맡으므로
/// 그 옵션을 끼워 넣을 자리가 없습니다. 핸들을 보이면서 닫기를 막으려면
/// `interactiveDismissDisabled()`를 함께 얹습니다. iOS 시트는 쓸어내리기와 바깥(dim) 탭을 함께
/// 다루므로, 이렇게 하면 쓸어내리기와 바깥 탭 모두로 닫히지 않습니다. 쓸어내리기만 막는 방법은 없습니다.
///
/// ```swift
/// .sheet(isPresented: $showBottomSheet) {
///     BottomSheet {
///         Text("바텀 시트 내용")
///     }
///     .presentationDetents([.large])
///     .interactiveDismissDisabled()
/// }
/// ```
public struct BottomSheet: View {
    // MARK: - Types
    
    /// 바텀 시트의 크기를 정의하는 열거형입니다.
    public enum Resize {
        /// 컨텐츠 크기에 맞게 자동 조절됩니다.
        case hug
        /// 화면 높이의 특정 비율로 고정됩니다.
        /// - Parameter ratio: 비율 (0.0 ~ 1.0)
        case fixedRatio(CGFloat)
        /// 지정한 높이로 고정됩니다.
        /// - Parameter height: 높이
        case fixedHeight(CGFloat)
        /// 사용자가 드래그하여 크기를 조절할 수 있습니다.
        case flexible
        /// 화면 전체를 채웁니다.
        case fill
        
        fileprivate var isFlexible: Bool {
            switch self {
            case .flexible:
                true
            default:
                false
            }
        }
    }
    
    // MARK: - Initializer
    
    private var content: () -> AnyView
    
    /// 바텀 시트 모달을 초기화합니다.
    ///
    /// - Parameter content: 모달 내에 표시할 콘텐츠를 반환하는 클로저
    public init<V: View>(@ViewBuilder _ content: @escaping () -> V) {
        self.content = { AnyView(content()) }
    }
    
    // MARK: - Body
    
    /// 시트가 놓인 window의 safe area. 받기 전에는 가장 최근에 읽은 window 값이고, 읽은 적이 없으면 `nil`이다.
    @State private var windowSafeArea: WindowSafeAreaMetrics? = .lastRead
    @State private var navigationHeight: CGFloat = 0
    @State private var contentHeight: CGFloat = 0
    @State private var actionAreaHeight: CGFloat = 0
    /// ``ModalNavigation`` 배경 농도에 쓰는 스크롤 오프셋. 농도가 바뀌는 구간만 받는다.
    @State private var navigationScrollOffset: CGFloat = 0
    @State private var scrollReachedEnd = true
    @State private var isContentMeasured = false
    /// 내비게이션과 콘텐츠를 담는 영역에서 safe area를 뺀 높이. 키보드가 올라오면 그만큼 줄어든다.
    @State private var containerHeight: CGFloat = 0
    /// ``containerHeight``를 쟀는지 여부. 재기 전에 콘텐츠를 그리면 안쪽 목록이 전체 높이로 펼쳐져, 보이지 않는
    /// 항목까지 만들어지고 `onAppear`가 불린다. 한 번 잰 뒤에는 콘텐츠가 사라지지 않게 되돌리지 않는다.
    @State private var isContainerMeasured = false
    /// 스크롤 영역의 높이. 아래쪽 safe area까지 포함한다.
    @State private var scrollViewHeight: CGFloat = 0
    /// 콘텐츠가 원하는 높이. 시트 높이를 정하는 데 쓴다. 지금 시트 높이나 키보드에 영향받지 않는다.
    @State private var desiredContentHeight: CGFloat = 0
    /// 내비게이션 높이를 쟀는지 여부. 재기 전에 콘텐츠를 그리면 콘텐츠의 첫 위치가 내비게이션 뒤가 된다.
    @State private var isNavigationMeasured = false
    
    /// 뷰의 내용과 동작을 정의합니다.
    public var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                if handleHeight > 0 {
                    ZStack(alignment: .bottom) {
                        SwiftUI.Color.clear
                            .frame(height: handleHeight)
                        RoundedRectangle(cornerRadius: 1000)
                            .foregroundStyle(SwiftUI.Color.semantic(.surfaceNeutralStrong))
                            .frame(width: 40, height: 5)
                    }
                }
                // 스크롤이 필요한지에 따라 콘텐츠를 다른 분기에 그리면 분기가 바뀔 때 콘텐츠가 새로 만들어져
                // `@State`가 초기화된다. 항상 같은 ScrollView 안에 둔다.
                ZStack(alignment: .top) {
                    ScrollView {
                        VStack(spacing: 0) {
                            SwiftUI.Color.clear
                                .frame(height: reservedNavigationHeight)
                            if isContainerMeasured, navigation == nil || isNavigationMeasured || isContentMeasured {
                                BottomSheetContentLayout(
                                    visibleHeight: visibleContentHeight,
                                    maximumHeight: maximumContentHeight,
                                    bottomInset: bottomSafeAreaHeight
                                ) {
                                    // ScrollView 안에는 safe area가 전달되지 않는다. ScrollView를 화면 끝까지 넓히고, 넓어진 만큼을
                                    // 콘텐츠에 safe area로 다시 넣어 배경은 끝까지 닿고 내용은 그 위에 놓이게 한다.
                                    // `NavigationStack`은 바깥에서 넣은 safe area를 안쪽에 전달하지 않아 예외다.
                                    contentContainer()
                                        .sheetScrollBehavior(isSheet: false, isOverflowing: true)
                                        .safeAreaInset(edge: .bottom, spacing: 0) {
                                            SwiftUI.Color.clear
                                                .frame(height: bottomSafeAreaHeight)
                                        }
                                    SwiftUI.Color.clear
                                        .allowsHitTesting(false)
                                        .onGeometryChange(
                                            for: CGFloat.self,
                                            of: { $0.size.height },
                                            action: { desiredContentHeight = $0 }
                                        )
                                }
                            }
                        }
                    }
                    .onScrollOffsetChange(for: CGFloat.self) { offset in
                        ModalNavigation.clampedScrollOffset(offset.y)
                    } action: { _, newValue in
                        navigationScrollOffset = newValue
                    }
                    // 콘텐츠가 다 보여도 스크롤을 끄지 않는다. 끄면 콘텐츠 안의 목록을 끌어내려도 시트가 닫히지 않는다.
                    .sheetScrollBehavior(isSheet: true, isOverflowing: isContentOverflowing)
                    .onPreferenceChange(ScrollReachedEndPreferenceKey.self) {
                        scrollReachedEnd = $0 ?? true
                    }
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { scrollViewHeight = $0 })
                    .ignoresSafeArea(.container, edges: .bottom)

                    navigationView
                }
                .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: {
                    containerHeight = $0
                    if $0 > 0 { isContainerMeasured = true }
                })

                if let actionArea {
                    actionArea()
                        .environment(\.actionAreaScrollReachedEnd, contentScrollReachedEnd)
                        .padding(.top, Self.actionAreaVerticalPadding)
                        .padding(.bottom, Self.actionAreaVerticalPadding)
                        .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: {
                            actionAreaHeight = $0
                        })
                }
            }
        }
        .environment(\.modalKind, modalKind)
        .opacity(isContentMeasured && windowSafeArea != nil ? 1 : 0)
        .background(
            SwiftUI.Color.semantic(.backgroundNeutralPrimary)
                .opacity(.opacity88)
        )
        .presentationDetents(detents)
        .presentationDragIndicator(.hidden)
        // 핸들이 없으면 쓸어내려 닫지 못하게 한다(Android·웹과 같은 동작). 핸들이 있을 때는
        // 아무것도 얹지 않아야 사용처가 밖에서 건 `interactiveDismissDisabled()`가 그대로 살아남는다.
        // `interactiveDismissDisabled`는 dim 탭 닫기까지 막으므로, dim 탭 닫기는 따로 되살린다.
        .modifying { originalView in
            if needHandle { return originalView }
            return originalView
                .interactiveDismissDisabled()
                .modifier(SheetDimTapDismissModifier(isEnabled: modalKind == .bottomSheet && dismissOnTapOutside))
        }
        .modifying { originalView in
            Group {
                if #available(iOS 16.4, *) {
                    // presentationCornerRadius는 시트 네 모서리에 같은 값을 적용해서, 아래쪽이
                    // 기기 화면 모서리(약 55)보다 작은 곡률로 깎이며 그 틈으로 딤이 비친다.
                    // 그래서 배경을 직접 그려 위쪽만 둥글게 한다. 아래쪽은 직사각으로 두어도
                    // 화면 밖으로 이어지므로 기기 모서리 마스크에 맞춰 잘린다.
                    //
                    // 바탕은 시스템 시트와 같은 색으로 두고, 그 위에 덮는 88%는 위의
                    // `background(_:)`가 그대로 담당한다(WRP-2410에서 디자이너가 정한 값).
                    originalView.presentationBackground {
                        UnevenRoundedRectangle(
                            topLeadingRadius: Self.cornerRadius,
                            topTrailingRadius: Self.cornerRadius
                        )
                        .fill(SwiftUI.Color(uiColor: .systemBackground))
                    }
                } else {
                    originalView
                }
            }
        }
        .onChange(of: desiredContentHeight) { newValue in
            if newValue > 0 { isContentMeasured = true }
        }
        .onWindowSafeAreaChange { windowSafeArea = $0 }
    }
    
    // MARK: - Modifiers
    
    private var needHandle = true
    private var dismissOnTapOutside = true
    private var resize: Resize = .hug
    private var navigation: (() -> Montage.ModalNavigation)?
    private var actionArea: (() -> ActionArea)?
    private var contentVerticalPadding: ModalContentPadding.Vertical = .none
    private var contentHorizontalPadding: ModalContentPadding.Horizontal = .default

    /// 이 시트가 어떤 모달로 표시되는지.
    ///
    /// 같은 타입이 `sheet`과 `fullScreenCover` 양쪽에 쓰이는데 하위 컴포넌트의 여백은
    /// 둘이 다르다. 표시 방식을 아는 쪽(수정자)이 정해서 내려 주고, 직접 만들어
    /// `.sheet`에 넣는 경우를 위해 기본값은 `.bottomSheet`로 둔다.
    private var modalKind: ModalKind = .bottomSheet

    func modalKind(_ modalKind: ModalKind) -> Self {
        var zelf = self
        zelf.modalKind = modalKind
        return zelf
    }
    
    /// 바텀 시트 상단의 핸들 표시 여부를 설정합니다.
    ///
    /// 핸들이 없으면 아래로 쓸어내려 닫을 수 없습니다. 바깥(dim)을 탭하면 닫힙니다.
    ///
    /// - Parameter needHandle: 핸들 표시 여부
    /// - Returns: 수정된 바텀 시트 뷰
    public func needHandle(_ needHandle: Bool) -> Self {
        var zelf = self
        zelf.needHandle = needHandle
        return zelf
    }
    
    /// 바깥(dim)을 탭했을 때 닫을지 설정합니다.
    ///
    /// 핸들이 없는 시트에만 적용됩니다. `false`면 바깥을 탭해도 닫히지 않아, 핸들이 없는 시트는
    /// 쓸어내리기와 바깥 탭 모두로 닫히지 않습니다. 핸들이 있는 시트는 시스템이 쓸어내리기와 바깥 탭을
    /// 함께 다루므로 이 값을 따르지 않습니다. 둘 다 막으려면 `interactiveDismissDisabled()`를 씁니다.
    ///
    /// - Parameter dismissOnTapOutside: 바깥 탭으로 닫을지 여부
    /// - Returns: 수정된 바텀 시트 뷰
    public func dismissOnTapOutside(_ dismissOnTapOutside: Bool) -> Self {
        var zelf = self
        zelf.dismissOnTapOutside = dismissOnTapOutside
        return zelf
    }

    /// 바텀 시트의 크기 조절 방식을 설정합니다.
    ///
    /// - Parameter resize: 크기 조절 방식
    /// - Returns: 수정된 바텀 시트 뷰
    public func resize(_ resize: BottomSheet.Resize) -> Self {
        var zelf = self
        zelf.resize = resize
        return zelf
    }
    
    /// 바텀 시트 상단에 내비게이션 바를 설정합니다.
    ///
    /// - Parameter navigation: 내비게이션 바를 반환하는 클로저
    /// - Returns: 수정된 바텀 시트 뷰
    public func modalNavigation(_ navigation: (() -> Montage.ModalNavigation)?) -> Self {
        var zelf = self
        zelf.navigation = navigation
        return zelf
    }
    
    /// 바텀 시트 하단에 액션 영역을 설정합니다.
    ///
    /// - Parameter actionArea: 하단에 배치할 ``ActionArea``를 만드는 클로저
    /// - Returns: 수정된 바텀 시트 뷰
    public func modalActionArea(_ actionArea: (() -> ActionArea)?) -> Self {
        var zelf = self
        zelf.actionArea = actionArea
        return zelf
    }
    
    /// 콘텐츠 영역의 여백을 설정합니다.
    ///
    /// 좌우 28, 상하 24를 각각 켜고 끕니다. 기본값은 좌우만 적용하는 구성입니다.
    ///
    /// - Parameters:
    ///   - vertical: 상하 여백의 적용 범위, 생략하면 기본값으로 `.none` 적용
    ///   - horizontal: 좌우 여백의 적용 여부, 생략하면 기본값으로 `.default` 적용
    /// - Returns: 수정된 바텀 시트 뷰
    public func contentPadding(
        vertical: ModalContentPadding.Vertical = .none,
        horizontal: ModalContentPadding.Horizontal = .default
    ) -> Self {
        var zelf = self
        zelf.contentVerticalPadding = vertical
        zelf.contentHorizontalPadding = horizontal
        return zelf
    }

    /// 컨텐츠의 기본 여백을 무시할지 설정합니다.
    ///
    /// - Parameter ignoresEdgeInsets: 여백 무시 여부
    /// - Returns: 수정된 바텀 시트 뷰
    @available(
        *, deprecated,
        message: "contentPadding(vertical:horizontal:)을 쓰세요. ignoresEdgeInsets(true)는 contentPadding(vertical: .none, horizontal: .none)과 같습니다."
    )
    public func ignoresEdgeInsets(_ ignoresEdgeInsets: Bool = true) -> Self {
        contentPadding(
            vertical: .none,
            horizontal: ignoresEdgeInsets ? .none : .default
        )
    }
    
    // MARK: - Private
    
    /// 콘텐츠가 지금 보이는 영역보다 길어 스크롤해야 하는지 여부. 키보드에 가려진 경우도 포함한다.
    private var isContentOverflowing: Bool {
        // 높이를 채우는 콘텐츠는 소수점 오차만큼 어긋날 수 있다.
        reservedNavigationHeight + contentHeight > containerHeight + 0.5
    }

    /// 스크롤 영역이 차지하는 아래쪽 safe area 높이. 액션 영역이 있거나 키보드가 올라와 있으면 0이다.
    private var bottomSafeAreaHeight: CGFloat {
        max(0, scrollViewHeight - containerHeight)
    }

    /// 시트가 스크롤되지 않으면 바닥에 닿은 것으로 본다. 콘텐츠 안쪽 목록의 스크롤 위치는 반영하지 않는다.
    /// (`nil`을 내리면 "신호 없음"이 되어 ``ActionArea``가 그라데이션을 그린다)
    private var contentScrollReachedEnd: Bool {
        isContentOverflowing ? scrollReachedEnd : true
    }

    @ViewBuilder
    private var navigationView: some View {
        Group {
            if let navigation {
                navigation()
                    .scrollOffset($navigationScrollOffset)
                    .needHandleArea(needHandle)
            }
        }
        .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: {
            navigationHeight = $0
            isNavigationMeasured = true
        })
    }
    
    @ViewBuilder
    private func contentContainer() -> some View {
        VStack(spacing: 0) {
            content()
        }
        .padding(contentEdgeInsets)
        .onGeometryChange(
            for: CGFloat.self,
            of: { $0.size.height },
            action: { contentHeight = $0 }
        )
    }
    
    /// 바텀 시트 위쪽 모서리의 반경.
    ///
    /// 아래쪽에는 적용하지 않는다. 시트 아래쪽은 화면 밖으로 이어져 기기 화면 모서리에
    /// 맞춰 잘리므로, 여기에 값을 주면 오히려 기기 곡률과 어긋난다.
    private static let cornerRadius: CGFloat = 32

    /// ``ActionArea`` 상하 여백.
    private static let actionAreaVerticalPadding: CGFloat = 20

    private var contentEdgeInsets: EdgeInsets {
        let horizontal = contentHorizontalPadding.applies ? modalKind.contentHorizontalPadding : 0
        let vertical = modalKind.contentVerticalPadding
        return .init(
            top: contentVerticalPadding.appliesTop ? vertical : 0,
            leading: horizontal,
            bottom: contentVerticalPadding.appliesBottom ? vertical : 0,
            trailing: horizontal
        )
    }
    
    /// detent가 가질 수 있는 최대 높이입니다.
    ///
    /// 기준값은 시트가 놓인 window에서 세이프 에어리어 상하를 제외한 높이라, 시트가 화면 최상단까지
    /// 올라가지는 않는다. 상태 표시줄·홈 인디케이터 영역만큼 아래에서 시작한다.
    private var maxDetentHeight: CGFloat {
        let safeAreaHeight = windowSafeArea?.size.height ?? 0
        if #available(iOS 26, *) {
            // iOS 26부터는 최대 높이에 도달해도 stacked sheet로 자동 전환되지 않으므로 보정하지 않는다.
            return safeAreaHeight
        } else {
            // 최대 높이에 도달하면 stacked sheet로 자동 전환되므로, 10.2pt 낮춰 전환을 막는다.
            // https://wantedx.slack.com/archives/C04TTGN5F1C/p1761040362320469?thread_ts=1761035208.156399&cid=C04TTGN5F1C
            return safeAreaHeight - 10.2
        }
    }
    
    private var bottomSheetMaxHeight: CGFloat {
        let height: CGFloat = switch resize {
        case .hug:
            min(maxDetentHeight, bottomSheetContentHeight)
        case .fixedRatio(let ratio):
            maxDetentHeight * ratio
        case .fixedHeight(let height):
            min(maxDetentHeight, height)
        case .flexible, .fill:
            maxDetentHeight
        }
        return clampedBelowFold(height)
    }

    /// 세로 반접힘처럼 접는 선이 가로로 지나면 높이를 접는 선 아래 높이로 줄인다.
    ///
    /// 시스템은 가로로 지나는 접는 선을 피해 시트를 옮겨 주지 않는다. 시트는 아래에 붙어 있으므로 높이만 줄이면
    /// 아래쪽 절반에 놓인다. 넘치는 콘텐츠는 시트 안에서 스크롤한다.
    private func clampedBelowFold(_ height: CGFloat) -> CGFloat {
        guard modalKind == .bottomSheet, let heightBelowFold = windowSafeArea?.heightBelowHorizontalFold else {
            return height
        }
        return min(height, heightBelowFold)
    }
    
    private var bottomSheetContentHeight: CGFloat {
        handleHeight + navigationAndContentHeight + actionAreaHeight
    }

    /// 핸들이 차지하는 높이. 내비게이션이 있으면 핸들을 내비게이션이 그리므로 0이다.
    private var handleHeight: CGFloat {
        needHandle && navigation == nil ? 12 : 0
    }

    /// 내비게이션과 콘텐츠가 차지하는 높이. `floating`은 콘텐츠와 겹치므로 둘 중 큰 쪽이다.
    private var navigationAndContentHeight: CGFloat {
        navigation?().overlaysContent == true
            ? max(navigationHeight, desiredContentHeight)
            : navigationHeight + desiredContentHeight
    }

    /// 지금 콘텐츠가 보이는 높이. 키보드가 올라오면 그만큼 줄어든다.
    private var visibleContentHeight: CGFloat? {
        containerHeight > 0 ? max(0, containerHeight - reservedNavigationHeight) : nil
    }

    /// 시트가 가장 커졌을 때 콘텐츠가 쓸 수 있는 높이.
    private var maximumContentHeight: CGFloat? {
        guard windowSafeArea != nil else { return nil }
        return max(0, clampedBelowFold(maxDetentHeight) - handleHeight - reservedNavigationHeight - actionAreaHeight)
    }

    /// 콘텐츠 위에 비워 둘 내비게이션 높이. `floating`은 콘텐츠 위에 떠 있으므로 0이다.
    private var reservedNavigationHeight: CGFloat {
        navigation?().overlaysContent == true ? 0 : navigationHeight
    }
    
    private var detents: Set<PresentationDetent> {
        guard let windowSafeArea else {
            // window 크기를 받기 전에는 최대 높이를 모르므로 시스템 기본 높이로 둔다. 내용은 아직 가려져 있다.
            return [.large]
        }
        guard isContentMeasured else {
            return [.height(clampedBelowFold(maxDetentHeight))]
        }
        switch resize {
        case .flexible:
            return [
                .height(clampedBelowFold(min(bottomSheetContentHeight, maxDetentHeight / 2 + windowSafeArea.insets.bottom))),
                .height(clampedBelowFold(min(bottomSheetContentHeight, maxDetentHeight)))
            ]
        default:
            return [.height(bottomSheetMaxHeight)]
        }
    }
}

/// ScrollView 안의 콘텐츠에 시트에서 쓸 수 있는 높이를 제안하고, 콘텐츠가 원하는 높이를 따로 잰다.
///
/// ScrollView는 콘텐츠에 높이를 제안하지 않아, `NavigationStack`이나 `Spacer`처럼 높이를 채우는 콘텐츠가 접힌다.
///
/// 첫 번째 하위 뷰가 콘텐츠다. 두 번째는 보이지 않는 측정용 뷰로, 시트가 가장 커졌을 때의 콘텐츠 높이로 놓인다.
/// 시트 높이는 이 값으로 정한다. 보이는 콘텐츠의 높이로 정하면 시트 높이와 콘텐츠 높이가 서로를 바꿔 끝없이 반복된다.
private struct BottomSheetContentLayout: Layout {
    let visibleHeight: CGFloat?
    let maximumHeight: CGFloat?
    /// 콘텐츠 높이에 포함된 아래쪽 safe area.
    let bottomInset: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let content = subviews.first else { return .zero }
        let size = content.sizeThatFits(contentProposal(for: content, width: proposal.width, limit: visibleHeight))
        return .init(width: proposal.width ?? size.width, height: size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let content = subviews.first, let ruler = subviews.last else { return }
        content.place(
            at: .init(x: bounds.midX, y: bounds.minY),
            anchor: .top,
            proposal: contentProposal(for: content, width: bounds.width, limit: visibleHeight)
        )
        let desiredSize = content.sizeThatFits(
            contentProposal(for: content, width: bounds.width, limit: maximumHeight)
        )
        ruler.place(
            at: bounds.origin,
            proposal: .init(width: bounds.width, height: max(0, desiredSize.height - bottomInset))
        )
    }

    /// 높이를 채우는 콘텐츠에는 `limit`을 제안하고, 다 들어가지 않는 콘텐츠에는 제안하지 않아 시트 안에서 스크롤하게 한다.
    private func contentProposal(for content: LayoutSubview, width: CGFloat?, limit: CGFloat?) -> ProposedViewSize {
        let unlimited = ProposedViewSize(width: width, height: nil)
        guard let limit else { return unlimited }
        let naturalHeight = content.sizeThatFits(unlimited).height
        // 소수점 오차 때문에 콘텐츠가 줄어들지 않게 한다.
        guard naturalHeight > limit + bottomInset + 0.5 else {
            return .init(width: width, height: max(limit + bottomInset, naturalHeight))
        }
        // 긴 `Text`는 좁은 높이를 제안하면 스스로 잘린다. 안쪽에 스크롤처럼 높이를 채우는 뷰가 있을 때만 제안한다.
        guard content.sizeThatFits(.init(width: width, height: .infinity)).height == .infinity else { return unlimited }
        // 키보드가 올라오는 동안에는 보이는 높이가 콘텐츠의 최소 높이보다 잠깐 작아진다. 그때 안쪽 목록이 전부 펼쳐졌다가
        // 접히지 않도록 시트가 가장 커졌을 때의 높이를 다음으로 제안한다.
        let limits = [limit, maximumHeight].compactMap { $0 }.map { $0 + bottomInset }
        let fitting = limits.first { content.sizeThatFits(.init(width: width, height: $0)).height <= $0 + 0.5 }
        return .init(width: width, height: fitting)
    }
}

private extension View {
    /// 콘텐츠가 넘치지 않는 시트가 스크롤처럼 보이지 않게 한다.
    ///
    /// 이 설정들은 하위 스크롤에도 전해지므로, 콘텐츠에는 `isSheet: false`로 기본 동작을 되돌린다.
    @ViewBuilder
    func sheetScrollBehavior(isSheet: Bool, isOverflowing: Bool) -> some View {
        if #available(iOS 26, *) {
            scrollBounceBehavior(isSheet ? .basedOnSize : .automatic)
                .scrollClipDisabled(!isOverflowing)
        } else if #available(iOS 17, *) {
            // iOS 18.5에서 `.basedOnSize`를 쓰면 콘텐츠 안의 목록을 끌어내려도 시트가 닫히지 않을 때가 있어 쓰지 않는다.
            scrollClipDisabled(!isOverflowing)
        } else {
            self
        }
    }
}

struct BottomSheetModifier: ViewModifier {
    @Binding private var isPresented: Bool
    private let isFullScreenCover: Bool
    private let needHandle: Bool
    private let dismissOnTapOutside: Bool
    private let resize: BottomSheet.Resize
    private let contentVerticalPadding: ModalContentPadding.Vertical
    private let contentHorizontalPadding: ModalContentPadding.Horizontal
    // 클로저를 init에서 바로 실행해 값으로 들고 있는다. 클로저로 들고 있으면 클로저가 읽는 상태
    // (내비게이션 variant·제목 등)만 바뀌었을 때 SwiftUI가 modifier를 같은 값으로 보고 모달 내용을
    // 다시 만들지 않아, 바뀐 값이 모달에 반영되지 않는다.
    private let actionArea: ActionArea?
    private let navigation: ModalNavigation?
    private let onDismiss: (() -> Void)?
    private let bottomSheetContent: AnyView

    init<V: View>(
        isPresented: Binding<Bool>,
        isFullScreenCover: Bool = false,
        needHandle: Bool = true,
        dismissOnTapOutside: Bool = true,
        resize: BottomSheet.Resize = .hug,
        contentVerticalPadding: ModalContentPadding.Vertical = .none,
        contentHorizontalPadding: ModalContentPadding.Horizontal = .default,
        actionArea: (() -> ActionArea)? = nil,
        navigation: (() -> ModalNavigation)? = nil,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder _ content: @escaping () -> V
    ) {
        _isPresented = isPresented
        self.isFullScreenCover = isFullScreenCover
        self.needHandle = needHandle
        self.dismissOnTapOutside = dismissOnTapOutside
        self.resize = resize
        self.contentVerticalPadding = contentVerticalPadding
        self.contentHorizontalPadding = contentHorizontalPadding
        self.actionArea = actionArea?()
        self.navigation = navigation?()
        self.onDismiss = onDismiss
        bottomSheetContent = AnyView(content())
    }
    
    func body(content: Content) -> some View {
        content
            .modifying {
                if isFullScreenCover {
                    $0.fullScreenCover(
                        isPresented: $isPresented,
                        onDismiss: onDismiss
                    ) {
                        BottomSheet {
                            bottomSheetContent
                        }
                        .needHandle(false)
                        .resize(.fill)
                        .modalKind(.full)
                        .contentPadding(
                            vertical: contentVerticalPadding,
                            horizontal: contentHorizontalPadding
                        )
                        .modalNavigation(navigation.map { navigation in { navigation } })
                        .modalActionArea(actionArea.map { actionArea in { actionArea } })
                    }
                } else {
                    $0.sheet(
                        isPresented: $isPresented,
                        onDismiss: onDismiss
                    ) {
                        BottomSheet {
                            bottomSheetContent
                        }
                        .needHandle(needHandle)
                        .dismissOnTapOutside(dismissOnTapOutside)
                        .resize(resize)
                        .contentPadding(
                            vertical: contentVerticalPadding,
                            horizontal: contentHorizontalPadding
                        )
                        .modalNavigation(navigation.map { navigation in { navigation } })
                        .modalActionArea(actionArea.map { actionArea in { actionArea } })
                    }
                }
            }
    }
}

// MARK: - View Extension

extension View {
    /// 바텀 시트 모달을 표시합니다.
    ///
    /// 화면 하단에서 올라오는 바텀 시트 형태의 모달을 표시합니다.
    ///
    /// - Parameters:
    ///   - isPresented: 모달 표시 여부를 제어하는 바인딩
    ///   - isFullScreenCover: 전체 화면 모달로 표시할지 여부, 생략하면 기본값으로 `false` 적용
    ///   - needHandle: 상단 핸들 표시 여부, 생략하면 기본값으로 `true` 적용. 핸들이 없으면 쓸어내려 닫을 수 없습니다
    ///   - dismissOnTapOutside: 핸들이 없을 때 바깥(dim) 탭으로 닫을지 여부, 생략하면 기본값으로 `true` 적용. 핸들이 있으면 따르지 않습니다
    ///   - resize: 모달 크기 조절 방식, 생략하면 기본값으로 `.hug` 적용
    ///   - contentVerticalPadding: 콘텐츠 상하 여백의 적용 범위, 생략하면 기본값으로 `.none` 적용
    ///   - contentHorizontalPadding: 콘텐츠 좌우 여백의 적용 여부, 생략하면 기본값으로 `.default` 적용
    ///   - navigation: 모달 상단에 표시할 네비게이션 클로저, 생략하면 기본값으로 `nil` 적용
    ///   - actionArea: 모달 하단에 배치할 ActionArea를 만드는 클로저, 생략하면 기본값으로 `nil` 적용
    ///   - onDismiss: 모달이 닫힐때 호출될 클로저
    ///   - content: 모달에 표시할 콘텐츠 클로저
    /// - Returns: 바텀 시트 모달이 적용된 뷰
    public func bottomSheet<V: View>(
        isPresented: Binding<Bool>,
        isFullScreenCover: Bool = false,
        needHandle: Bool = true,
        dismissOnTapOutside: Bool = true,
        resize: BottomSheet.Resize = .hug,
        contentVerticalPadding: ModalContentPadding.Vertical = .none,
        contentHorizontalPadding: ModalContentPadding.Horizontal = .default,
        navigation: (() -> ModalNavigation)? = nil,
        actionArea: (() -> ActionArea)? = nil,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder _ content: @escaping () -> V
    ) -> some View {
        modifier(
            BottomSheetModifier(
                isPresented: isPresented,
                isFullScreenCover: isFullScreenCover,
                needHandle: needHandle,
                dismissOnTapOutside: dismissOnTapOutside,
                resize: resize,
                contentVerticalPadding: contentVerticalPadding,
                contentHorizontalPadding: contentHorizontalPadding,
                actionArea: actionArea,
                navigation: navigation,
                onDismiss: onDismiss,
                content
            )
        )
    }

    /// 바텀 시트 모달을 표시합니다.
    ///
    /// - Parameters:
    ///   - isPresented: 모달 표시 여부를 제어하는 바인딩
    ///   - isFullScreenCover: 전체 화면 모달로 표시할지 여부, 생략하면 기본값으로 `false` 적용
    ///   - needHandle: 상단 핸들 표시 여부, 생략하면 기본값으로 `true` 적용
    ///   - resize: 모달 크기 조절 방식, 생략하면 기본값으로 `.hug` 적용
    ///   - ignoresEdgeInsets: 모달 내용이 Edge 인셋을 무시할지 여부
    ///   - navigation: 모달 상단에 표시할 네비게이션 클로저, 생략하면 기본값으로 `nil` 적용
    ///   - actionArea: 모달 하단에 배치할 ActionArea를 만드는 클로저, 생략하면 기본값으로 `nil` 적용
    ///   - onDismiss: 모달이 닫힐때 호출될 클로저
    ///   - content: 모달에 표시할 콘텐츠 클로저
    /// - Returns: 바텀 시트 모달이 적용된 뷰
    @available(
        *, deprecated,
        message: "contentHorizontalPadding을 쓰세요. ignoresEdgeInsets: true는 contentHorizontalPadding: .none과 같습니다."
    )
    public func bottomSheet<V: View>(
        isPresented: Binding<Bool>,
        isFullScreenCover: Bool = false,
        needHandle: Bool = true,
        resize: BottomSheet.Resize = .hug,
        ignoresEdgeInsets: Bool,
        navigation: (() -> ModalNavigation)? = nil,
        actionArea: (() -> ActionArea)? = nil,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder _ content: @escaping () -> V
    ) -> some View {
        bottomSheet(
            isPresented: isPresented,
            isFullScreenCover: isFullScreenCover,
            needHandle: needHandle,
            resize: resize,
            contentVerticalPadding: .none,
            contentHorizontalPadding: ignoresEdgeInsets ? .none : .default,
            navigation: navigation,
            actionArea: actionArea,
            onDismiss: onDismiss,
            content
        )
    }
}

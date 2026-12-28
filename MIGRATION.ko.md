# 마이그레이션 가이드

[English](./MIGRATION.md) | [한국어](./MIGRATION.ko.md)

메이저 버전 업그레이드에 필요한 변경 사항과, 마이너·패치 버전에서 화면이 달라지는 변경을 정리합니다. 최신 버전이 위에 옵니다.

**이 문서는 브레이킹 체인지와 화면이 달라지는 변경만 다룹니다.** 마이너 버전 절(`## X.Y`)은 그 마이너와 이후 패치 버전(`X.Y.Z`)에서 바뀐 내용을 모은 곳입니다. 컴파일은 통과하지만 화면이나 동작이 달라지는 항목이라, 업데이트한 뒤 해당 화면을 확인해주세요. 새로 생긴 컴포넌트와 모디파이어는 [추가된 API](#추가된-api)에 이름만 모아뒀고, 자세한 내용은 [릴리즈 노트](https://github.com/wanteddev/montage-ios/releases)에 있습니다.

각 메이저 절의 기준선은 **직전 메이저의 마지막 릴리즈 태그**입니다. 개발 중에 생겼다가 없어진 API는 이전 버전 사용처가 겪을 일이 없으므로 적지 않습니다.

---

## 4.8

**기준선: v4.7.1 → 4.8.0**

### BottomSheet 핸들 없을 때 쓸어내려 닫기

**성격: 화면 확인**

4.8.0부터 핸들이 없는 바텀시트(`needHandle: false`, `.needHandle(false)`)는 아래로 쓸어내려도 닫히지 않습니다. Android·웹 Montage와 같은 동작입니다. 바깥(dim)을 탭하면 지금처럼 닫힙니다. 바깥 탭 닫기까지 끄려면 새 옵션 `dismissOnTapOutside`를 `false`로 줍니다.

| 상황 | 4.7 | 4.8 |
|---|---|---|
| 핸들 없음, 쓸어내리기 | 닫힘 | **닫히지 않음** |
| 핸들 없음, dim 탭 | 닫힘 | 닫힘 |
| 핸들 없음 + `dismissOnTapOutside: false` | - | 쓸어내리기·dim 탭 모두 막힘 |
| 핸들 없음 + `interactiveDismissDisabled()` | 쓸어내리기·dim 탭 모두 막힘 | **dim 탭으로 닫힘** |
| 핸들 있음 (`interactiveDismissDisabled()` 여부 무관) | 이전과 같음 | 변화 없음 |
| `isFullScreenCover: true` | 쓸어내려 닫히지 않음 | 변화 없음 |

핸들이 없는 시트는 콘텐츠 안쪽에 `interactiveDismissDisabled(false)`를 걸어도 쓸어내려 닫히지 않습니다. 핸들 없이 쓸어내려 닫는 방법은 **대응 없음**입니다. 쓸어내려 닫혀야 하는 화면은 핸들을 켜세요. 핸들이 있는 시트에서 바깥 탭 닫기만 끄는 방법도 **대응 없음**입니다. iOS 시트는 쓸어내리기와 바깥 탭을 함께 다루므로 `dismissOnTapOutside`는 핸들이 없는 시트에만 적용됩니다.

핸들 없이 `interactiveDismissDisabled()`로 바깥 탭까지 막던 시트는 그대로 두면 바깥 탭으로 닫힙니다. 이전 동작을 지키려면 `dismissOnTapOutside`를 끕니다.

```swift
// 4.7
BottomSheet { content }
    .needHandle(false)
    .interactiveDismissDisabled()

// 4.8
BottomSheet { content }
    .needHandle(false)
    .dismissOnTapOutside(false)
```

**확인할 화면**: `grep -rnE "needHandle(: |\()false" --include='*.swift'`로 찾은 화면에 쓸어내리기 말고 닫는 수단(닫기 버튼, dim 탭)이 있는지 확인하세요. 같은 시트에 `interactiveDismissDisabled`를 함께 건 곳은 `dismissOnTapOutside(false)`가 필요한지 확인하세요.

### 화면을 돌린 뒤의 BottomSheet 높이와 하단 여백

**성격: 화면 확인**

4.8.0부터 바텀시트를 띄운 채 화면을 돌려도 시트 높이와 하단 버튼 위치가 새로 열었을 때와 같습니다. 이전에는 돌리는 도중의 safe area로 높이를 정해 시트가 낮게 남거나, 키보드가 없는데도 키보드용 여백 20pt가 들어갈 때가 있었습니다. 코드를 고칠 필요는 없습니다.

| 돌린 뒤 | 4.7 | 4.8 |
|---|---|---|
| `.bottomSheet`, `BottomSheet` 높이 | 새로 열었을 때보다 낮을 때가 있음 | **새로 열었을 때와 같음** |
| 키보드가 없을 때 `ActionArea`, 아래쪽 `Toast`, `SnackBar`의 하단 여백 | 20pt가 더 들어갈 때가 있음 | **더 들어가지 않음** |
| 키보드가 올라와 있을 때의 하단 여백 | 20pt | 변화 없음 |

`Popup` 안의 `ActionArea`는 원래 이 여백을 넣지 않아 그대로입니다.

**확인할 화면**: `grep -rnE "\.bottomSheet\(|BottomSheet \{|ActionArea\(|\.(actionArea|toast|snackBar)\(" --include='*.swift'`로 찾은 화면 중 회전을 지원하는 화면을 키보드 없이 돌려, 시트 높이와 하단 버튼 위치가 새로 열었을 때와 같은지 확인하세요. iPhone Duo에서는 반접힘과 완전히 펼친 상태에서 각각 돌려 보세요. 어긋난 위치를 맞추려고 여백이나 높이를 직접 보정한 곳이 있으면 빼세요.

---

## 4.7

**기준선: v4.7.0 → 4.7.1**

### BottomSheet 세로 반접힘 배치

**성격: 화면 확인**

iOS 27.1 이상 iPhone Duo를 세로로 반쯤 접어 접는 선이 가로로 지나면, `.bottomSheet`가 접는 선 아래 절반 안에 들어가도록 높이를 줄입니다. 시스템 시트는 이 배치를 지원하지 않아 Montage에서 접는 선 위치를 읽어 높이를 정합니다. 내용이 줄어든 높이를 넘으면 시트 안에서 스크롤합니다. Xcode 27.1(iOS 27.1 SDK) 이상으로 빌드한 앱에만 적용되고, 그보다 오래된 Xcode로 빌드하면 이 처리 없이 컴파일되어 4.7.0과 같게 동작합니다.

| 상황 | 4.7.0 | 4.7.1 |
|---|---|---|
| 세로 반접힘 | `resize` 기준 높이 그대로. 접는 선에 걸림 | **접는 선 아래 높이로 줄어듦** |
| 펼침·접힘·가로 반접힘, 일반 iPhone, iOS 27.1 미만, Xcode 27.1 미만 빌드 | 변화 없음 | 변화 없음 |
| 반접힘과 펼침 사이 전환 | - | 시트 높이가 애니메이션 없이 바뀜 |

`fullScreenCover` 형태(`.bottomSheet(isFullScreenCover: true)`)는 대상이 아닙니다. 시스템 `.sheet`에 `presentationDetents`를 직접 붙인 시트나 UIKit `sheetPresentationController` 시트도 바뀌지 않습니다.

**확인할 화면**: `grep -rn "\.bottomSheet(" --include='*.swift'`로 찾은 화면을 Duo 세로 반접힘에서 띄워 줄어든 높이에서도 주요 버튼이 보이는지, 내용이 스크롤되는지 확인하세요.

### BottomSheet 콘텐츠 상태 유지

**성격: 화면 확인**

`.bottomSheet`와 `BottomSheet`가 콘텐츠를 항상 같은 스크롤 영역 안에 그립니다. 4.7.0은 콘텐츠가 시트 높이를 넘는지에 따라 구조를 바꿔 그려서, 높이가 바뀌는 순간 콘텐츠가 새로 만들어지고 `@State`가 초기화됐습니다. API는 그대로입니다. 콘텐츠가 `NavigationStack`이면 아래쪽 여백을 확인하고 필요하면 고쳐야 합니다.

| 상황 | 4.7.0 | 4.7.1 |
|---|---|---|
| 콘텐츠가 시트 높이를 넘거나 다시 줄어듦 | `@State`가 초기화되고 `onAppear`가 다시 불림 | **유지됨** |
| 콘텐츠 안에 `ScrollView`나 `List`가 있음 | 시트 전체가 스크롤될 때가 있음 | **안쪽 목록만 스크롤** (목록을 뺀 나머지가 시트 안에 들어갈 때) |
| 높이를 채우는 콘텐츠(`Spacer` 등)를 `.hug`로 띄움, iOS 18 | 콘텐츠의 최소 높이로 작게 뜰 때가 있음 | **최대 높이까지 커짐** (iOS 26 이상과 같음) |
| 콘텐츠가 `NavigationStack`이고 `actionArea`가 없음 | 하단 safe area 위에서 끝남 | **화면 끝까지 이어져 목록 끝이나 하단 버튼이 홈 인디케이터에 가릴 수 있음** |
| 콘텐츠가 다 보이는 시트를 위로 끎, iOS 18 이하 | 움직이지 않음 | 살짝 튕김 |

**확인할 화면**: `grep -rnE "\.bottomSheet\(|BottomSheet \{" --include='*.swift'`로 찾은 화면 중 콘텐츠가 `NavigationStack`이면 목록 끝과 하단 버튼이 홈 인디케이터에 가리지 않는지 보세요. 가리면 안쪽 화면에 아래쪽 여백을 직접 주거나, 전체 화면이면 SwiftUI의 `.fullScreenCover`를 쓰세요. `.hug`인데 `Spacer`나 `ScrollView`로 높이를 채우면 시트 높이가 의도와 맞는지 확인하세요. 작게 띄우려면 `.fixedHeight`나 `.fixedRatio`를 쓰세요.

### iOS 26.0 Popover 모서리

**성격: 화면 확인**

4.7.1부터 iOS 26.0에서 시스템 radius로 잘리던 Popover 모서리가 스펙 값으로 돌아옵니다. 스펙 값은 그대로이고 코드를 고칠 필요가 없습니다.

| 항목 | 4.7.0 | 4.7.1 |
|---|---|---|
| iOS 26.0의 Popover 모서리 | 34 | **12** |
| iOS 26.5 이상, iOS 18 이하 | 12 | 변화 없음 |

**확인할 화면**: `grep -rnE "\.popover(Normal|Custom)\(" --include='*.swift'`로 찾은 화면을 iOS 26.0에서 열어 확인하세요. `popoverCustom` 콘텐츠를 12보다 큰 radius로 직접 자르면 그 값으로 보입니다.

---

## 4.5

**기준선: v4.4.0 → 4.5.0**

### FramedStyle 그림자·선택·오류 테두리

**성격: 화면 확인**

`framedStyle`의 그림자 기본값이 없음으로 바뀌고, 선택·오류 테두리가 Figma의 링 방식으로 바뀝니다. 선택 여부는 상태와 별개인 `selected` 파라미터로 받습니다. 그래서 오류 상태에서도 선택을 표시할 수 있습니다.

| 항목 | 4.4 | 4.5 |
|---|---|---|
| 그림자 기본값 | `.xsmall` | **`.none`** (`shadowLevel`을 지정할 때만 표시) |
| 선택 테두리 | `surfaceBrandPrimary` 43% 2pt | 흰 1pt 위에 **`lineBrandStrong` 1pt** + 바깥 4pt 링 `lineBrandFocus` |
| 오류 테두리 (미선택) | `foregroundNegativePrimary` 28% | **`lineNegativePrimary`** |
| 오류 테두리 (선택) | 없음 | 흰 1pt 위에 `lineNegativeStrong` 1pt + 바깥 4pt 링 `lineNegativeFocus` |
| 배경 | 모든 상태에서 `backgroundNeutralPrimary` | **없음** (`shadowLevel`을 지정할 때만 `backgroundNeutralPrimary`) |

선택 링은 프레임 바깥 4pt에 그려집니다. 프레임 바로 바깥을 자르는 부모(`clipped()` 등)가 있으면 링이 잘립니다.

`FramedStyle.Status.selected`는 deprecated입니다. `selected: true`로 옮기세요. `Status.allCases`에서도 빠집니다.

```swift
// 4.4
view.framedStyle(status: .selected, borderRadius: 16)
view.framedStyle(status: .normal)  // 그림자 xsmall 적용

// 4.5
view.framedStyle(selected: true, borderRadius: 16)
view.framedStyle(status: .negative, selected: true)  // 오류 상태에서 선택
view.framedStyle(shadowLevel: .xsmall)  // 기존 그림자를 유지하려면 명시
```

**확인할 화면**: `grep -rn "\.framedStyle(" --include='*.swift'`로 찾은 화면에서 그림자가 사라져도 괜찮은지, 배경이 빠져 뒤 색이 비쳐도 괜찮은지, 선택 링이 잘리지 않는지 확인하세요. 그림자가 필요하면 `shadowLevel: .xsmall`을 넘기세요.

### FilterButton 활성 라벨

**성격: 화면 확인**

`.active(true, label:)`의 `label`이 본문을 대체하지 않고 본문 뒤에 덧붙습니다. Figma·Web·Android와 같은 방식입니다. 라벨은 본문과 같은 타이포를 쓰고, 간격은 Large·Medium 4pt, Small·XSmall 2pt입니다. 라벨은 지금처럼 활성 상태일 때만 보입니다.

| 항목 | 4.4 | 4.5 |
|---|---|---|
| `FilterButton(text: "정렬").active(true, label: "최신순")` | `최신순` | **`정렬 최신순`** |
| VoiceOver | 레이블 `정렬`, 값 `최신순` | 변화 없음 |

본문 길이만큼 버튼이 넓어지므로 FilterButton을 한 줄에 여러 개 놓은 화면은 배치를 확인하세요.

**확인할 화면**: `grep -rn "\.active(.*label:" --include='*.swift'`로 찾은 화면에서 라벨에 본문을 중복해 넣지 않았는지(예: `label: "정렬: 최신순"`), 넓어진 버튼이 자리에 맞는지 확인하세요.

---

## 4.3

**기준선: v4.2.4 → 4.3.0**

### 당겨서 새로고침

**성격: 화면 확인**

SwiftUI 당겨서 새로고침이 UIKit용 `PullToRefreshControl`과 같은 구현으로 바뀝니다. `ScrollView.onRefresh(_:)`는 코드를 고칠 필요가 없습니다.

4.2의 `ScrollView.onRefresh(_:)`는 iOS 16·17에서 시스템 `.refreshable`을, iOS 18 이상에서 Montage 자체 구현을 썼습니다. 그래서 iOS 16·17은 스피너가 로고로 바뀌는 정도이고, 동작이 크게 달라지는 쪽은 iOS 18 이상입니다.

| 항목 | 4.2 | 4.3 |
|---|---|---|
| iOS 16·17 | 시스템 스피너 | **Montage 로고** |
| SwiftUI 갱신 중 멈추는 높이 (iOS 18 이상) | 72pt | **60pt** (시스템 기본값, UIKit 화면과 같음). 로고와 컨텐츠 사이 18pt는 그대로입니다 |
| UIKit `PullToRefreshControl` 로고 위치 | 화면 위쪽 끝에서 36pt 아래 고정 | 당기는 동안 **당긴 여백의 가운데**, 갱신 중에는 컨텐츠 위 18pt (로고가 6pt 올라감) |
| 트리거 거리 (iOS 18 이상) | 당긴 거리 144pt | `UIRefreshControl` 시스템 기준 |
| 갱신 중 다시 올려 취소 | iOS 18 이상만 됨 | 4.3.0은 **없음**(갱신이 끝날 때까지 로고가 돕니다). 4.3.1부터 `ScrollView.onRefresh(_:)`·`pullToRefresh(refresh:)`는 **모든 OS에서 됨**. 갱신 작업 `Task`가 취소되므로 iOS 16·17에서는 새로 생기는 동작입니다. UIKit `PullToRefreshControl`은 취소하지 않습니다 |
| 갱신 중 위로 밀 때 로고 | - | 4.3.0은 로고 **위쪽만** 잘립니다. 4.3.1부터 갱신이 끝나 사라질 때처럼 보이는 여백에 맞춰 **위아래가 함께** 잘립니다. SwiftUI·UIKit 모두 해당합니다 |
| 시스템 내비게이션 라지 타이틀 아래 | - | 당긴 거리를 타이틀이 먼저 써서 **조금 당겼을 때 로고가 그려지지 않고**, 로고가 타이틀 위에 나옵니다 (`UIRefreshControl` 기본 동작). `.navigationBarTitleDisplayMode(.inline)`이면 다른 화면과 같습니다 |

`pullToRefresh(scrollYOffset:refresh:)`는 `scrollYOffset`을 쓰지 않게 되어 deprecated입니다. `pullToRefresh(refresh:)`로 옮기세요. iOS 16부터 쓸 수 있습니다.

```swift
// 4.2
SwiftUI.ScrollView { content }
    .onScrollGeometryChange(for: CGFloat.self) { -($0.contentOffset.y + $0.contentInsets.top) } action: { scrollYOffset = $1 }
    .pullToRefresh(scrollYOffset: $scrollYOffset) { await load() }

// 4.3
SwiftUI.ScrollView { content }
    .pullToRefresh { await load() }
```

**확인할 화면**: `grep -rn "\.onRefresh\|\.pullToRefresh\|PullToRefreshControl" --include='*.swift'`로 찾은 화면에서 당겨서 새로고침을 해보세요. 4.3.0에서는 갱신 중 다시 올려 취소하는 동작이 없으니 4.3.1 이상을 쓰세요. 반대로 iOS 16·17에서 갱신이 취소되면 안 되는 화면은 `onRefresh` 클로저가 취소(`CancellationError`)를 받아도 상태가 어긋나지 않는지 확인하세요. 4.3.1에서는 갱신 중 컨텐츠를 위로 밀어 로고가 위아래로 잘리는지도 보세요.

### ContentBadge accent 테두리

**성격: 화면 확인**

4.3.2부터 `ColorStyle.accent(_:background:)`의 테두리(`.outlined`)를 `background`가 아닌 `contentColor` 기준으로 계산합니다. `contentColor`에 `foregroundAccent{색}`을 넘기면 테두리가 Figma의 `lineAccent{색}` 토큰과 같아집니다. 배경 계산은 그대로입니다.

| 항목 | 4.3.1 이하 | 4.3.2 |
|---|---|---|
| 테두리 (`background` 지정) | `background` × 43% | **`contentColor` × 43%** |
| 테두리 (`background` 생략) | `contentColor` × 43% | 변경 없음 |
| 배경 | `(background ?? contentColor)` × 8% | 변경 없음 |

Figma accent 배지와 같게 하려면 아래 조합을 쓰세요. `.solid`는 배경이 `surfaceAccent{색}`, `.outlined`는 배경 없이 테두리만 `lineAccent{색}`이 됩니다.

```swift
ContentBadge(variant: .solid, text: "Badge")      // 배경 surfaceAccentCyan
    .colorStyle(.accent(.semantic(.foregroundAccentCyan), background: .semantic(.surfaceAccentCyanOpaque)))

ContentBadge(variant: .outlined, text: "Badge")   // 테두리 lineAccentCyan
    .colorStyle(.accent(.semantic(.foregroundAccentCyan), background: .semantic(.surfaceAccentCyanOpaque)))
```

**확인할 화면**: `grep -rn "\.accent(.*background:" --include='*.swift'`로 찾은 `ContentBadge` 중 `.outlined` 배지의 테두리 색을 확인하세요. `background`를 생략했거나 `.solid`만 쓰는 곳은 달라지지 않습니다.

---

## 4.0

**기준선: v3.15.2 → 4.0.0**

브레이킹 체인지가 네 갈래입니다. 위에서 아래 순서로 진행하면 컴파일 에러가 가장 빨리 줄어듭니다.

| 순서 | 절 | 성격 | 하는 일 |
|---|---|---|---|
| 1 | [이름이 바뀐 것](#1-이름이-바뀐-것) | 기계적 치환 | 대부분 `sed`로 끝납니다 |
| 2 | [없어져서 다시 짜야 하는 것](#2-없어져서-다시-짜야-하는-것) | 구조 재작성 | 대체 API로 옮깁니다 |
| 3 | [대응이 없는 것](#3-대응이-없는-것) | 직접 선택 | 사용처가 판단해야 합니다 |
| 4 | [화면이 달라지는 것](#4-화면이-달라지는-것) | 화면 확인 | **컴파일 에러가 나지 않습니다** |

**4번을 건너뛰지 마세요.** API는 그대로인데 값만 바뀐 항목이라 빌드가 통과해도 화면이 달라집니다. 치환이 끝났다고 마이그레이션이 끝난 게 아닙니다.

1번도 전부 `sed`로 끝나지는 않습니다. 컬러 토큰 12건은 이름과 함께 색값까지 바뀌고([값이 함께 바뀌는 토큰](#값이-함께-바뀌는-토큰)), `\b` 치환은 Swift 문법을 모르기 때문에 주석이나 문자열 리터럴에 들어간 같은 이름도 함께 바꿉니다. 치환 뒤 diff를 한 번 훑어주세요.

---

## 1. 이름이 바뀐 것

### 1.1 컬러 시맨틱 토큰

`Color.semantic(_:)` / `UIColor.semantic(_:)`에 넘기는 토큰 이름이 전부 바뀝니다. 대부분은 이름만 바뀌지만 **14건은 색값도 함께 바뀝니다.** [값이 함께 바뀌는 토큰](#값이-함께-바뀌는-토큰)을 꼭 확인해주세요.

#### 새 이름 규칙

```
용도 + 역할 + 변형

용도   foreground  텍스트·아이콘
       background  화면 바탕
       surface     화면 위 요소의 배경(카드·필드·버튼)
       line        테두리·구분선
       effect      딤·투명 레이어

역할   Neutral  Brand  Positive  Cautionary  Negative  Disable  Inactive  Accent{색}

변형   Primary → Secondary → Tertiary → Quaternary  (대비가 낮아지는 순서)
       Strong / Heavy   더 진함
       Subtle           더 옅음
       Inverse          반전 배경 위에서 쓰는 색
       Focus            포커스 링
       Opaque           불투명 버전 (접미사 없는 쪽이 반투명)
```

3.x에서 이름 중간에 붙던 `Solid`가 4.0에서는 맨 뒤 `Opaque`로 갑니다. **`lineSolidNormal` → `lineNeutralPrimaryOpaque`**처럼 자리까지 바뀐다는 점만 주의하면 됩니다.

#### Foreground - 텍스트·아이콘

| 3.x | 4.0 | 값 |
|---|---|---|
| `.labelNormal` | `.foregroundNeutralPrimary` | 동일 |
| `.labelStrong` | `.foregroundNeutralStrong` | 동일 |
| `.labelNeutral` | `.foregroundNeutralSecondary` | 동일 |
| `.labelAlternative` | `.foregroundNeutralTertiary` | 동일 |
| `.labelAssistive` | `.foregroundNeutralQuaternary` | 동일 |
| `.inverseLabel` | `.foregroundNeutralInverse` | **미세 변경** |
| `.labelDisable` | `.foregroundDisablePrimary` | 동일 |
| `.interactionInactive` | `.foregroundInactivePrimary` | 동일 |
| `.inversePrimary` | `.foregroundBrandInverse` | 동일 |
| `.statusPositive` | `.foregroundPositivePrimary` | 동일 |
| `.statusCautionary` | `.foregroundCautionaryPrimary` | 동일 |
| `.statusNegative` | `.foregroundNegativePrimary` | 동일 |
| `.accentForegroundBlue` | `.foregroundBrandPrimary` | **변경** |
| `.accentForegroundGreen` | `.foregroundPositivePrimary` | **변경** |
| `.accentForegroundOrange` | `.foregroundCautionaryPrimary` | **변경** |
| `.accentForegroundRed` | `.foregroundNegativeStrong` | **다크 변경** |
| `.accentForegroundLime` | `.foregroundAccentLime` | **다크 변경** |
| `.accentForegroundCyan` | `.foregroundAccentCyan` | **다크 변경** |
| `.accentForegroundLightBlue` | `.foregroundAccentLightBlue` | **다크 변경** |
| `.accentForegroundViolet` | `.foregroundAccentViolet` | **다크 변경** |
| `.accentForegroundPurple` | `.foregroundAccentPurple` | **다크 변경** |
| `.accentForegroundPink` | `.foregroundAccentPink` | **다크 변경** |
| `.accentForegroundRedOrange` | 대응 없음 | [3.1](#31-redorange-토큰) 참고 |

> `accentForeground{색}` 중 Blue·Green·Orange·Red는 **역할이 `Accent{색}`에서 `Brand`·`Positive`·`Cautionary`·`Negative`로 바뀌었습니다.** 이름만 옮기지 말고 그 자리가 정말 그 역할인지 확인해주세요.

#### Background · Surface - 화면 바탕과 요소 배경

| 3.x | 4.0 | 값 |
|---|---|---|
| `.backgroundNormal` | `.backgroundNeutralPrimary` | 동일 |
| `.backgroundNormalAlternative` | `.backgroundNeutralSecondary` | 동일 |
| `.backgroundElevated` | `.surfaceElevatedPrimary` | 동일 |
| `.backgroundElevatedAlternative` | `.surfaceElevatedSecondary` | 동일 |
| `.fillNormal` | `.surfaceNeutralSecondary` | 동일 |
| `.fillAlternative` | `.surfaceNeutralTertiary` | 동일 |
| `.fillStrong` | `.surfaceNeutralStrong` | 동일 |
| `.backgroundStatusPositive` | `.surfacePositivePrimary` | 동일 |
| `.backgroundStatusCautionary` | `.surfaceCautionaryPrimary` | 동일 |
| `.backgroundStatusNegative` | `.surfaceNegativePrimary` | 동일 |
| `.inverseBackground` | `.surfaceNeutralInverse` | 동일 |
| `.primaryNormal` | `.surfaceBrandPrimary` | 동일 |
| `.primaryStrong` | `.surfaceBrandStrong` | 동일 |
| `.primaryHeavy` | `.surfaceBrandHeavy` | 동일 |
| `.interactionDisable` | `.surfaceDisablePrimary` | 동일 |
| `.accentBackgroundLime` | `.surfaceAccentLimeOpaque` | 동일 |
| `.accentBackgroundCyan` | `.surfaceAccentCyanOpaque` | 동일 |
| `.accentBackgroundLightBlue` | `.surfaceAccentLightBlueOpaque` | 동일 |
| `.accentBackgroundViolet` | `.surfaceAccentVioletOpaque` | 동일 |
| `.accentBackgroundPurple` | `.surfaceAccentPurpleOpaque` | 동일 |
| `.accentBackgroundPink` | `.surfaceAccentPinkOpaque` | 동일 |
| `.accentBackgroundRedOrange` | 대응 없음 | [3.1](#31-redorange-토큰) 참고 |

> `background`는 화면 바탕(Primary·Secondary) 두 종만 남았습니다. 나머지 배경 토큰은 `surface`로, 투명 레이어인 `backgroundTransparent*`는 `effect`로 갈라졌습니다.
>
> `accentBackground{색}`은 기본이 **불투명(`Opaque`)** 대응입니다. 반투명 위에 겹쳐 쓰던 자리라면 접미사 없는 `.surfaceAccent{색}`(8% 알파)을 쓰세요.

#### Line - 테두리·구분선

| 3.x | 4.0 | 값 |
|---|---|---|
| `.lineNormal` | `.lineNeutralPrimary` | 동일 |
| `.lineNeutral` | `.lineNeutralSecondary` | 동일 |
| `.lineAlternative` | `.lineNeutralTertiary` | 동일 |
| `.lineSolidNormal` | `.lineNeutralPrimaryOpaque` | 동일 |
| `.lineSolidNeutral` | `.lineNeutralSecondaryOpaque` | 동일 |
| `.lineSolidAlternative` | `.lineNeutralTertiaryOpaque` | 동일 |
| `.linePrimaryNormal` | `.lineBrandPrimary` | 동일 |
| `.linePrimaryStrong` | `.lineBrandStrong` | 동일 |
| `.lineStatusPositiveNormal` | `.linePositivePrimary` | 동일 |
| `.lineStatusCautionaryNormal` | `.lineCautionaryPrimary` | 동일 |
| `.lineStatusNegativeNormal` | `.lineNegativePrimary` | 동일 |
| `.lineStatusNegativeStrong` | `.lineNegativeStrong` | 동일 |

#### Effect - 딤·투명 레이어

| 3.x | 4.0 | 값 |
|---|---|---|
| `.materialDimmer` | `.effectDimmerPrimary` | **다크 변경** |
| `.backgroundTransparent` | `.effectTransparentPrimary` | 동일 |
| `.backgroundTransparentAlternative` | `.effectTransparentSecondary` | 동일 |

#### 값이 함께 바뀌는 토큰

이름만 옮기면 **색이 달라집니다.** 아래 자리는 치환 후 눈으로 확인해주세요.

| 3.x → 4.0 | 라이트 | 다크 |
|---|---|---|
| `accentForegroundBlue` → `foregroundBrandPrimary` | `blue45` `#005EEB` → `blue50` `#0066FF` | `blue45` → `blue60` `#3385FF` |
| `accentForegroundGreen` → `foregroundPositivePrimary` | `green40` `#009632` → `green50` `#00BF40` | `green40` → `green60` `#1ED45A` |
| `accentForegroundOrange` → `foregroundCautionaryPrimary` | `orange39` `#D17600` → `orange50` `#FF9200` | `orange39` → `orange60` `#FFA938` |
| `accentForegroundRed` → `foregroundNegativeStrong` | 동일 (`red40`) | `red40` `#E52222` → `red60` `#FF6363` |
| `accentForegroundLime` → `foregroundAccentLime` | 동일 (`lime37`) | `lime37` `#429E00` → `lime50` `#58CF04` |
| `accentForegroundCyan` → `foregroundAccentCyan` | 동일 (`cyan40`) | `cyan40` `#0098B2` → `cyan50` `#00BDDE` |
| `accentForegroundLightBlue` → `foregroundAccentLightBlue` | 동일 (`lightBlue40`) | `lightBlue40` `#008DCF` → `lightBlue50` `#00AEFF` |
| `accentForegroundViolet` → `foregroundAccentViolet` | 동일 (`violet45`) | `violet45` `#5B37ED` → `violet70` `#9E86FC` |
| `accentForegroundPurple` → `foregroundAccentPurple` | 동일 (`purple40`) | `purple40` `#AD36E3` → `purple60` `#D478FF` |
| `accentForegroundPink` → `foregroundAccentPink` | 동일 (`pink46`) | `pink46` `#E846CD` → `pink60` `#FA73E3` |
| `materialDimmer` → `effectDimmerPrimary` | 동일 | `coolNeutral5` `#0F0F10` → `coolNeutral10` `#171719` (딤이 약간 밝아짐) |
| `inverseLabel` → `foregroundNeutralInverse` | `neutral99` `#F7F7F7` → `coolNeutral99` `#F7F7F8` | `neutral10` `#171717` → `coolNeutral10` `#171719` |

`accentForegroundBlue`·`Green`·`Orange` 세 개는 **라이트 모드에서도 확실히 달라집니다.** 나머지 accent 계열은 다크 모드에서 한 단계 밝아지고, `inverseLabel`은 1/255 수준이라 사실상 티가 나지 않습니다.

#### 표에 없는 토큰

프리미티브 토큰(`neutral*`, `blue*`, `coolNeutral*` …)은 이름·값 모두 그대로입니다.

4.0에서 새로 생긴 토큰(`lineBrandFocus`, `lineNegativeFocus`, `surfaceBrandSubtle`, `surfaceNegativeStrong`, `foregroundAccent*` 등)은 3.x에 대응이 없으므로 이 표에 없습니다. `Color.Semantic`에서 직접 확인해주세요.

> `Color.Semantic`의 doc 주석에 `(구 …)`로 3.x 이름이 적혀 있지만, 일부는 4.0 개발 중에만 존재했던 이름(`fillPrimary`, `fillNegative`, `interactionFocus`, `interactionNegative`)입니다. **3.x에서 올라온다면 이 문서의 표를 기준으로 삼으세요.**

#### 일괄 치환

3.x 토큰 이름이 4.0에 하나도 남지 않아서, `\b`로 끊어 치환하면 엉뚱한 데가 걸릴 일이 없습니다.

```bash
# 확인 먼저
grep -rn "\.labelNormal\b" --include="*.swift" .

# 치환
find . -name "*.swift" -exec sed -i '' \
  -e 's/\.labelNormal\b/.foregroundNeutralPrimary/g' \
  -e 's/\.labelAlternative\b/.foregroundNeutralTertiary/g' \
  -e 's/\.backgroundNormal\b/.backgroundNeutralPrimary/g' \
  {} +
```

---

### 1.2 Spacing · Opacity 토큰

열거형을 거쳐 함수를 부르던 게 정적 프로퍼티 하나로 합쳐지고, 값이 이름에 그대로 들어갑니다.

```swift
// 3.x
.padding(.spacing(.pt20))
.opacity(.p043)

// 4.0
.padding(.spacing20)
.opacity(.opacity43)
```

| 3.x | 4.0 |
|---|---|
| `.spacing(.pt01)` | `.spacing1` |
| `.spacing(.pt02)` | `.spacing2` |
| `.spacing(.pt04)` | `.spacing4` |
| `.spacing(.pt08)` | `.spacing8` |
| `.spacing(.pt12)` | `.spacing12` |
| `.spacing(.pt16)` | `.spacing16` |
| `.spacing(.pt20)` | `.spacing20` |
| `.spacing(.pt24)` | `.spacing24` |
| `.spacing(.pt28)` | **대응 없음** ([3.2](#32-spacing-pt28--pt36)) |
| `.spacing(.pt32)` | `.spacing32` |
| `.spacing(.pt36)` | **대응 없음** ([3.2](#32-spacing-pt28--pt36)) |
| `.spacing(.pt40)` | `.spacing40` |
| `.spacing(.pt48)` | `.spacing48` |
| `.spacing(.pt56)` | `.spacing56` |
| `.spacing(.pt64)` | `.spacing64` |
| `.spacing(.pt72)` | `.spacing72` |
| `.spacing(.pt80)` | `.spacing80` |

`pt08` → `spacing8`처럼 **앞자리 `0`이 없어집니다.** `spacing08`이 아닙니다.

Opacity는 16개가 1:1로 대응하고 값이 같습니다.

| 3.x | 4.0 |
|---|---|
| `.opacity(.p000)` | `.opacity0` |
| `.opacity(.p005)` | `.opacity5` |
| `.opacity(.p008)` | `.opacity8` |
| `.opacity(.p012)` | `.opacity12` |
| `.opacity(.p016)` | `.opacity16` |
| `.opacity(.p022)` | `.opacity22` |
| `.opacity(.p028)` | `.opacity28` |
| `.opacity(.p032)` | `.opacity32` |
| `.opacity(.p035)` | `.opacity35` |
| `.opacity(.p043)` | `.opacity43` |
| `.opacity(.p052)` | `.opacity52` |
| `.opacity(.p061)` | `.opacity61` |
| `.opacity(.p074)` | `.opacity74` |
| `.opacity(.p088)` | `.opacity88` |
| `.opacity(.p097)` | `.opacity97` |
| `.opacity(.p100)` | `.opacity100` |

Opacity 토큰의 타입이 `Double`로 바뀌었습니다. `withAlphaComponent(0)`처럼 숫자를 직접 넣던 자리도 `withAlphaComponent(.opacity0)`으로 정리할 수 있습니다.

`Color.spacing(_:)` / `Color.opacity(_:)` 정적 함수는 제거됐습니다.

---

### 1.3 전역 모디파이어

| 3.x | 4.0 | 비고 |
|---|---|---|
| `.disable(_:)` | `.disabled(_:)` | SwiftUI 표준 모디파이어로 흡수. 컴포넌트가 `isEnabled` 환경값을 읽습니다 |
| `scrollStatus.scrolledToMax` | `scrollStatus.reachedEnd` | `Montage.ScrollView`의 `ScrollStatus` 프로퍼티 |

`disable()` → `disabled()`는 이름만 바뀐 게 아닙니다. 3.x는 컴포넌트가 뷰 전체의 불투명도를 낮춰 흐리게 만들었고, 4.0은 SwiftUI `isEnabled` 값을 읽어 색 토큰(`foregroundDisablePrimary` 등)으로 바꿉니다. [4. 화면이 달라지는 것](#4-화면이-달라지는-것)을 확인해주세요.

`Chip`·`FilterButton`은 3.x에도 `disabled(_:)`가 있었지만 `Self`를 돌려주는 컴포넌트 자체 모디파이어였습니다. 4.0에서 이게 없어지고 SwiftUI 표준이 대신 잡히면서 반환 타입이 `some View`로 바뀝니다. **`.disabled()` 뒤에 컴포넌트 전용 모디파이어를 체이닝하던 자리는 컴파일 에러가 나니 `.disabled()`를 맨 뒤로 보내세요.**

```swift
// 3.x
Chip(variant: variant, size: size, text: text)
    .disabled(disable)
    .active(active)

// 4.0 - .disabled()가 Chip이 아니라 some View를 돌려준다
Chip(variant: variant, size: size, text: text)
    .active(active)
    .disabled(disable)
```

상위 뷰에 걸어 둔 `.disabled(true)`도 이제 두 컴포넌트의 색까지 바꿉니다. 3.x는 자체 프로퍼티로 색을 정해서 위에서 내려온 `.disabled()`는 터치만 막고 색은 그대로였습니다.

---

### 1.4 컴포넌트 API 리네임

#### ListCell

| 3.x | 4.0 |
|---|---|
| `ListCell(title:)` | `ListCell(label:)` |
| `.titleVariant(_:)` | `.labelVariant(_:)` |
| `.titleWeight(_:)` | `.labelWeight(_:)` |
| `.titleColor(_:)` | `.labelColor(_:)` |
| `.caption(_:)` | `.description(_:)` |
| `.fillWidth(false)` | `.variant(.inset)` (기본값) |
| `.fillWidth(true)` | `.variant(.full)` |

`inset`은 인터랙션 배경만 좌우 12 확장하고 모서리 16, `full`은 셀이 좌우 여백 20을 직접 갖습니다. 3.x의 `fillWidth(false)`·`fillWidth(true)`가 쓰던 값 그대로라 이름만 바꾸면 화면은 달라지지 않습니다.

슬롯 재구성은 [2.5 ListCell 슬롯](#25-listcell-슬롯)에 있습니다.

#### TopNavigation 슬롯 프리셋

프리셋 네임스페이스가 `컴포넌트.Resource.슬롯명` 패턴으로 통일됐습니다.

| 3.x | 4.0 |
|---|---|
| `TopNavigation.Resource.LeadingButtonInfo` | `TopNavigation.Resource.Leading` |
| `TopNavigation.Resource.TrailingButtonInfo` | `TopNavigation.Resource.Trailing` |

```swift
// 3.x
TopNavigation.LeadingButton(TopNavigation.Resource.LeadingButtonInfo.back(action: { dismiss() }))

// 4.0
TopNavigation.LeadingButton(TopNavigation.Resource.Leading.back(action: { dismiss() }))
```

#### Select 선행 요소

선행 요소 프리셋도 `컴포넌트.Resource.슬롯명` 패턴으로 옮겼습니다. 모디파이어는 `ModalNavigation`처럼 `leading(_:)`입니다. 렌더 결과는 같습니다.

| 3.x | 4.0 |
|---|---|
| `Select.LeadingContent` | `Select.Resource.Leading` |
| `.leadingContent(_:)` | `.leading(_:)` |
| `.custom { … }` | `.slot { … }` |

```swift
// 3.x
Select(variant: .single(), items: $items)
    .leadingContent(.icon(.search))
Select(variant: .single(), items: $items)
    .leadingContent(.custom { Text("이력서") })

// 4.0
Select(variant: .single(), items: $items)
    .leading(.icon(.search))
Select(variant: .single(), items: $items)
    .leading(.slot { Text("이력서") })
```

#### 입력 컴포넌트

| 3.x | 4.0 | 대상 |
|---|---|---|
| `.heading(_:)` | `.label(_:required:)` | `TextField` · `TextArea` · `Select` |
| `.requiredBadge(_:)` | `.label(_:required:)`의 `required` | `TextField` · `TextArea` · `Select` |
| `.description(_:)` | `.message(_:)` | `TextArea` · `Select` |
| `.inputCharacterLimit(_:)` | `.maxLength(_:)` | `TextArea` |
| `.status(.negative(description:))` | `.status(.negative)` + `.message(_:)` | `TextField` |
| `.negative(_:)` | `.status(_:)` (`true` → `.negative`, `false` → `.normal`) | `Select` |

`TextField.Status`에서 연관값이 빠졌습니다. `.normal()` → `.normal`, `.negative(description:)` → `.negative`.

구조가 바뀌는 부분은 [2.1 입력 컴포넌트의 라벨·메시지·카운터](#21-입력-컴포넌트의-라벨메시지카운터)에 있습니다.

#### Button · TextButton

`fill(horizontal:vertical:)`이 제거되고 `fillWidth(_:)`로 대체됐습니다.

| 3.x | 4.0 |
|---|---|
| `.fill(horizontal: true)` | `.fillWidth(true)` |
| `.fill(horizontal: true, vertical: false)` | `.fillWidth(true)` |
| `.fill(horizontal: true, vertical: true)` | `.fillWidth(true)` |

`vertical`은 3.x에서도 아무 일을 하지 않았습니다. 파라미터로 받기만 하고 함수 본문이 그 값을 버려서, `vertical: true`로 부르던 곳도 버튼 높이가 늘어난 적이 없습니다. 세 경우 모두 렌더 결과가 같으니 기계적으로 치환해도 됩니다.

#### IconButton

`normal` variant의 사이즈가 `Int`에서 `NormalSize` 열거형으로 바뀌었습니다.

| 3.x | 4.0 | 아이콘 글리프 | 컨테이너 |
|---|---|---|---|
| `.normal(size: 16)` | `.normal(size: .small)` | 16 | 24 |
| `.normal(size: 18)` | `.normal(size: .medium)` | 18 | 28 |
| `.normal(size: 20)` | `.normal(size: .large)` | 20 | 32 |
| `.normal(size: 24)` | `.normal(size: .xlarge)` | 24 | 36 |

글리프 크기는 그대로고 **터치 컨테이너만 커집니다.** 배경·테두리 없는 variant라 트레일링 아이콘이 약 6pt 움직이거나 행 높이가 약 8pt 늘어나는 정도입니다.

표준 4개(16·18·20·24) 외의 크기는 `.custom(size:)`로 옮깁니다. 숫자의 뜻은 `interactionOverflow()`를 켰는지에 따라 달라집니다.

- **켜면 숫자는 아이콘 크기입니다.** 3.x 값을 그대로 넣으면 됩니다. 인터랙션 영역은 `max(24, ceil(아이콘 × 1.5 ÷ 4) × 4)`, 즉 아이콘의 1.5배를 4의 배수로 올림한 값입니다. 웹과 같은 규칙입니다.
- **끄면 숫자는 컨테이너입니다.** 3.x 값을 그대로 넣으면 아이콘이 작아집니다. `.custom(size: 22)`는 컨테이너가 `[24, 64]`로 clamp되어 24가 되고 아이콘은 16이 됩니다.

```swift
// 3.x
IconButton(variant: .normal(size: 22), icon: .search)

// 4.0 - 아이콘 22 그대로, 인터랙션 영역 36
IconButton(variant: .normal(size: .custom(size: 22)), icon: .search)
    .interactionOverflow()
```

`interactionOverflow()`를 켰을 때 아이콘별 인터랙션 영역은 다음과 같습니다.

| 아이콘 | 12 | 22 | 28 | 32 | 40 | 48 | 64 |
|---|---|---|---|---|---|---|---|
| 인터랙션 영역 | 24 | 36 | 44 | 48 | 60 | 72 | 96 |

끈 상태에서는 원하는 아이콘 크기가 나오는 컨테이너 값을 골라야 합니다.

| 컨테이너 | 24 | 28 | 32 | 36 | 40 | 48 | 56 | 64 |
|---|---|---|---|---|---|---|---|---|
| 아이콘 | 16 | 18 | 20 | 24 | 28 | 32 | 36 | 40 |

**3.x처럼 간격을 유지하려면** `interactionOverflow()`를 켭니다. 버튼이 차지하는 컨테이너가 아이콘 크기로 줄고 인터랙션 영역은 그대로 남아 상하좌우로 넘치므로, 터치 영역은 4.0 크기를 지키면서 간격만 3.x로 돌아옵니다.

```swift
// 3.x - 숫자가 아이콘 크기이고 컨테이너도 같았다
IconButton(variant: .normal(size: 20), icon: .search)

// 4.0 - 터치 영역은 32, 차지하는 자리는 3.x와 같은 20
IconButton(variant: .normal(size: .large), icon: .search)
    .interactionOverflow()
```

사이즈별로 차지하는 자리와 넘치는 양은 다음과 같습니다.

- `.small` - 자리 16, 상하좌우 4씩 넘침
- `.medium` - 18, 5
- `.large` - 20, 6
- `.xlarge` - 24, 6

프리셋의 아이콘·인터랙션 영역·radius 값은 켜든 끄든 같습니다. `.custom(size:)`는 켜면 위 계산식을 따르고, 컨테이너는 아이콘 크기, 넘침은 `(인터랙션 영역 - 아이콘) ÷ 2`입니다. `normal` 외의 variant에서는 무시됩니다.

#### PushBadge

| 3.x | 4.0 |
|---|---|
| `.new` | `.text("N")` |
| `.number(count)` | `.maxCount(count, max: 99)` |

한 글자일 때 최소 너비 + 패딩 대신 `badgeSize` 정사각(xsmall 16 / small 20 / medium 24)으로 고정됩니다. `N`처럼 좁은 글자는 픽셀 차이가 없고, 한글 한 글자나 `M`·`W`에서도 찌그러지지 않습니다.

확대 상한도 생겼습니다. 3.x는 글자 크기를 접근성 단계까지 키우면 뱃지도 계속 커졌지만, 4.0은 `xxxLarge`에서 멈춥니다. 뱃지가 얹히는 아이콘·아바타는 Dynamic Type을 따라 커지지 않아서, 뱃지만 계속 커지면 대상을 덮어버리기 때문입니다.

#### SegmentedControl

| 3.x | 4.0 |
|---|---|
| `Item(image:title:)` | `Item(leadingIcon:title:)` |
| `icon` 토글 | `.iconOnly(_:)` |

`variant(_:)` 모디파이어 제거는 [3.3](#33-segmentedcontrol-outlined-variant)를 보세요.

#### Accordion

| 3.x | 4.0 |
|---|---|
| `.fillWidth(false)` | `.variant(.inset)` (기본값) |
| `.fillWidth(true)` | `.variant(.full)` |

ListCell과 같은 이름으로 맞췄습니다. `inset`은 인터랙션 배경만 좌우 12 확장하고 모서리 12, `full`은 아코디언이 좌우 여백 20을 직접 갖습니다. 3.x 값 그대로라 이름만 바꾸면 화면은 달라지지 않습니다.

`trailingContent`에서 인자 없는 오버로드가 빠지고 펼침 여부(`Bool`)를 받는 오버로드만 남았습니다.

```swift
// 3.x
.trailingContent { Chevron() }

// 4.0
.trailingContent { _ in Chevron() }
```

#### FilterButton

펼침 상태를 `init`의 `state: Binding<FilterButton.State>` 대신 `.expanded(_:)` 모디파이어(`Bool`)로 받습니다. 웹·Android와 같은 이름과 타입입니다. 컴포넌트가 이 값을 바꾸지 않아 바인딩이 아닌 값으로 받습니다.

| 3.x | 4.0 |
|---|---|
| `state: .constant(.normal)` | 생략 |
| `state: .constant(.expand)` | `.expanded()` |
| `state: $state` (`FilterButton.State`) | `.expanded(isExpanded)` (`Bool`) |

```swift
// 3.x
@State private var state: FilterButton.State = .normal
FilterButton(text: "카테고리", state: $state)

// 4.0
@State private var isExpanded = false
FilterButton(text: "카테고리")
    .expanded(isExpanded)
```

`FilterButton.State` 타입은 없어집니다. 상태 변수 타입까지 `Bool`로 바꿔주세요.

#### init에서 빠진 파라미터

비활성 여부와 배경색이 `init` 파라미터에서 모디파이어로 옮겨갔습니다.

| 3.x | 4.0 |
|---|---|
| `TopNavigation(scrollOffset:backgroundColor:)` | `TopNavigation(scrollOffset:)` + `.backgroundColor(_:)` |
| `TopNavigation.TrailingIconButton(icon:disable:showPushBadge:action:)` | `(icon:showPushBadge:action:)` + `.disabled(_:)` |
| `TopNavigation.TrailingTextButton(text:disable:action:)` | `(text:action:)` + `.disabled(_:)` |
| `framedStyle(status:borderRadius:shadowLevel:disabled:)` | `framedStyle(status:borderRadius:shadowLevel:)` + `.disabled(_:)` |

`disable:`을 넘기던 자리는 [1.3 전역 모디파이어](#13-전역-모디파이어)와 같은 방식으로 SwiftUI 표준 `.disabled(_:)`를 씁니다.

#### Skeleton

가변 폭 배열 대신 타이포그래피 `variant`를 받습니다. 줄 높이와 줄 수를 variant에서 자동 계산합니다.

```swift
// 3.x
Skeleton.SkeletonView(.text(lengths: [._25, ._50, ._75]))

// 4.0
Skeleton.SkeletonView(.text(variant: .body1))
```

플레이스홀더 바 폭이 가변(25/50/75/100%)에서 균일로 바뀝니다. 여러 줄을 흉내내려면 `SkeletonView`를 여러 개 놓으세요.

#### Avatar

`border(color:)`의 기본값이 `.lineAlternative`에서 `.lineNeutralTertiary`로 바뀌었습니다. 같은 색을 가리키는 새 이름이라 렌더 결과는 같습니다.

#### Popup · BottomSheet 콘텐츠 여백

`ignoresEdgeInsets(_:)`가 `contentPadding(vertical:horizontal:)`로 바뀝니다. 상하와 좌우를 따로 켜고 끕니다.

| 3.x | 4.0 |
|---|---|
| `.ignoresEdgeInsets()` | `.contentPadding(horizontal: .none)` |
| `.ignoresEdgeInsets(true)` | `.contentPadding(horizontal: .none)` |
| `.ignoresEdgeInsets(false)` | `.contentPadding()` (생략 가능) |

`popup(...)` · `bottomSheet(...)` 수정자의 `ignoresEdgeInsets:` 인자도 같습니다.

```swift
// 3.x
.bottomSheet(isPresented: $isPresented, ignoresEdgeInsets: true) { ... }

// 4.0
.bottomSheet(isPresented: $isPresented, contentHorizontalPadding: .none) { ... }
```

**상하 여백은 기본값이 달라졌습니다.** 3.x는 내비게이션이 없으면 위쪽 20을 자동으로 넣었는데, 4.0은 넣지 않습니다. 내비게이션 없이 쓰던 자리는 `vertical:`을 직접 지정해주세요.

```swift
// 3.x에서 내비게이션 없이 쓰던 팝업 - 위쪽 20이 자동으로 들어갔다
.popup(isPresented: $isPresented) { Text("메시지") }

// 4.0 - 같은 모양을 내려면 위쪽 여백을 직접 켠다
.popup(isPresented: $isPresented, contentVerticalPadding: .top) { Text("메시지") }
```

`vertical:`은 `.none`(기본) · `.top` · `.bottom` · `.both`, `horizontal:`은 `.none` · `.default`(기본)입니다.

---

## 2. 없어져서 다시 짜야 하는 것

### 2.1 입력 컴포넌트의 라벨·메시지·카운터

3.x는 `TextField`가 라벨과 에러 메시지까지 자기 안에서 그렸습니다. 4.0은 `TextField`·`TextArea`·`Select` 세 컴포넌트가 입력 칸만 그리고, `label`·`message`·`accessory`를 붙이면 **`FormControl`이 감싸면서 라벨과 메시지를 대신 배치합니다.**

```swift
// 4.0에서 .label()·.message()를 붙이면 내부적으로 이렇게 됩니다
FormControl {
    TextField(text: $email)   // 입력만 그린다
}
.label("이메일")               // 라벨은 필드 위에
.message(errorMessage)         // 메시지는 필드 아래에
```

FormControl로 감싸는 건 자동이라 호출부는 모디파이어만 바꾸면 됩니다. 다만 **뷰 계층이 달라져서 필드 높이와 폼 전체 높이가 변합니다.** 이름만 바꾸는 치환이 아닙니다.

| 3.x (필드 내부) | 4.0 | 위치 |
|---|---|---|
| `.heading("이메일")` | `.label("이메일")` | 필드 **위** |
| `.requiredBadge(true)` | `.label("이메일", required: true)` | 라벨 옆 |
| `.status(.negative(description: msg))` | `.status(.negative)` + `.message(msg)` | 필드 **아래** |
| `.bottomResources(trailing: [.characterCount(limit:)])` | `.accessory { … }` | 필드 아래 **우측** |
| `.disable(_:)` | `.disabled(_:)` | - |

#### TextField

```swift
// 3.x
Montage.TextField(text: $email)
    .heading(String(localized: "이메일"))
    .placeholder(String(localized: "이메일을 입력해주세요."))
    .status(isInvalidated ? .negative(description: errorMessage) : .normal())
    .disable(isDisabled)

// 4.0
Montage.TextField(text: $email)
    .label(String(localized: "이메일"))
    .placeholder(String(localized: "이메일을 입력해주세요."))
    .status(isInvalidated ? .negative : .normal)
    .message(isInvalidated ? errorMessage : nil)
    .disabled(isDisabled)
```

라벨은 필드의 접근성 라벨로, 메시지는 접근성 힌트로 연결됩니다.

#### TextArea + 글자수 카운터

```swift
// 3.x
TextArea(text: $feedback, focus: $focus)
    .resize(.fixed(min: 116, max: 116))
    .placeholder("좋았던 점이나 아쉬운 점을 적어주세요.")
    .bottomResources(trailing: [.characterCount(limit: 1000)])

// 4.0
TextArea(text: $feedback, focus: $focus)
    .maxLength(1000)
    .resize(.fixed(min: 116, max: 116))
    .placeholder(String(localized: "좋았던 점이나 아쉬운 점을 적어주세요."))
    .accessory {
        Text(verbatim: "\(feedback.count)/1000")
            .typography(variant: .label2, weight: .medium, semantic: .foregroundNeutralTertiary)
    }
```

`.characterCount` 리소스가 제거됐습니다. 카운터는 이제 호출부가 직접 그립니다. 두 가지를 챙겨주세요.

- **입력 상한은 `maxLength(_:)`로 필드에 줍니다.** 카운터 표시와 입력 제한이 분리됐습니다.
- **`Text(verbatim:)`을 쓰세요.** `Text("\(count)/\(limit)")`는 `LocalizedStringKey` 보간을 타서 상한이 1000 이상일 때 로케일 천단위 구분자가 붙습니다(`5,000`). `verbatim:`이면 `5000`으로 나옵니다.

세 컴포넌트가 공통으로 갖는 모디파이어는 다섯 개입니다.

`.label(_:required:)` · `.message(_:)` · `.labelPlacement(_:)` · `.labelWidth(_:)` · `.accessory { }`

#### FormControl로 감싸는 경우

위 모디파이어를 하나라도 붙이면 내부에서 `FormControl`로 감싸지므로, 대부분의 화면은 `FormControl`을 쓸 일이 없습니다. 직접 쓰는 게 나은 경우는 셋입니다.

- 앱에서 직접 만든 입력 컴포넌트를 감쌀 때
- 어떤 입력 컴포넌트가 들어갈지 런타임에 바뀌어 래퍼 설정을 한곳에 모아야 할 때
- `FormControlGroup`으로 여러 필드의 라벨 폭을 맞출 때

```swift
FormControl { context in
    Montage.TextField(text: $email)
        .status(context.status.textFieldStatus)
        .placeholder(String(localized: "이메일을 입력해주세요."))
}
.label(String(localized: "이메일"))
.status(isInvalidated ? .negative : .normal)
.message(isInvalidated ? errorMessage : nil)
```

`size`·`status`는 **컴포넌트에 직접 준 값 → `FormControl` 전파값 → 기본값**(`.large` / `.normal`) 순으로 정해집니다. 슬롯 안까지 전파되므로 보통 `FormControl`에 한 번만 주면 됩니다. 반대로 컴포넌트에 상태를 따로 주면 라벨·메시지 색이 따로 놀 수 있으니, 위 예제처럼 `context.status`로 받아 내려주세요.

`FormControl`의 나머지 모디파이어: `size(.large/.medium)`, `labelPlacement(.top/.leading)`, `labelWidth(_:)`, `label(_:required:)`.

#### 자체 입력 래퍼가 있다면

`AutoCompleteTextInput`처럼 내부에 `TextField`를 감싼 래퍼는 **래퍼 자체를 `FormControl`로 감싸고**, 상태·메시지 파라미터를 래퍼 인터페이스로 노출하는 편이 낫습니다. 래퍼 안에서 `FormControl`을 쓰면 라벨을 밖에서 주기 어려워집니다.

---

### 2.2 TextArea 하단 리소스

`bottomResources`의 시그니처와 리소스 타입이 모두 바뀌었습니다.

```swift
// 3.x - 하나의 Resource 타입을 leading/trailing 양쪽에 넘김
public func bottomResources(
    leading leadingResources: [Resource] = [],
    trailing trailingResources: [Resource] = [],
    leadingResourceSpacing: CGFloat = 4,
    trailingResourceSpacing: CGFloat = 4
) -> Self

// 4.0 - 슬롯별로 타입이 갈림
public func bottomResources(
    leading: [Resource.Leading] = [],
    trailing: [Resource.Trailing] = [],
    leadingResourceSpacing: CGFloat? = nil,
    trailingResourceSpacing: CGFloat? = nil
) -> Self
```

- 인자 라벨이 `leading leadingResources:` → `leading:`으로 바뀌었습니다.
- 리소스 간 간격 기본값이 고정 `4`에서 **사이즈별 기본값(large 8 / medium 6)**으로 바뀝니다. 명시하지 않았다면 간격이 넓어집니다.

프리셋 대응은 이렇습니다.

| 3.x `Resource` | 4.0 |
|---|---|
| `.icon` | `Resource.Leading.icon` / `Resource.Trailing.icon` |
| `.iconButton` | `Resource.Leading.iconButton` / `Resource.Trailing.iconButton` |
| `.characterCount` | 제거 - [2.1](#21-입력-컴포넌트의-라벨메시지카운터)의 `accessory` |
| `.textButton` · `.chip` · `.filterButton` · `.badge` | **대응 없음** ([3.5](#35-textarea-하단-리소스-프리셋)) |
| - | `.contentBadge` · `.segmentedControl` 신설, trailing 전용 `.button` · `.primaryIconButton` 신설 |
| `.slot` 없음 | `Resource.Leading.slot { }` / `Resource.Trailing.slot { }` |

프리셋에 없는 구성은 `slot(_:)`으로 직접 넣습니다.

---

### 2.3 ActionArea

`Model` 구조체와 고정 파라미터가 사라지고 호출부가 뷰를 직접 넣습니다.

```swift
// 3.x
.actionArea(
    variant: .neutral(main: .init(text: "확인", action: { … }))
)
// 또는
.bottomSheet(isPresented: $isPresented, actionAreaModel: .init(variant: …)) {
    Content()
}

// 4.0
.actionArea {
    ActionArea(variant: .neutral(main: .init(text: "확인", action: { … })))
}
// 또는
.bottomSheet(
    isPresented: $isPresented,
    actionArea: { ActionArea(variant: …) },
    { Content() }
)
```

`BottomSheet`·`Popup`의 `modalActionArea(_:)`도 `ActionArea.Model?`에서 `(() -> ActionArea)?`로 바뀌었습니다.

`actionArea` 슬롯 클로저에는 `@ViewBuilder`가 **붙지 않습니다.** `if`문을 쓰면 `_ConditionalContent`가 되어 `ActionArea` 타입 제약이 깨집니다. 조건 분기는 삼항 연산자나 모디파이어 체인으로 처리하세요.

```swift
// 안 됩니다
.actionArea { if isEditing { ActionArea(variant: a) } else { ActionArea(variant: b) } }

// 이렇게
.actionArea { ActionArea(variant: isEditing ? a : b) }
```

#### 투명 배경 제어

투명 배경을 직접 제어하던 API가 없어졌습니다. 4.0에서는 배경과 상단 그라데이션이 스크롤 하단 도달 신호(`scrollReachedEnd`) 하나로 함께 결정됩니다.

| 3.x | 4.0 |
|---|---|
| `.transparentBackground(_:)` | 제거 |
| `ActionArea.BackgroundTransparencyControl` (`.automatic` / `.manual`) | 제거 |
| `actionArea(backgroundTransparency:)` | 제거 - `actionArea(scrollReachedEnd:)` |

| `scrollReachedEnd` | `extra` 슬롯 | 상단 그라데이션 | 배경 |
|---|---|---|---|
| 넘기지 않음 또는 `false` | 무관 | 표시 | 불투명 |
| `true` | 비어 있음 | 숨김 | **투명** |
| `true` | 있음 | 숨김 | 불투명 |

그라데이션은 "아래에 가려진 콘텐츠가 있다"는 신호이고 0.5초에 걸쳐 켜졌다 꺼집니다.

`Montage.ScrollView`를 쓰면 스크롤 바닥 도달이 자동 전달되므로 아무것도 넘기지 않아도 3.x의 `.automatic`과 같습니다. `SwiftUI.ScrollView`/`List`처럼 신호를 올려주지 않는 컨테이너를 쓸 때만 직접 넘기세요.

**`.manual`로 배경을 직접 투명하게 만들던 자리는 하단 도달 신호를 직접 넘기면 됩니다.** 스크롤 컨테이너가 아예 없는 화면(팝업·시트 안의 고정 높이 콘텐츠)은 신호가 올라올 데가 없어서 ActionArea가 "아래에 가려진 콘텐츠가 있다"고 보고 그라데이션과 배경을 그립니다. `true`를 넘기면 그라데이션이 숨겨지고 배경이 비칩니다.

넘기는 자리가 두 군데입니다.

```swift
// 뷰에 모디파이어로 붙이는 경우
content
    .actionArea(scrollReachedEnd: true) { ActionArea(variant: …) }

// BottomSheet·Popup 처럼 actionArea: 인자로 넘기는 경우 - ActionArea 에 직접 체인한다
.popup(isPresented: $isPresented, actionArea: {
    ActionArea(variant: …)
        .scrollReachedEnd(true)
})
```

배경색 자체를 바꿔야 한다면 `backgroundColor(_:)`를 씁니다(배경과 그라데이션 시작색에 함께 적용). 두 방법으로 안 되는 화면이 있으면 [이슈](https://github.com/wanteddev/montage-ios/issues)로 알려주세요.

스펙 변경은 [4. 화면이 달라지는 것](#4-화면이-달라지는-것)에 있습니다.

---

### 2.4 View.topNavigation(...) 제거

화면 상단을 붙이던 `View.topNavigation(...)` 모디파이어 두 개가 통째로 사라졌습니다. `TopNavigation` 컴포넌트를 직접 배치하거나, 새로 생긴 `ScreenScaffold`로 화면을 조립합니다.

```swift
// 3.x
content
    .topNavigation(
        title: "설정",
        leadingContent: { TopNavigation.LeadingButton(.back(action: { dismiss() })) },
        withBottom: .init(variant: .neutral(main: .init(text: "저장", action: save)))
    )

// 4.0
ScreenScaffold(
    navigation: {
        TopNavigation(title: "설정")
            .leadingContent { TopNavigation.LeadingButton(.back(action: { dismiss() })) }
    },
    actionArea: {
        ActionArea(variant: .neutral(main: .init(text: "저장", action: save)))
    }
) {
    content
}
.backgroundColor(.semantic(.backgroundNeutralPrimary))
```

`ScreenScaffold`는 `TopNavigation` + 본문 + `ActionArea`를 한 화면으로 조립하면서 화면마다 손으로 맞추던 스크롤 오프셋 전달과 하단 여백 계산을 대신합니다.

`ActionArea`를 `safeAreaInset(edge: .bottom)`으로 넣기 때문에 스크롤 컨테이너가 그만큼 콘텐츠 인셋을 잡습니다. **바닥까지 내렸을 때 마지막 요소가 버튼에 가리지 않도록 호출부가 손으로 비워 주던 여백은 지우세요.**

| `scrollContainer` | 언제 |
|---|---|
| `.builtIn` (기본) | 스캐폴드가 `Montage.ScrollView`를 깔고 스크롤 상태를 직접 잼 |
| `.custom` | `List`처럼 컨테이너를 바꿀 수 없을 때. 콘텐츠가 `reportsScrollOffset(_:)`·`reportsScrollReachedEnd(_:)`로 신호를 올려야 함 |

`navigation`·`actionArea` 슬롯 클로저에도 **`@ViewBuilder`가 붙지 않습니다.** 조건부로 넣을 때는 `actionArea: isEditing ? slot : nil`처럼 클로저 자체를 갈라 주세요.

`BottomSheet`·`Popup` 안에는 넣지 않습니다. 두 컴포넌트가 같은 일을 하고 `ActionArea` 높이를 자기 높이 계산에 쓰므로 그쪽 `actionArea:` 인자로 넘기세요. 전체 화면 커버나 push한 화면은 시트가 아니므로 여기에 해당하지 않습니다.

`List`를 쓸 때는 행 배경과 스크롤 배경을 **둘 다** 걷어내야 합니다. 하나만 처리하면 `backgroundColor(_:)`로 지정한 색이 가려지고, `ActionArea`가 바닥에서 투명해질 때 그 경계가 드러납니다.

---

### 2.5 ListCell 슬롯

`leadingContent {}` / `trailingContent {}`가 프리셋 배열을 받는 네 개의 슬롯 모디파이어로 바뀌었습니다.

| 3.x | 4.0 |
|---|---|
| `.leadingContent { … }` | `.leadingResources([.slot { … }])` |
| `.trailingContent { _ in … }` | `.trailingResources([.slot { … }])` |
| `.interactionPadding(_:)` | 제거 - `variant(_:)`에 통합 |
| `.verticalAlign(_:)`의 타입 `VerticalAlignment` | `ListCell.VerticalAlign` |

```swift
// 3.x
ListCell(title: option.title) { onSelect() }
    .fillWidth()
    .leadingContent {
        Avatar(option.imageUrl, variant: .company, size: .xsmall)
    }

// 4.0
ListCell(label: option.title) { onSelect() }
    .variant(.full)
    .leadingResources([.slot {
        Avatar(option.imageUrl, variant: .company, size: .xsmall)
    }])
```

슬롯이 네 개로 늘었습니다: `leadingResources`, `labelTrailingResources`, `trailingResources`, `extraResources`. 자주 쓰는 조합은 프리셋으로 있습니다.

```swift
.leadingResources([.icon(.search), .checkbox(checked: isChecked)])
.leadingResources([.radio(checked: isSelected)])
.leadingResources([.avatar(url, variant: .company)])
.leadingResources([.thumbnail(url)])
.leadingResources([.slot { AnyCustomView() }])   // 프리셋에 없으면 slot
```

`.verticalAlign(.bottom)`은 [3.4](#34-listcell-verticalalignbottom)를 보세요.

---

### 2.6 Chip 이미지 슬롯

이미지 파라미터가 콘텐츠 슬롯으로 바뀌었습니다.

| 3.x | 4.0 |
|---|---|
| `leadingImage:` / `trailingImage:` | `.leadingContent { … }` / `.trailingContent { … }` |
| `.imageColor(_:)` | 슬롯 안에서 직접 지정 |
| `.iconOnly(_:)` | 제거 - `leadingContent`만 채우면 됩니다 |

아이콘 크기·색을 컴포넌트가 정해주지 않으므로 **사용처가 직접 넣어야 합니다.** 3.x가 size별로 넣던 값은 이렇습니다.

| Chip size | 아이콘 크기 |
|---|---|
| `.large` | 16 |
| `.medium` · `.small` | 14 |
| `.xsmall` | 12 |

```swift
// 4.0
Chip(text: skill.name, variant: .outlined, size: .medium)
    .trailingContent {
        Image.icon(.close)
            .resizable()
            .frame(width: 14, height: 14)
            .foregroundStyle(Color.semantic(.foregroundNeutralTertiary))
    }
```

---

### 2.7 FallbackView 여백

`init`에서 `image:`와 `button:`이 빠졌습니다.

| 3.x | 4.0 |
|---|---|
| `FallbackView(image:title:description:button:)` | `FallbackView(title:description:)` |
| `button:` 슬롯 | `buttonActionArea(_:)` |
| `image:` 슬롯 | **대응 없음** ([3.6](#36-fallbackview-이미지-슬롯)) |

여백을 지정하는 `Padding` 열거형도 생기고 **상하 최소 여백이 컴포넌트에 내장됐습니다.**

```swift
public enum Padding {
    case normal   // 160 (기본값)
    case compact  // 80
}
```

```swift
// 3.x - 밖에서 여백을 줬습니다
FallbackView(…)
    .padding(.vertical, 80)

// 4.0 - 컴포넌트에 맡깁니다
FallbackView(…)
    .padding(.compact)
```

**밖에서 주던 여백과 고정 높이를 반드시 정리하세요.** 그대로 두면 이중 적용됩니다. 특히 `frame(height:)`는 최소 여백 160(또는 80)에 콘텐츠까지 들어가지 않아 넘칩니다.

| 3.x | 4.0 |
|---|---|
| `.padding(.vertical, 160)` | 제거 (기본 `.normal` = 160) |
| `.padding(.vertical, 120)` | 제거 |
| `.padding(.vertical, 80)` | `.padding(.compact)` |
| `.padding(.vertical, 48)` | `.padding(.compact)` |
| `.frame(height: 200)` | `.padding(.compact)` + 고정 높이 제거 |

버튼 영역은 `buttonActionArea(_:)`로 넘깁니다(`.single` / `.horizontal` / `.vertical`).

---

### 2.8 제거된 UIKit 래퍼

deprecated UIKit 래퍼가 제거됐습니다. SwiftUI 컴포넌트를 `UIHostingController`로 브리징하세요.

| 제거됨 | 대체 |
|---|---|
| `Montage.Button.SolidUIButton` | `Montage.Button(variant: .solid, …)` |
| `Montage.Button.OutlinedUIButton` | `Montage.Button(variant: .outlined, …)` |
| `ContentBadgeUIView` | `ContentBadge(…)` |
| `InteractionUIView` | `Interaction` 모디파이어 |

스펙은 동일하므로 렌더 결과에 차이가 없습니다.

### 2.9 ModalNavigation 좌우 슬롯

`ModalNavigation`이 `TopNavigation`과 분리되면서 좌우에 넣는 방식이 ViewBuilder 슬롯에서 프리셋으로 바뀌었습니다. `leadingContent(_:)`와 `trailingContents(_:)`가 제거되고 `leading(_:)`·`trailings(_:)`가 그 자리를 대신합니다.

`TopNavigation.LeadingButton`·`TrailingIconButton`·`TrailingTextButton`을 `ModalNavigation`에 넣던 코드는 전부 컴파일 에러가 납니다.

```swift
// 3.x
ModalNavigation()
    .title("제목")
    .leadingContent {
        TopNavigation.LeadingButton(.back(action: { dismiss() }))
    }
    .trailingContents(
        { TopNavigation.TrailingIconButton(icon: .share, action: share) },
        { TopNavigation.TrailingIconButton(icon: .close, action: { dismiss() }) }
    )

// 4.0
ModalNavigation()
    .title("제목")
    .leading(.back(action: dismiss))
    .trailings(
        .icon(.share, action: share),
        .close(action: dismiss)
    )
```

프리셋 대응은 이렇습니다.

| 3.x | 4.0 |
|---|---|
| `TopNavigation.LeadingButton(.back(action:))` | `.leading(.back(action:))` |
| `TopNavigation.LeadingButton(.icon(_:action:))` | `.leading(.icon(_:action:))` |
| `TopNavigation.LeadingButton(.text(_:action:))` | `.leading(.text(_:action:))` |
| `TopNavigation.TrailingIconButton(icon: .close, …)` | `.close(action:)` |
| `TopNavigation.TrailingIconButton(icon:action:)` | `.icon(_:action:)` |
| `TopNavigation.TrailingTextButton(text:action:)` | `.text(_:action:)` |

**닫기 버튼은 배열 마지막에 둡니다.** 왼쪽부터 순서대로 배치하므로 `.close`가 앞에 오면 닫기 버튼이 왼쪽에 놓입니다.

프리셋에 없는 구성은 `slot(_:)`으로 엽니다.

```swift
ModalNavigation()
    .leading(.slot { Avatar(url: profileURL) })
```

`floating`에서 상단 이미지 위에 버튼이 묻히는 자리는 `iconButtonBackground()`로 원형 배경을 켭니다. 텍스트 버튼에는 적용되지 않습니다.

```swift
ModalNavigation()
    .variant(.floating)
    .leading(.back(action: dismiss))
    .iconButtonBackground()
```

`showPushBadge`와 `disabled`는 프리셋에서 빠졌습니다. 두 기능이 필요하면 `slot(_:)`으로 `IconButton`을 직접 넣으세요.

---

## 3. 대응이 없는 것

기계적 대응이 없어 **사용처가 직접 골라야 하는** 항목입니다. 비슷한 걸 임의로 넣으면 결과가 달라진 걸 모르고 넘어가게 됩니다.

### 3.1 RedOrange 토큰

`accentForegroundRedOrange`와 `accentBackgroundRedOrange`에 대응하는 4.0 토큰이 없습니다. 프리미티브 `redOrange*`는 그대로 남아 있습니다.

1:1 치환이 불가능하니 그 자리의 의도를 보고 직접 골라야 하고, **무엇을 고르든 색이 바뀝니다.**

원티드 앱은 이 토큰을 쓰던 세 곳이 모두 텍스트·아이콘 색이어서 `.foregroundNegativePrimary`로 옮겼고, 그 결과 `redOrange50/60`이 `red50/60`으로 바뀌었습니다. 배경색으로 쓰던 자리라면 `.surfaceNegativePrimary`나 프리미티브 `redOrange*` 직접 지정이 원래 값에 더 가깝습니다.

### 3.2 Spacing pt28 · pt36

4.0 Spacing 스케일에 `28`과 `36`이 없습니다. 새 스케일은 `0, 1, 2, 4, 6, 8, 10, 12, 14, 16, 20, 24, 32, 40, 48, 56, 64, 72, 80`입니다.

`.spacing(.pt28)` / `.spacing(.pt36)`을 쓰던 자리는 `spacing24`·`spacing32`·`spacing40` 중에서 골라야 하고, **레이아웃이 4pt씩 움직입니다.** 스케일을 벗어난 값이 꼭 필요하면 리터럴을 씁니다. 다만 리터럴이 여러 곳에 생긴다면 그 화면의 간격 설계를 다시 볼 신호입니다.

```bash
grep -rn "spacing(\.pt28\|spacing(\.pt36" --include="*.swift" .
```

### 3.3 SegmentedControl outlined variant

`Variant` 열거형과 `variant(_:)` 모디파이어가 통째로 제거됐습니다. `outlined`를 쓰던 자리는 `solid` 하나로 통합되고 **테두리형이 사라집니다.**

### 3.4 ListCell verticalAlign(.bottom)

`.top` / `.center`만 남았습니다. 하단 정렬이 필요하던 자리는 슬롯 구성을 다시 짜거나 `.top`으로 맞춰야 합니다.

### 3.5 TextArea 하단 리소스 프리셋

`Resource.textButton` · `.chip` · `.filterButton` · `.badge`가 제거됐습니다. `Resource.Leading.slot { }` / `Resource.Trailing.slot { }`으로 직접 그리거나, trailing이라면 새로 생긴 `.button` · `.contentBadge`가 의도에 맞는지 확인해주세요.

### 3.6 FallbackView 이미지 슬롯

3.x는 `image:`로 삽화를 넣을 수 있었지만 4.0 `FallbackView`에는 이미지 관련 API가 없습니다. 제목과 설명, 버튼 영역만 남았습니다.

삽화가 꼭 필요하면 `FallbackView`를 쓰지 않고 호출부에서 직접 조립해야 합니다. 그대로 두면 **빈 화면에서 삽화가 사라집니다.**

### 3.7 AvatarGroup variant

`AvatarGroup(_:variant:size:onTap:)`에서 `variant:`가 빠지고 `.person`으로 고정됐습니다. 3.x에서 `company`·`academy`로 회사·학원 로고를 묶어 보여주던 자리는 4.0에서 **모서리가 둥근 사각형이 아니라 원형으로 바뀝니다.**

컴파일 에러가 나므로 인자를 지우게 되는데, 그 자리의 렌더 결과가 달라진다는 걸 같이 확인해주세요.

### 3.8 TextField 트레일링 버튼 색

`TextField.TrailingButtonInfo(variant:title:disable:handler:)`에서 `variant: Button.Color`가 빠졌습니다. 4.0은 outlined 한 가지로 고정됩니다. `primary`로 강조하던 인증 버튼 등은 색이 바뀝니다.

### 3.9 그 밖의 제거된 API

| 제거됨 | 비고 |
|---|---|
| `ModalNavigation.Variant.extended` | 대응 없음 |
| `ModalNavigation.Variant.display` | 대응 없음. 제목이 별도 줄에 나오던 스타일이라 `.emphasized`·`.normal` 어느 쪽으로 옮겨도 제목 크기와 줄 구성이 달라집니다 |
| `ModalNavigation.Variant.floating(alternative:background:)` | 인자 없는 `.floating`만 남음 |
| `Select.shadowBackgroundColor(_:)` | 대응 없음 |
| `Skeleton.Length` (`_25`/`_50`/`_75`/`_100`) | 폭이 균일로 고정 |

---

## 4. 화면이 달라지는 것

**컴파일은 통과하지만 화면이 달라지는 항목입니다.** API가 그대로라 치환 작업이 끝난 뒤 화면을 봐야 드러납니다.

### 4.1 컴포넌트 스펙

#### Button

| 항목 | 3.x | 4.0 |
|---|---|---|
| radius | large 12 / medium 10 / small 8 | large **14** / medium **12** / small **10** / xsmall 8 |
| 높이 제약 | `.frame(height:)` 고정 | `.frame(minHeight:)` |
| 아이콘 크기 | large 24 / medium 24·22 / small 20·18 | large 22 / medium 22·20 / small 20·16 / xsmall 16 |
| 타이포 | 사이즈별 한 단계 위 | 사이즈별 한 단계 아래로 조정 |
| 아이콘 전용 크기 (large / medium / small / xsmall) | 48×50 / 38×40 / 32×32 / 28×30 | **48×48 / 40×40 / 32×32 / 28×28** (상하좌우 패딩이 같은 정사각형) |

**높이 제약이 고정에서 최소값으로 바뀐 게 파급이 가장 큽니다.** 3.x는 라벨이 길면 한 줄로 말줄임(`텍스트...`)했는데, 4.0은 **줄바꿈해서 버튼이 세로로 커집니다.** 긴 라벨을 쓰는 버튼이 있으면 주변 레이아웃이 밀립니다.

#### Chip · FilterButton

타이포가 사이즈별로 한 단계 내려가고 패딩이 조정되어 **칩이 전체적으로 작아집니다.**

| Chip size | 3.x 타이포 | 4.0 타이포 |
|---|---|---|
| `large` | `body2` | `label1` |
| `medium` | `label1` | `label2` |
| `small` | `label1` | `caption1` |
| `xsmall` | `caption1` | `caption2` |

FilterButton은 radius가 커지고 패딩이 줄어 더 둥글고 작아집니다.

#### Select

| 항목 | 3.x | 4.0 |
|---|---|---|
| min-height | - | 증가 (필드가 높아짐) |
| 테두리 색 | - | 옅어짐 |
| 세로 정렬 | 항상 `top` | `overflow`일 때만 `top`, 그 외 `center` |
| leading 아이콘 크기 | 22 | large **20** / medium **18** (영역은 24×24 그대로) |
| chevron | 누르면 하이라이트되는 `IconButton` | 아이콘. **누름 피드백이 없습니다** (탭은 필드 전체가 받음) |
| 선택 메뉴 시트 상단 여백 | - | **24** (목록이 시트 핸들에서 24 아래에서 시작) |

세로 정렬은 Dynamic Type을 키웠을 때만 눈에 띕니다. 3.x는 항상 `top` 정렬이라 텍스트 높이가 leading 아이콘·chevron(24pt)을 넘어서면 **아이콘만 위로 치우쳐** 보였습니다. 4.0은 여러 줄로 흐르는 `overflow` 상태에서만 `top`을 쓰고 한 줄일 때는 `center`로 맞춥니다. 선택 목록의 `ListCell`도 `verticalAlign(.center)`가 붙어 라디오·체크박스가 라벨 중앙에 옵니다.

#### ActionArea

| 항목 | 3.x | 4.0 |
|---|---|---|
| `extra` 슬롯 좌우 여백 | 20 | **24** |
| `extra` 슬롯 하단 여백 | 24 | **20** |
| `extra` 구분선 색 | `lineNeutral` (= `lineNeutralSecondary`) | `lineNeutralTertiary` (옅어짐) |
| 캡션 타이포 | `label2` | `label2` + `weight: .medium` (굵어짐) |
| 대체(`alternative`) 액션 버튼 | `outlined` / `primary` | `outlined` / **`assistive`** |
| `cancel` 메인 액션 버튼 | `outlined` / `assistive` | **`solid`** / `assistive` |

메인 버튼 행의 좌우 여백 20은 그대로입니다.

버튼 색상은 API가 그대로라 컴파일 에러가 나지 않습니다. 대체 액션은 라벨이 파란색에서 검정으로 바뀌어 주 액션과의 대비가 커지고, `cancel` variant의 메인 버튼은 테두리형에서 회색 채움으로 바뀝니다. 보조(`sub`) 액션은 변경이 없습니다.

#### TopNavigation · ModalNavigation

| 항목 | 3.x | 4.0 |
|---|---|---|
| 스크롤 배경 tint | `backgroundOpacity * 0.7` | `backgroundOpacity * 0.88` |
| 아이콘 버튼 press | 아이콘 뒤 회색 사각 레이어 | 아이콘 불투명도 22% |

콘텐츠를 스크롤해 내비게이션 배경이 나타나는 구간에서 **배경이 더 진해집니다.**

3.x는 아이콘 뒤에 회색 사각 레이어를 깔았는데, 내비게이션 바처럼 아이콘이 촘촘한 자리에서는 레이어가 버튼 밖으로 삐져나와 보였습니다. 4.0은 레이어 대신 아이콘 불투명도를 낮춰(`interactionEffect(.dim)`) 피드백합니다. leading(`back`·`icon`)과 trailing 아이콘 버튼에 모두 적용되며, 텍스트 버튼은 해당 없습니다.

아이콘 크기(24)와 버튼이 차지하는 자리는 `interactionOverflow()`로 3.x와 같게 유지됩니다. 내비게이션 바의 좌우 여백과 아이콘 간격은 달라지지 않습니다.

#### Avatar · AvatarGroup

company·academy variant의 cornerRadius가 전 사이즈에서 **+2** 됩니다.

| size | 3.x | 4.0 |
|---|---|---|
| `xsmall` | 6 | 8 |
| `small` | 8 | 10 |
| `medium` | 10 | 12 |
| `large` | 12 | 14 |
| `xlarge` | 14 | 16 |
| `custom(v)` | `ceil(v * 0.25 / 2) * 2` | `ceil(v * 0.25 / 2) * 2 + 2` |

이미지가 없을 때 그리는 플레이스홀더도 전용 일러스트에서 아이콘 글리프(`personFill` / `companyFill` / `graduationFill`)로 바뀌었습니다. 아이콘 자리는 `surfaceNeutralStrong` 면을 도려내고 `staticWhite` 28%(`opacity28`)를 배경 위에 바로 올립니다. 라이트에서는 아이콘이 흰색, 다크에서는 배경보다 약간 밝은 회색으로 보입니다. 푸시뱃지 inset도 사이즈별로 조정됐습니다.

#### 그 외

`Shadow` · `Typography` · `Opacity` · `Spacing` 정의와 `Toast` · `SnackBar` · `Popup` · `Popover` · `Tooltip` · `Thumbnail` · `Accordion` · `Category` · `ProgressTracker`도 값이 조정됐습니다.

#### Popup · BottomSheet · ModalNavigation

모달 전반의 모서리와 여백이 조정됐습니다. **API가 그대로라 빌드로는 드러나지 않습니다.**

| 항목 | 3.x | 4.0 |
|---|---|---|
| Popup radius | 12 | **24** |
| BottomSheet radius (위쪽) | 시스템 기본 (약 10) | **32** |
| 콘텐츠 좌우 여백 | 20 | **28** |
| 콘텐츠 상하 여백 | 20 (내비게이션 없을 때만 위쪽) | **0** (`contentPadding`으로 켜면 24) |
| `ModalNavigation` `.emphasized` 상하 | 20 | **24** (전체 화면 모달은 20) |
| `ModalNavigation` `.emphasized` 좌우 | 16 | **24** (전체 화면 모달은 20) |
| `ModalNavigation` `.normal` 상하 | 10 | **20** |
| `ModalNavigation` `.floating` 상하 | 위 4 / 아래 8 | **24** (전체 화면 모달은 20) |
| `ModalNavigation` `.floating` 좌우 | 16 | **24** (전체 화면 모달은 20) |
| `ModalNavigation` `.floating`이 차지하는 높이 | 내비게이션 높이만큼 | **0** (콘텐츠 위에 뜸) |
| `ActionArea` 좌우 (모달 안) | 20 | **24** |
| Popup의 `ActionArea` 아래 여백 | 40 (내부 20 + 팝업이 준 20) | **24** |

`ActionArea` 좌우 24는 `Popup`·`BottomSheet` 안에서만 적용됩니다. 화면에 직접 놓거나 `ScreenScaffold`에 넣은 `ActionArea`는 20 그대로입니다.

`.floating`은 이제 레이아웃 높이를 차지하지 않고 콘텐츠 위에 뜹니다. 콘텐츠가 모달 위쪽 끝에서 시작하므로 이미지를 모달 상단까지 채울 수 있지만, 3.x처럼 내비게이션 아래에서 시작한다고 가정한 콘텐츠는 윗부분이 버튼에 가려집니다.

**콘텐츠 상하 여백 기본값이 20에서 0으로 바뀐 게 파급이 가장 큽니다.** 내비게이션 없이 쓰던 모달은 콘텐츠가 모달 위쪽 모서리에 붙습니다. [Popup · BottomSheet 콘텐츠 여백](#popup--bottomsheet-콘텐츠-여백)의 `contentVerticalPadding` 지정을 참고해주세요.

### 4.2 전체 목록

**마이그레이션 후 이 목록의 화면을 눈으로 확인해주세요.**

| 대상 | 무엇이 달라지나 |
|---|---|
| **컬러 토큰** | `accentForegroundBlue`·`Green`·`Orange`는 라이트·다크 모두, 나머지 `accentForeground*`와 `materialDimmer`는 다크에서 색이 바뀝니다. [값이 함께 바뀌는 토큰](#값이-함께-바뀌는-토큰) 참고 |
| **RedOrange 토큰** | 대응 토큰이 없어 무엇으로 옮기든 **색이 바뀝니다.** 쓰던 자리를 전부 찾아 확인해주세요 |
| **Spacing pt28 · pt36** | 대응 값이 없어 24/32/40 중 하나를 골라야 하고 레이아웃이 4pt씩 움직입니다 |
| **Button** | 높이 제약이 고정에서 최소값으로 바뀌어 **긴 라벨이 말줄임 대신 줄바꿈**됩니다. 버튼이 세로로 커져 주변 레이아웃이 밀립니다. radius도 사이즈별로 +2. 아이콘 전용 버튼은 정사각형입니다. large 48×48, medium 40×40, xsmall 28×28 |
| **Chip · FilterButton** | 타이포가 한 단계 내려가고 패딩이 줄어 **작아집니다.** 가로로 나열되는 칩·필터 바의 줄바꿈 지점이 달라집니다 |
| **Select** | min-height가 올라가 **선택 필드가 높아집니다.** 테두리 색도 옅어집니다. Dynamic Type을 키웠을 때 leading 아이콘·chevron이 위로 치우치던 것이 중앙정렬로 정정됐습니다. 기본 선택 메뉴 시트는 콘텐츠 상단에 24 여백이 생겨 **시트가 최대 24 높아집니다** (최대 높이에 닿은 시트는 덜 늘거나 그대로) |
| **SegmentedControl** | `outlined` variant 제거. outlined를 쓰던 자리는 solid로 바뀝니다 |
| **Popup · BottomSheet** | 모서리가 각각 12→**24**, 시스템 기본→**32**로 둥글어집니다. 콘텐츠 좌우 여백 20→28, **상하 여백은 기본 0**이라 내비게이션 없이 쓰던 모달은 콘텐츠가 위쪽 모서리에 붙습니다 |
| **ModalNavigation** | `.display` 제거. `.emphasized` 여백이 상하 20→24·좌우 16→24, `.normal` 상하 10→20으로 커져 **내비게이션 바가 높아집니다**. leading과 제목 사이 간격 20→16, trailing 버튼 사이 간격도 16으로 통일. 좌우 버튼이 `IconButton`의 xlarge(컨테이너 36 / 아이콘 24)로 바뀌어 **아이콘이 커지고**, 누름 피드백이 배경 하이라이트에서 아이콘 흐려짐(`dim`)으로 바뀝니다. **`.floating`은 높이를 차지하지 않아 콘텐츠가 모달 위쪽 끝에서 시작하고**, 여백이 상하좌우 24로 바뀝니다 |
| **ActionArea** | 투명 배경이 **스크롤 하단 도달 신호에 묶입니다.** 신호를 올려주지 않는 컨테이너(`SwiftUI.ScrollView`·`List`·스크롤 없는 팝업)에서는 그라데이션과 불투명 배경이 그대로 남으므로 `scrollReachedEnd(true)`를 직접 넘겨야 합니다. 배경이 투명해지는 건 `extra` 슬롯이 비어 있을 때뿐입니다. `extra` 슬롯 좌우 여백 20→24·하단 24→20, 구분선 옅어짐, 캡션이 `medium` weight로 굵어짐. **대체 액션 버튼 라벨이 파란색에서 검정으로, `cancel` 메인 버튼이 테두리형에서 회색 채움으로 바뀝니다** |
| **AvatarGroup variant** | `variant:`가 `.person` 고정이라 company·academy로 묶던 그룹이 **둥근 사각형에서 원형으로** 바뀝니다 |
| **Avatar · AvatarGroup** | company·academy cornerRadius 전 사이즈 +2. 이미지 없을 때 플레이스홀더가 일러스트에서 아이콘 글리프로 교체. 비활성 시 `opacity43` 적용 |
| **FallbackView** | `image:` 슬롯이 없어져 **삽화가 사라집니다.** 상하 최소 여백 160 내장. 밖의 여백·고정 높이를 정리하지 않으면 이중 적용. 설명 타이포가 `body2` → `body2Reading`으로 행간이 늘어납니다 |
| **TextField 트레일링 버튼** | `variant:`가 없어져 outlined로 고정됩니다. `primary`로 강조하던 버튼의 색이 바뀝니다 |
| **입력 컴포넌트** | 라벨이 필드 위로, 에러가 필드 아래로, 카운터가 필드 아래 우측으로 나옵니다. 필드 높이와 폼 전체 높이가 달라집니다 |
| **TextArea 하단 리소스** | 리소스 간 간격 기본값이 고정 4에서 사이즈별(large 8 / medium 6)로 바뀝니다 |
| **글자수 카운터** | `Text("...")` 보간은 상한 1000 이상에서 천단위 구분자가 붙습니다(`5,000`). `Text(verbatim:)`을 쓰세요 |
| **비활성 상태** | 컴포넌트가 직접 낮추던 불투명도 대신 `isEnabled` 기반 색 토큰을 씁니다. 불투명도가 겹쳐 적용되지 않아 **덜 흐려 보입니다.** ListCell 슬롯에 넣은 커스텀 뷰(회사 로고 등)는 이제 흐려지지 않습니다. **상위 뷰의 `.disabled(true)`가 `Chip`·`FilterButton` 색까지 바꿉니다**(3.x는 터치만 막혔습니다) |
| **PushBadge** | 한 글자 뱃지가 `badgeSize` 정사각으로 고정됩니다. 확대 상한이 생겨 접근성 글자 크기에서 3.x보다 작게 나옵니다 |
| **PlayBadge** | 배경에 `coolNeutral40` 28% 틴트 추가, 재생 아이콘이 `staticWhite` 88%로. 밝은 썸네일에서도 뱃지가 묻히지 않습니다 |
| **TopNavigation · ModalNavigation** | 스크롤 시 배경이 더 진해집니다. **아이콘 버튼을 눌렀을 때 회색 사각 레이어 대신 아이콘이 옅어집니다** |
| **TopNavigation · ModalNavigation `.floating`** | 그라디언트 블러 배경이 항상 그려지던 것에서 **스크롤 오프셋이 0(스크롤이 최상단)일 때는 배경이 없고 스크롤하면 나타나도록** 바뀝니다. 스크롤 오프셋을 넘기지 않는 자리에서는 배경이 계속 보이지 않습니다 |
| **Toast · SnackBar** | 배경 불투명도 light 50% → 52%, dark 46% → 43% |
| **BottomSheet** | 배경 불투명도 80% → 88% |
| **TopNavigation · ModalNavigation** | 스크롤 배경 tint 농도가 `0.7` → `0.88`로 올라가 **스크롤 시 내비게이션 배경이 더 진해집니다** |
| **Typography `caption2`** | Dynamic Type 스케일 곡선이 `.caption2` → `.caption`. 기본 크기는 그대로고, 확대했을 때 `caption2`가 `caption1`보다 커지던 문제가 없어집니다 |
| **Thumbnail** | 비활성 시 `opacity43` 적용 |
| **Skeleton** | 텍스트 플레이스홀더 바 폭이 가변 → 균일 (로딩 중 한정) |
| **IconButton** | 글리프 동일, 터치 컨테이너만 확대 (약 6\~8pt 레이아웃 이동) |
| **IconButton `.background`** | alternative가 아닌 `background`의 배경이 흐림 위에 Static/White 35%(Plus lighter)와 Static/Black 5%를 쌓는 구조로 바뀌어 **어두운 배경에서도 원이 밝게 보입니다.** 아이콘은 `coolNeutral50` 74% → **61%**에 Plus darker 합성 |
| **Tab · Category 아이콘 버튼** | medium의 아이콘이 22 → 20. 22에 해당하는 IconButton 사이즈가 없어 `.large`(20)를 씁니다. 다른 사이즈와 차지하는 자리·간격은 3.x와 같습니다 |
| **Card 오버레이 버튼** | `overlay(caption:buttonIcon:…)`의 버튼을 눌렀을 때 나오던 배경 하이라이트가 없어집니다. 아이콘 크기(20)와 차지하는 자리는 3.x와 같습니다 |
| **TextField Clear 버튼 · positive 체크 아이콘** | 아이콘이 22에서 사이즈별 large 20 / medium 18로 바뀌고, 놓이는 자리는 large 24 / medium 20입니다. Clear 버튼의 터치 영역은 32 / 28 |
| **Category `normal` 선택 칩** | 선택 배경이 `inverseBackground`에서 `foregroundNeutralStrong`으로 바뀌어 라이트 모드에서 조금 더 진한 검정이 됩니다. 다크 모드는 같습니다 |

---

## 추가된 API

**마이그레이션에 필요 없습니다.** 4.0에서 새로 쓸 수 있게 된 것들이라 참고용으로만 적어둡니다. 자세한 사용법은 [DocC 문서](./documentation)와 Blueprint 샘플 앱에 있습니다.

### 신규 컴포넌트

#### ScreenScaffold

`TopNavigation` + 본문 + `ActionArea`를 한 화면으로 조립합니다. 화면마다 손으로 맞추던 스크롤 오프셋 전달과 하단 여백 계산을 대신합니다. 제거된 `View.topNavigation(...)`의 대체 수단이기도 해서 마이그레이션 중에도 등장합니다([2.4](#24-viewtopnavigation-제거)).

```swift
ScreenScaffold(
    navigation: { TopNavigation(title: "설정") },
    actionArea: { ActionArea(variant: .neutral(main: .init(text: "저장", action: save))) }
) {
    content
}
.backgroundColor(.semantic(.backgroundNeutralPrimary))
```

#### SearchField

검색어 입력 컴포넌트입니다. 왼쪽 검색 아이콘과 입력 영역으로 구성되고, 입력값이 있으면 오른쪽에 지우기 버튼이 나타납니다. 크기 체계는 `TextField`와 같습니다. `TopNavigation`의 검색 모드도 이 컴포넌트를 씁니다.

```swift
SearchField(text: $keyword)
    .placeholder("검색어를 입력해 주세요.")
    .onSubmit { search(keyword) }

// 테두리형, medium
SearchField(text: $keyword)
    .variant(.outlined)
    .size(.medium)
```

#### FormControl · FormControlGroup

`FormControl`은 입력 컴포넌트의 라벨·메시지·accessory를 배치합니다. 컴포넌트에 모디파이어를 직접 붙이면 내부에서 알아서 감싸므로 직접 쓸 일은 많지 않습니다([2.1](#21-입력-컴포넌트의-라벨메시지카운터)).

`FormControlGroup`은 라벨을 왼쪽에 두는 입력을 여러 개 쌓을 때 라벨 열 폭을 가장 긴 라벨에 맞춥니다. 호출부에 고정 폭을 박지 않아도 되고, Dynamic Type이나 다국어로 라벨 길이가 바뀌어도 알아서 다시 맞춥니다.

```swift
FormControlGroup {
    TextField(text: $name)
        .labelPlacement(.leading)
        .label("이름")

    TextField(text: $email)
        .labelPlacement(.leading)
        .label("이메일 주소")
}
// 라벨 열이 "이메일 주소" 폭으로 통일되고 두 입력의 시작 위치가 맞는다
```

### 신규 토큰 그룹

`Radius` · `Dimension` · `Primitive` · `MaterialBackground`. 각각 `CGFloat` 확장으로 노출되고 `allValues` · `min` · `max`를 제공합니다.

시맨틱 토큰도 새로 생긴 게 있습니다: `lineBrandFocus`, `lineNegativeFocus`, `surfaceBrandSubtle`, `surfaceNegativeStrong`, `foregroundAccent*`, `lineAccent*`, `surfaceAccent*`(반투명 8%).

### 컴포넌트별 추가

| 컴포넌트 | 추가된 것 |
|---|---|
| `Button` | 사이즈 `xsmall`, color `negative` |
| `TextButton` | `fillWidth(_:)` |
| `IconButton` | `interactionEffect(_:)`, `interactionColor(_:)`, `interactionOverflow(_:)` |
| `ActionArea` | `caption(_:icon:)`의 아이콘 슬롯(16pt), `scrollReachedEnd(_:)`, `backgroundColor(_:)` |
| `TopNavigation` | `backgroundColor(_:)` |
| `ModalNavigation` | variant `search`, `searchField(placeholder:searchTerm:focused:onSubmit:onTextChange:onFocusChange:)` |
| `Chip` | `borderColor(_:)` |
| `Category` | `itemDisabled(_:)` |
| `PushBadge` | `outlineBorder(_:color:)` |
| `ListCell` | `verticalPadding(.custom(_:))`, 슬롯 모디파이어 4개(`leadingResources(_:)` · `labelTrailingResources(_:)` · `trailingResources(_:)` · `extraResources(_:)`) |
| `Select` | `size(.large/.medium)` |
| `TextField` · `TextArea` | `autocorrectionDisabled(_:)`, `onTextChange(_:)`, `size(_:)` |
| `Shadow` | `shadow(_:) -> some ShapeStyle` |
| `UIColor` | Montage 토큰 확장 |

---

## 체크리스트

### 치환

- [ ] 컬러 시맨틱 토큰 치환 후 `grep -rn "\.label\(Normal\|Alternative\|Assistive\|Strong\|Neutral\|Disable\)\b"`로 남은 곳 확인
- [ ] `spacing(.pt` · `opacity(.p` 남은 곳 확인
- [ ] `grep -rn "spacing(\.pt28\|spacing(\.pt36"` - 대응 없는 값
- [ ] `.disable(` 남은 곳 확인 (`.disabled(`가 맞습니다)
- [ ] `grep -rn "normal(size: \.custom("` - `interactionOverflow()`를 끈 곳에 3.x 아이콘 크기를 그대로 옮겼다면 컨테이너 값으로 바꿨는지. 켠 곳은 숫자가 아이콘 크기라 3.x 값 그대로 둡니다
- [ ] `Chip`·`FilterButton`의 `.disabled()` 뒤에 컴포넌트 전용 모디파이어를 체이닝한 자리가 없는지
- [ ] `grep -rn "FilterButton.State" --include="*.swift"`, `grep -rn "FilterButton(" -A6 --include="*.swift" | grep "state:"` - `FilterButton`의 `state:`를 `.expanded(_:)`로 옮겼는지
- [ ] `.topNavigation(` 남은 곳 확인
- [ ] `grep -rn "ignoresEdgeInsets"` - `contentPadding`으로 옮겼는지
- [ ] `grep -rn "ModalNavigation" -A3 | grep "\.display"` - 대응 없는 variant
- [ ] `grep -rn "leadingContent\|trailingContents" --include="*.swift"` 중 `ModalNavigation`에 건 것 - `leading(_:)`·`trailings(_:)`로 옮겼는지
- [ ] `Select` 체이닝의 `.negative(` - `.status(.negative)`로 옮겼는지. `.negative()`처럼 인자 없이 쓴 자리도 포함
- [ ] `grep -rn "Select.LeadingContent\|\.leadingContent(" --include="*.swift"` 중 `Select`에 건 것 - `leading(_:)`으로, `.custom`은 `.slot`으로 옮겼는지
- [ ] `trailings(_:)`에서 `.close`가 배열 마지막인지 - 앞에 두면 닫기 버튼이 왼쪽에 붙습니다
- [ ] `accentForegroundRedOrange` · `accentBackgroundRedOrange` 사용처 전수 확인
- [ ] `FallbackView(image:` · `AvatarGroup(` 의 `variant:` · `TrailingButtonInfo(variant:` 사용처 확인

### 구조

- [ ] 3.x의 `heading`·`requiredBadge`·`description`을 `label`·`message`로 옮겼는지
- [ ] 글자수 카운터가 `Text(verbatim:)`인지 - 상한 1000 이상 자리 우선
- [ ] `FallbackView` 사용처의 외부 `padding(.vertical,)` · `frame(height:)` 제거
- [ ] `.actionArea {}` · `ScreenScaffold` 슬롯 안에 `if`문이 없는지
- [ ] Chip 슬롯 아이콘의 크기·색을 사용처에서 지정했는지
- [ ] `transparentBackground`를 `.manual`로 쓰던 자리에 `scrollReachedEnd(_:)`를 넘겼는지

### 화면 확인

- [ ] `accentForeground{Blue,Green,Orange}`를 쓰던 화면의 색 (라이트·다크 둘 다)
- [ ] 나머지 `accentForeground*` · `materialDimmer` 다크 모드
- [ ] 긴 라벨을 쓰는 버튼이 줄바꿈되면서 높아진 만큼 주변 레이아웃이 밀려도 괜찮은지
- [ ] 스크롤 컨테이너가 없는 팝업·시트의 ActionArea 배경
- [ ] `alternative` 액션과 `.cancel` variant를 쓰는 ActionArea의 버튼 색
- [ ] 내비게이션 없이 쓰던 팝업·바텀 시트 - 콘텐츠가 위쪽 모서리에 붙지 않는지
- [ ] `ModalNavigation`을 `.floating`으로 쓰는 팝업·바텀 시트 - 콘텐츠 윗부분이 버튼에 가려지지 않는지
- [ ] `.floating` `TopNavigation`·`ModalNavigation` - 스크롤 오프셋이 0일 때 배경 없이도 버튼이 보이는지, 스크롤하면 배경이 나타나는지
- [ ] 모서리가 둥글어진 만큼 모달 네 귀퉁이에 닿는 콘텐츠(이미지·전체폭 리스트)가 잘리지 않는지
- [ ] 이미지 없는 Avatar의 플레이스홀더
- [ ] IconButton을 직접 쓰던 화면의 아이콘 간격 - 컨테이너가 커진 만큼 벌어졌다면 `interactionOverflow()`
- [ ] `grep -rn "variant: .background("` - 다크 모드와 어두운 이미지 위에서 원형 배경과 아이콘 대비
- [ ] 삽화를 쓰던 `FallbackView` 화면과 company·academy `AvatarGroup`
- [ ] `Category` `normal` 선택 칩의 배경색 (라이트 모드)
- [ ] [4. 화면이 달라지는 것](#4-화면이-달라지는-것) 목록의 화면을 실기기/시뮬레이터에서 확인

스펙 변경은 Blueprint를 두 버전으로 빌드해 대조하는 게 가장 빠릅니다. `UDID`에는 `xcrun simctl list devices`로 확인한 값을 넣습니다.

```bash
UDID=... # xcrun simctl list devices

# 올라오기 전 버전
git worktree add --detach ../baseline v3.15.2
xcodebuild -workspace ../baseline/Montage.xcworkspace -scheme Blueprint \
  -configuration Debug -destination "id=$UDID" \
  -derivedDataPath /tmp/dd-before build

# 올라갈 버전
xcodebuild -workspace Montage.xcworkspace -scheme Blueprint \
  -configuration Debug -destination "id=$UDID" \
  -derivedDataPath /tmp/dd-after build
```

두 빌드를 같은 시뮬레이터에 번갈아 설치해 [4. 화면이 달라지는 것](#4-화면이-달라지는-것) 목록의 컴포넌트를 나란히 놓고 봅니다. 목록에 없는데 달라 보이는 게 있으면 문서가 빠뜨린 것이니 알려주세요.

---

## 3.0

3.0 이전 버전에서 올라오는 경우는 [릴리즈 노트](https://github.com/wanteddev/montage-ios/releases)를 참고해주세요.

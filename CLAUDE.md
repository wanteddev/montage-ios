# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Montage는 Wanted Lab의 iOS 디자인 시스템으로, SwiftUI 기반의 SPM(Swift Package Manager) 패키지이다. iOS 16.0+을 지원하며 Swift 5로 작성되어 있다. 상위 프로젝트(Wanted iOS 앱)의 Views 프레임워크에서 의존성으로 사용된다.

## Build & Development Commands

```bash
# Xcode workspace 열기
open Montage.xcworkspace

# 문서 생성 미리보기 (DocC -> Markdown -> 라이선스 -> MCP 데이터, 현재 선택된 Xcode 사용)
make generate

# DocC 문서만 생성
make docc

# 로컬 문서 서버 실행 (make docc 이후)
make server
```

## Architecture

### Source Structure

```
Sources/
  Montage/
    1 Components/       # UI 컴포넌트 (번호 접두사로 카테고리 정렬)
      2 Actions/        # Button, IconButton, TextButton, FilterButton 등
      3 Selection And Input/  # Checkbox, Radio, Select, TextField, TextArea, Switch 등
      4 Contents/       # Avatar, Card, ListCell, Thumbnail, Typography 등
      5 Loading/        # Loading, Skeleton, ProgressIndicator 등
      6 Navigations/    # Tab, TopNavigation, SegmentedControl 등
      7 Feedback/       # Toast, SnackBar, Tooltip 등
      8 Presentation/   # BottomSheet, Popup, Popover 등
      9 Utilities/      # Color, Icon, Spacing, Shadow, Opacity 등
    2 Utilities/        # 확장(Extension), 모디파이어(Modifiers), 프로토콜(Protocols)
    Asset/              # Color.xcassets, Icon.xcassets, Image.xcassets, Lottie
  Blueprint/            # 컴포넌트 쇼케이스 샘플 앱 (Xcode 프로젝트)
```

### Dependencies

- **Pretendard** (pretendard-ios): 폰트
- **Lottie** (lottie-ios 4.5.0): 애니메이션
- **SDWebImageSwiftUI** (3.0.0+): 원격 이미지 로딩
- **swift-docc-plugin**: 문서 생성용 (런타임 의존성 아님)

## Code Conventions

### 파일명 = 타입명

파일명(`.swift` 제거)이 DocC 문서의 컴포넌트 제목으로 사용된다. 파일 내 주요 `public struct`/`enum` 이름과 파일명을 반드시 일치시켜야 한다. 예: `Button.swift` -> `public struct Button`.

### public 키워드 필수

`docc_to_md.js` 스크립트가 `public` 키워드를 정규식으로 파싱하여 문서화한다. `public`이 없으면 문서에 나타나지 않는다.

### 관련 타입은 같은 파일에

메인 컴포넌트와 관련된 extension, protocol 등은 같은 파일에 정의한다. Public View struct는 Inner Type으로 정의하지 않는다.

### 슬롯 프리셋은 `컴포넌트.Resource.슬롯명`

컴포넌트가 슬롯(leading, trailing 등)에 넣을 요소의 프리셋을 제공할 때는 `Resource`를 네임스페이스로 두고 슬롯별 enum을 정의한다.

```swift
extension ListCell {
    public enum Resource {
        public enum Leading {
            case icon(_ icon: Icon, tintColor: SwiftUI.Color = ...)
            case slotView(() -> AnyView)

            public static func slot<V: View>(@ViewBuilder _ content: @escaping () -> V) -> Leading {
                .slotView { AnyView(content()) }
            }
        }

        public enum Trailing { /* ... */ }
    }
}
```

규칙:

- 슬롯 제약은 타입 분리로 컴파일 단계에서 막는다. 런타임 필터로 걸러내면 잘못 넘긴 요소가 아무 신호 없이 사라져 알아챌 수 없다.
- 슬롯 enum 이름은 슬롯 이름을 그대로 쓴다(`Leading`, `Trailing`, `LabelTrailing`, `Extra`). `Info` 같은 접미사는 붙이지 않는다.
- 프리셋에 없는 구성은 `slot(_:)` 하나로만 연다. `case slotView(() -> AnyView)`를 두고 `@ViewBuilder` 팩토리로 감싸 사용처가 `AnyView`를 직접 만들지 않게 한다.
- 렌더링은 `extension 컴포넌트.Resource.슬롯명`의 `view`(크기 등 컨텍스트가 필요하면 `view(size:)`)에 두고, 슬롯이 공유하는 렌더링은 `extension 컴포넌트.Resource`의 `fileprivate static` 헬퍼로 뽑는다.

모디파이어 형태와 개수 제한은 컴포넌트 사정에 맞춘다. `TextArea`는 좁은 입력 필드 안이라 `bottomResources(leading:trailing:)` 하나로 받고 슬롯당 3개로 제한하며, `ListCell`은 슬롯 4개가 셀 안 서로 다른 위치에 있어 슬롯별 모디파이어를 따로 둔다.

적용 컴포넌트: `TextArea`, `TopNavigation`, `ListCell`.

### docstring 마크다운 서식 (틸드 이스케이프 필수)

DocC는 docstring을 Markdown으로 파싱하며 **단일 `~`도 취소선으로 해석**한다. `~`를 숫자 범위 구분자로 쓰면(예: `65~90%`) 한 문단의 두 `~`가 짝지어져 텍스트가 취소선 처리되어 문서가 깨진다. **범위 표기의 `~`는 반드시 `\~`로 이스케이프**한다(예: `65\~90%, 40\~55%`). 볼드·이탤릭·심볼 링크는 그대로 보존되므로 의도적으로 사용해도 된다. 상세는 [DOCUMENTATION_GUIDELINES.ko.md](./DOCUMENTATION_GUIDELINES.ko.md) §9 참고. (`make` 실행 시 취소선이 감지되면 변환기가 경고를 출력한다.)

## Documentation Workflow

`documentation/`, `packages/montage-mcp/data/`, `THIRD_PARTY_LICENSES.md`는 CI가 빌드머신 Xcode로 생성해 커밋한다. 로컬에서 `make`를 돌려 커밋할 필요는 없다(미리보기 용도로만 사용).

- `verify-docs`: PR 코드로 문서를 생성해 patch를 artifact로 올린다(읽기 권한만).
- `apply-docs`: 같은 레포 브랜치 PR이면 patch를 검증한 뒤 PR 브랜치에 `docs: 문서 업데이트` 커밋을 추가한다.
- `sync-docs`: 머지 후 문서가 최신이 아니면(포크 PR 등) `docs/sync-<브랜치>` 문서 업데이트 PR을 만든다.

Xcode 버전에 따라 생성 결과가 달라지므로 로컬 `make` 결과를 커밋하면 봇이 빌드머신 기준으로 다시 덮어쓸 수 있다.

## Blueprint TestFlight (PR)

`blueprint-testflight`는 `Sources/Montage/`·`Sources/Blueprint/`·`Package.*`가 바뀐 같은 레포 브랜치 PR에서 Blueprint를 TestFlight에 올리고, 버전(빌드)을 PR 댓글 하나에 갱신한다.

- 버전은 PR milestone이다. milestone이 없으면 실패하고, 지정하면 다시 돈다.
- 이후 push는 그 구간에 위 경로 변경이 있을 때만 다시 빌드한다(문서 봇 커밋은 건너뜀).
- 빌드가 필요 없는 PR에는 `Skip Testflight` 라벨을 단다. 라벨을 떼면 그 시점 head로 빌드한다.
- 버전·빌드넘버는 빌드 설정 override로만 넣는다. pbxproj의 두 값은 로컬 빌드용이며 커밋하지 않는다.

## Commit Convention

[Conventional Commits](https://www.conventionalcommits.org/) 사용: `<type>(<scope>): <description>`

타입: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`

커밋 메시지 요약(`<description>`)은 **한국어로 작성**한다(코드 용어·식별자는 영어 허용).

## Versioning

[시맨틱 버저닝(SemVer)](https://semver.org/) 준수. 버전은 `public` API가 어떻게 바뀌었는지로 정한다.

| 버전 | 들어가는 변경 |
|---|---|
| 메이저 | Breaking change |
| 마이너 | 하위 호환되는 `public` API 추가, `@available(*, deprecated)` 처리 |
| 패치 | `public` API가 그대로인 변경. 버그 수정과 화면이 달라지는 변경이 여기에 든다 |

한 릴리즈에 여러 종류가 섞이면 가장 높은 쪽을 따른다. 화면이 달라지는 변경도 `public` API 추가와 함께 나가면 마이너다.

Breaking change는 메이저 업데이트 시에만 반영한다. 메이저 업데이트 기간이 아닌 경우 `@available(*, deprecated)` 처리 후 메이저 업데이트 때 제거한다.

### Breaking change 판정

다음 중 하나에 해당하면 breaking change다. 사용처의 컴파일이 깨지는 변경이다.

- `public` 선언의 제거·이름 변경·시그니처 변경(파라미터 추가·삭제, 인자 라벨 변경, 반환 타입 변경)
- `@available(*, deprecated)` 선언 제거
- `enum` case 제거, 컴포넌트 옵션(variant·size 등) 제거

### 화면이 달라지는 변경 판정

API는 그대로인데 렌더 결과나 동작이 달라지는 변경이다. radius·타이포·패딩·아이콘 크기·색 토큰 값 조정, 기본값 변경, 인터랙션 변화가 해당한다. 컴파일 에러가 나지 않아 사용처가 가장 놓치기 쉬운 유형이다.

`public` API가 그대로이므로 패치에 넣는다. 대신 마이그레이션 가이드에 반드시 기록한다.

다만 전역 토큰 값 조정처럼 **앱 전체 화면이 한꺼번에 달라지는 변경은 메이저에서만** 반영한다. SemVer에서 나온 규칙이 아니라 Montage가 따로 정한 반영 시점이다. 사용처는 SPM `upToNextMajor`로 마이너와 패치를 자동으로 따라 올라가므로, 범위가 넓으면 확인할 틈 없이 화면이 바뀐다.

### 마이그레이션 가이드 갱신 (필수)

Breaking change나 화면이 달라지는 변경이 들어가는 PR은 마이그레이션 가이드를 **같은 PR에서** 함께 갱신한다. 나중에 몰아서 쓰면 무엇이 왜 바뀌었는지가 남지 않는다. 화면이 달라지는 변경은 릴리즈 노트에도 따로 적는다.

가이드는 영문 [MIGRATION.md](./MIGRATION.md)와 한국어 [MIGRATION.ko.md](./MIGRATION.ko.md) 두 벌이고 **둘 다 갱신한다.** 한쪽만 고치면 두 문서가 조용히 어긋난다.

Breaking change는 대상 메이저 버전 절(`## X.0`)에, 화면이 달라지는 변경은 그 버전이 속한 마이너 버전 절(`## X.Y`)에 항목을 추가하고 다음 세 가지를 채운다. 패치에 들어가는 항목은 `X.Y.Z부터`처럼 바뀐 버전을 함께 적는다.

| 항목 | 내용 |
|---|---|
| 성격 | `기계적 치환` / `구조 재작성` / `화면 확인` 중 하나 |
| 구 → 신 대응 | before/after 코드 블록. 토큰·이름 치환이면 표 |
| 시각 변화 | 렌더 결과가 달라지면 `시각 결과가 달라지는 변경` 절에 한 줄 추가하고 무엇이 어떻게 달라지는지 쓴다 |

`체크리스트` 절에는 사용처가 잔존 코드를 찾을 수 있는 `grep` 패턴이나 눈으로 확인할 화면을 추가한다.

위 `시각 결과가 달라지는 변경`·`체크리스트` 절은 메이저 절(`## X.0`) 안에 있다. 마이너 절(`## X.Y`)은 그 절들에 넣지 않고 항목 안에 바뀐 내용 표와 확인할 화면(`grep` 패턴 포함)을 함께 적는다. 메이저 절에 넣으면 그 메이저로 올리는 사용처의 목록처럼 읽힌다.

대응 수단이 없어 사용처가 직접 골라야 하는 경우는 **대응 없음**으로 명시한다. 비슷한 걸 임의로 적어두면 사용처가 결과가 달라진 걸 모르고 넘어간다.

### Code Connect 템플릿 동기화

`public` 시그니처를 바꾸거나 deprecated 처리하면 `figma/swiftui`를 타입·메서드 이름으로 grep해(예: `grep -rn "Montage.Button\b" figma/swiftui`) 대응 템플릿을 같은 PR에서 고친다. 템플릿은 SwiftPM 빌드 대상이 아니라 빠뜨려도 컴파일 에러가 나지 않고, Figma Dev Mode 스니펫만 실제 API와 조용히 어긋난다. 고친 뒤 `figma/`에서 `npm ci && npm run typecheck && npm run parse`로 확인한다. 게시는 [figma/README.md](./figma/README.md)를 따른다.

## Git Workflow

- 브랜치: `main`에서 분기하여 `main`으로 PR, 두 개 이상의 버전을 한 번에 작업할 때는 `release/x.x.x`에서 분기하여 `release/x.x.x`로 PR
- 문서 생성물은 CI가 PR에 자동으로 커밋한다
- GitHub Actions 워크플로우 yml 파일 수정 PR은 거부될 수 있음
- `.coderabbit.yaml`을 수정했으면 푸시 후 `/idw:coderabbit-board`를 실행해 챕터 CodeRabbit 설정 현황 페이지를 갱신한다 (원티드 사내 `ios-dev-workflow` 플러그인 필요. 외부 기여자는 건너뛴다)

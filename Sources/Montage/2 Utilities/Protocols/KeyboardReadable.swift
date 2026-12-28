//
//  KeyboardReadable.swift
//  Views
//
//  Created by 김삼열 on 2/19/25.
//  Copyright © 2025 WantedLab Inc. All rights reserved.
//

import Combine
import UIKit

/// Publisher to read keyboard changes.
protocol KeyboardReadable {
    var keyboardPublisher: AnyPublisher<Bool, Never> { get }
}

extension KeyboardReadable {
    var keyboardPublisher: AnyPublisher<Bool, Never> {
        Publishers.Merge(
            NotificationCenter.default
                .publisher(for: UIResponder.keyboardWillShowNotification)
                .map { notification in
                    // 화면을 돌리면 키보드가 없어도 높이가 0인 프레임으로 이 알림이 온다.
                    let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
                    return (frame?.height ?? 0) > 0
                },

            NotificationCenter.default
                .publisher(for: UIResponder.keyboardWillHideNotification)
                .map { _ in false }
        )
        .eraseToAnyPublisher()
    }
}

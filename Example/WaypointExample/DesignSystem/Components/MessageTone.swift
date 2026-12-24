//
//  MessageTone.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// What a message is about, which gives its banner or chip a color and an icon. A call a fallback
// recovered is `warning`, never `error`, because the call worked.
package nonisolated enum MessageTone {
    case info
    case success
    case warning
    case error

    package var tint: ColorToken {
        switch self {
        case .info:
            return Palette.brand
        case .success:
            return Palette.success
        case .warning:
            return Palette.warning
        case .error:
            return Palette.error
        }
    }

    package var subtleTint: ColorToken {
        switch self {
        case .info:
            return Palette.brandSubtle
        case .success:
            return Palette.successSubtle
        case .warning:
            return Palette.warningSubtle
        case .error:
            return Palette.errorSubtle
        }
    }

    package var symbolName: String {
        switch self {
        case .info:
            return "info.circle.fill"
        case .success:
            return "checkmark.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        case .error:
            return "exclamationmark.circle.fill"
        }
    }
}

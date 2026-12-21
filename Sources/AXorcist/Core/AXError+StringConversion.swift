// AXError+StringConversion.swift - String conversion for AXError

import ApplicationServices

extension AXError {
    var stringValue: String {
        switch self {
        case .success:
            "success"
        case .failure:
            "failure"
        case .apiDisabled:
            "apiDisabled"
        case .invalidUIElement:
            "invalidUIElement"
        case .invalidUIElementObserver:
            "invalidUIElementObserver"
        case .cannotComplete:
            "cannotComplete"
        case .attributeUnsupported:
            "attributeUnsupported"
        case .actionUnsupported:
            "actionUnsupported"
        case .notificationUnsupported:
            "notificationUnsupported"
        case .notImplemented:
            "notImplemented"
        case .notificationAlreadyRegistered:
            "notificationAlreadyRegistered"
        case .notificationNotRegistered:
            "notificationNotRegistered"
        case .noValue:
            "noValue"
        case .parameterizedAttributeUnsupported:
            "parameterizedAttributeUnsupported"
        case .illegalArgument:
            "illegalArgument"
        case .notEnoughPrecision:
            "notEnoughPrecision"
        @unknown default:
            "unknownError (\(self.rawValue))"
        }
    }
}

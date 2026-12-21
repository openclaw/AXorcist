//
//  AXError+Extensions.swift
//  AXorcist
//
//  Extends AXError with helpful utilities
//

import ApplicationServices
import Foundation

/// Create a custom error type that wraps AXError
public nonisolated struct AccessibilitySystemError: Error, LocalizedError {
    public let axError: AXError

    public init(_ axError: AXError) {
        self.axError = axError
    }

    public var errorDescription: String? {
        switch self.axError {
        case .success:
            "No error (success)"
        case .apiDisabled:
            "Accessibility API is disabled"
        case .invalidUIElement:
            "Invalid UI element"
        case .attributeUnsupported:
            "Attribute is not supported"
        case .parameterizedAttributeUnsupported:
            "Parameterized attribute is not supported"
        case .actionUnsupported:
            "Action is not supported"
        case .noValue:
            "No value available"
        case .cannotComplete:
            "Cannot complete operation"
        case .notImplemented:
            "Not implemented"
        case .notificationUnsupported:
            "Notification is not supported"
        case .notificationAlreadyRegistered:
            "Notification is already registered"
        case .notificationNotRegistered:
            "Notification is not registered"
        case .invalidUIElementObserver:
            "Invalid UI element observer"
        case .notEnoughPrecision:
            "Not enough precision"
        case .illegalArgument:
            "Illegal argument"
        case .failure:
            "Operation failed"
        @unknown default:
            "Unknown AXError: \(self.axError.rawValue)"
        }
    }
}

extension AXError {
    /// Throws if the AXError is not .success
    @usableFromInline func throwIfError() throws {
        if self != .success {
            throw AccessibilitySystemError(self)
        }
    }

    /// Converts AXError to AccessibilityError with appropriate context
    func toAccessibilityError(context: String? = nil) -> AccessibilityError {
        switch self {
        case .success:
            .genericError("Unexpected success in error context")
        case .apiDisabled:
            .apiDisabled
        case .invalidUIElement:
            .invalidElement
        case .attributeUnsupported:
            .attributeUnsupported(attribute: context ?? "Unknown attribute", elementDescription: nil)
        case .actionUnsupported:
            .actionUnsupported(action: context ?? "Unknown action", elementDescription: nil)
        case .noValue:
            .attributeNotReadable(attribute: context ?? "Attribute has no value", elementDescription: nil)
        case .cannotComplete:
            .genericError(context ?? "Cannot complete operation")
        default:
            .unknownAXError(self)
        }
    }

    /// Provides a localized description for AXError
    public nonisolated var localizedDescription: String {
        AccessibilitySystemError(self).errorDescription ?? "Unknown AXError: \(self.rawValue)"
    }

    var actionResponseCode: AXErrorCode {
        switch self {
        case .apiDisabled:
            .permissionDenied
        case .invalidUIElement:
            .elementNotFound
        case .actionUnsupported:
            .actionNotSupported
        case .illegalArgument:
            .invalidParameter
        default:
            .actionFailed
        }
    }

    var valueResponseCode: AXErrorCode {
        switch self {
        case .apiDisabled:
            .permissionDenied
        case .invalidUIElement:
            .elementNotFound
        case .attributeUnsupported:
            .attributeNotFound
        case .illegalArgument:
            .invalidParameter
        default:
            .actionFailed
        }
    }
}

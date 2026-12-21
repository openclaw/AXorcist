# `AXorcist`

Query and control macOS user interfaces through the Accessibility APIs.

## Overview

First, ensure your app has accessibility permissions:

```swift
import AXorcist

let hasPermissions = await AXPermissionHelpers.requestPermissions()
if hasPermissions {
    let axorcist = AXorcist.shared
    // Begin accessibility operations
}
```

## Topics

### Essentials

- `AXorcist`
- `AXPermissionHelpers`
- `AXCommandEnvelope`
- `AXResponse`

### Commands

- `AXCommand`
- `QueryCommand`
- `PerformActionCommand`
- `GetAttributesCommand`

### Elements

- `Element`
- `Locator`
- `Criterion`

### Utilities

- `GlobalAXLogger`
- `AXLogEntry`

### Error Handling

- `AccessibilityError`
- `AXError`

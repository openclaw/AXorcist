# Changelog

All notable changes to AXorcist will be documented in this file.

## [Unreleased]

### Changed
- Wait seven days before Dependabot proposes routine Swift and GitHub Actions dependency updates.

## [0.2.7] - 2026-12-22

**Highlights:** `axorc` now rejects blank options and invalid selectors before they can target an unintended file or application.

### Fixed
- Reject blank command-line values and invalid JSON selectors before reading files or accessing applications, including inside batches.
- Show help successfully for `axorc help --help`.

## [0.2.6] - 2026-12-21

**Highlights:** Ping replies now identify JSON input correctly for both `--json VALUE` and `--json=VALUE`.

### Fixed
- Identify `--json` input correctly in ping responses instead of reporting stdin.

### Changed
- Update SwiftFormat to 0.64.8 and CodeQL Action to 4.39.7.

## [0.2.5] - 2026-12-12

**Highlights:** Decode Carbon menu shortcut modifiers correctly and search the documented three edges when a path omits its depth.

### Fixed
- Search the documented three edges when path depth is omitted, preserving existing shallow locator matches and child-first/current-element fallback behavior for JSON paths. Thanks @SebTardif.
- Decode Carbon menu shortcut modifiers, including implicit Command, without rendering shortcuts for empty command characters. Thanks @SebTardif.

### Changed
- Update swift-log to 1.17.2 while retaining the existing Swift and macOS minimums.

## [0.2.4] - 2026-12-05

**Highlights:** Align Commander with 0.3.1 so SwiftPM consumers resolve one CLI parser revision across AXorcist, Swabble and Peekaboo; harden release publishing against existing drafts.

### Fixed
- Refuse release publishing when the tag already has a draft or published release, including interrupted uploads and drafts on later listing pages. Existing releases require explicit inspection before retrying.

### Changed
- Update Commander to 0.3.1 so consumers can use the same CLI parser revision across AXorcist and Swabble.
- Run main CodeQL analysis on the existing weekly schedule instead of every push, preserving PR scans and independent manual runs.

## [0.2.3] - 2026-10-23

**Highlights:** Honor observation options and preserve distinct notification details while keeping debug callbacks responsive; show the correct macOS 27 permission guidance.

### Fixed
- Honor `watch_children` and `include_element_details` in observe requests, retain full distinct attribute payloads in notification logs, keep debug CLI callbacks responsive, and roll back only the failed request's subscriptions. Thanks @SebTardif.
- Name macOS 27's renamed "Device Control and Data Access" Settings row in `axorc permissions` guidance (macOS 15/26 keep "Accessibility").

### Changed
- Update swift-log to 1.16.2, SwiftFormat to 0.64.1, CodeQL Action to 4.39.1, and artifact Actions to 7.0.2/8.0.2 while retaining the existing declaration and control-flow formatting style.
- Move all macOS CI and release jobs to Xcode 27 runners with their SDK-compatible Swift toolchain, verify Intel binaries under Rosetta, and keep the macOS 14.0 deployment target explicit.

## [0.2.2] - 2026-10-10

**Highlights:** Stop idle global observers from burning CPU whenever other applications launch or quit, honor request timeouts in `collectAll`, subscribe to every requested notification, and report fast observer-removal failures without retrying in-call.

### Fixed
- Report a failed native removal from the deprecated `AXObserverManager.removeObserver(for:notification:)` every time and keep the registration for an explicit retry; a removal that failed before the call began waiting was previously retried inside the same call and could report success.
- Stop idle global observers from burning CPU when unrelated applications launch or quit: index workspace applications by identity instead of `NSRunningApplication`'s constant hash, and stop re-reading resolved PIDs on every snapshot (each launch invalidated AppKit's cached LaunchServices metadata for every application). An idle `peekaboo mcp` with ~600 running applications drops from ~0.68 s to ~0.02 s of CPU per launch and quit (openclaw/Peekaboo#1005).
- Honor the request timeout during `collectAll` traversal and retain elements collected before the deadline. Thanks @SebTardif.
- Subscribe to every requested observation notification, reject invalid names before registration, and roll back a failed request without disturbing existing observers. Thanks @SebTardif.

### Changed
- Update SwiftFormat to 0.63.1, setup-swift to 1.14.1, and CodeQL Action to 4.38.2 for validation and toolchain setup fixes.

## [0.2.1] - 2026-10-04

**Highlights:** Restore text from live attribute reads and keep modifier flags from leaking into typed text or sticking after hotkeys.

### Fixed
- Return live accessibility attribute payloads from generic `Any` and `AnyObject` reads instead of boxed optionals, restoring text returned by `Element.value()`.
- Clear inherited modifier flags during Unicode typing and release layout or explicit typing modifiers on the final key-up without changing hotkey modifier-release sequences. Thanks @jandubois for the report in [Peekaboo #797](https://github.com/openclaw/Peekaboo/issues/797).
- Clear flag-only Fn modifiers on the final hotkey release regardless of modifier order, preserving the existing physical key sequence.

## [0.2.0] - 2026-09-23

**Highlights:** Prevent silent command loss and raw-input log dumps, improve CLI parsing, and ship smaller signed downloads for each Mac architecture.

### Fixed
- Reject multi-command top-level JSON arrays before dispatch instead of executing only the first command and silently dropping the rest; use explicit batches for multiple operations.
- Remove leftover raw-input debug dumps so verbose diagnostics do not copy complete input files or payloads into logs.
- Update Commander to 0.3.0 so CLI parsing rejects surplus positional arguments and accepts attached long-option values.
- Verify universal binary slices individually so release packaging also works with Xcode 27's `lipo` argument parser.
- Verify universal binary architectures directly with `lipo` so release packaging does not fail when an early-closing `grep` interrupts `file` output.

### Added
- Add smaller arm64 and x86_64 macOS release archives alongside the existing universal archive, preserving the signed executable and Homebrew compatibility.
- Render architecture-specific Homebrew downloads from verified release archives, retaining universal formulas for older releases.

## [0.1.11] - 2026-09-20

### Highlights
- Preserve native numeric values and floating-point edge cases, and reject invalid scrolling input before dispatch.

### Fixed
- Preserve numeric `NSNumber` values such as 0 and 1 when setting native accessibility attributes instead of converting them to Booleans.
- Parse complete floating-point tokens without intermediate exponent scaling, preserving subnormal values and signed zero and consuming exponents beyond integer bounds.
- Reject nonfinite or overflowing scroll deltas, amounts that native event fields would wrap, and negative smooth-scroll counts with an error before posting input instead of trapping or reversing direction.

## [0.1.10] - 2026-09-13

### Fixed
- Refuse element-scoped clearing when native focus cannot be established, sharing the typing preflight before posting keyboard input.
- Reject unconvertible commands in nested batches before execution instead of silently dropping them.
- Keep encoding-error responses valid JSON for command IDs containing quotes, backslashes, or newlines.
- Preserve boxed numeric 0 and 1 as numbers and retain large unsigned JSON integers exactly in AnyCodable.
- Render actual element descriptions and array contents in value formatting instead of literal Swift interpolation text.
- Restore global log snapshots and complete CLI debug logs, preserve entry identity, and reset severity-aware duplicate tracking when history is cleared.
- Honor requested value formats for hierarchy descriptions and native-value text output through one formatting path.
- Parse signed integer bounds without trapping, return failure for overflow, and scan long geometry/range inputs with a forward-only string cursor.
- Format native CFRange values through typed accessors, preventing range payloads from being read into Boolean-sized storage.

### Changed
- Update the latest-toolchain CI job to Xcode 26.6 on macOS 26 while retaining Swift 6.2 and macOS 14 compatibility coverage.
- Update swift-log to 1.15.1 for upstream logging fixes.
- Validate Swift 6.2.4 and 6.3.3 with pinned Actions and SwiftFormat 0.63.0, and build CodeQL directly while retaining the Swift 6.2 and macOS 14 minimums.

## [0.1.9] - 2026-08-31

### Fixed
- Keep global application PID and launch-readiness reads off the main actor and outside KVO callbacks, use workspace membership instead of termination queries, and discard stale metadata across stop, restart, and application replacement.
- Retain each exact application wrapper until its readiness observation finishes unregistering, preventing premature deallocation during queued cleanup and semantic wrapper replacement.
- Return promptly from async timeouts and caller cancellation without joining uncooperative work, and preserve cancellation received before the result gate is installed. Thanks @SebTardif.

## [0.1.8] - 2026-08-30

### Fixed
- Keep Commander pinned to the remote exact 0.2.4 release regardless of checkout or scratch path; use explicit workspace overrides for local development.

## [0.1.7] - 2026-08-28

### Highlights
- Raw JSON path-only locators now work, `path_from_root` is honored, and decode errors identify the exact failing field path.

### Fixed
- Decode documented `path_from_root` locators without requiring `criteria`, preserve their navigation hints, and report precise raw JSON field errors; clarify the CLI and JSON command names. Thanks @pixel-placebo-lab.
- Preserve exact PID targets across CLI command conversion, reject conflicting application and PID selectors, and report point lookup misses as errors.
- Refuse element-scoped typing when native focus cannot be established, preventing keyboard events from reaching an unrelated focused app.
- Traverse menu bars during default searches so their items remain discoverable without `--scan-all`. Thanks @dalsoop.
- Match generic accessibility criteria such as `AXTitle` against their real Core Foundation values. Thanks @dalsoop.
- Discover element actions through the dedicated macOS Accessibility API so supported actions such as `AXPress` work in SwiftUI apps. Thanks @dalsoop.
- Preserve middle and right mouse-button identity across clicks, holds, and drags, and build complete input sequences before posting so allocation failures cannot leave a button held down.
- Keep accessibility-tree traversal state local to each search and honor prefetched children, so repeated lookups cannot skip elements seen by earlier commands.
- Route synchronous and legacy element observation through the shared bounded registration and cleanup state machine, so a wedged Accessibility endpoint cannot block the main actor indefinitely or escape late-result rollback.
- Bound asynchronous AX notification add and remove waits, including removal joins and subscription setup retries, so a wedged Accessibility endpoint cannot hang global observer startup or teardown. Thanks @SebTardif.
- Refuse per-element Accessibility reads when macOS cannot arm their messaging deadline, and report any failure to clear an armed deadline after the protected operation.
- Implement global accessibility notification watching as native per-application observers driven by KVO changes to `NSWorkspace.runningApplications` and application readiness, keep observer creation, registration, and cleanup deadline-bounded off the main actor so a wedged app cannot block startup or teardown, retain semantic application identity across wrapper churn, reset shared observers with unprivileged process-unique identities across PID reuse, recover boundedly from transient registration failures, and reject the invalid PID-zero observer path.
- Keep observation subscriptions in one token registry with exact element ownership and deterministic cleanup across the library and CLI.
- Resolve point-owned applications from one native on-screen window snapshot, avoiding synchronous all-app Accessibility queries while keeping frontmost fallback limited to the compatibility API.
- Preserve attributed-string parameterized results and route both public generic accessors through one native conversion path.
- Route the published `AXSetValue` compatibility command through the native value-attribute setter instead of treating it as a macOS accessibility action.
- Execute accessibility actions directly through one system-call owner, preserving native AX failures without redundant action-discovery round trips.
- Use the native macOS names for parameterized accessibility attributes instead of non-existent `Parameterized`-suffixed raw values.
- Stop probing or linking Apple Events for legacy automation-permission status; deprecated compatibility APIs now return unknown while Accessibility permission checks remain native AX-only.
- Route the visitor, collection, element-search, UI-automation, and deep JSON-path walkers through one identity-aware traversal kernel while preserving their established order, depth, pruning, and match semantics.
- Build both release architectures in one SwiftPM invocation, then verify and package the reported universal binary without assuming a fixed build directory.

### Added
- Add a typed native setter for accessibility selected-text ranges.
- Add immutable per-request accessibility traversal options while keeping the legacy process defaults source-compatible and thread-safe.

## [0.1.6] - 2026-07-15

### Added
- Add discoverable `permissions`, `find`, `tree`, and `raw` CLI commands with help, version, stable JSON output, signed universal artifact tooling, and a Homebrew formula template.

### Fixed
- Return nonzero exit codes for failed raw commands, keep routine CLI output free of library logs, resolve applications by name, PID, bundle ID, or focus, return real requested attribute values, repair documented examples, and let `collectAll` filters match descendants below nonmatching parents.

## [0.1.5] - 2026-07-15

### Changed
- Update the released Commander dependency to 0.2.4.

## [0.1.4] - 2026-07-14

### Fixed
- Keep the public swift-log convenience overloads nonisolated so importing AXorcist does not impose main-actor isolation on downstream log calls.

## [0.1.3] - 2026-07-14

### Fixed
- Keep `AXError.localizedDescription` callable from nonisolated code when clients enable Swift 6.2 strict concurrency.
- Printable ASCII typing now derives physical key events from the active macOS keyboard layout before falling back to Unicode events, improving VM and headless reliability without producing incorrect text on non-US layouts.
- Hotkey automation now builds complete event sequences before emitting and releasing physical modifier key events, preventing modifiers from remaining stuck after shortcuts or event-creation failures.
- Unsupported command dispatch now returns an `unknown_command` error instead of trapping, and JSON path hint parsing no longer writes warnings to stdout for unknown attributes.
- Preserve CFRange-backed AXValue attributes such as selected text ranges instead of misclassifying raw value 4 as a boolean. Thanks @WinnCook.

## [0.1.2] - 2026-04-28

### Fixed
- Avoid treating SwiftPM's `.build/checkouts` cache as a vendored workspace when resolving Commander.

## [0.1.1] - 2026-04-28

### Changed
- Prefer a vendored local Commander checkout when present, while keeping the external release dependency exact.
- Refresh SwiftLog dependency pins.

## [0.1.0] - 2026-01-18

### Added
- Initial release of AXorcist, a Swift wrapper over macOS Accessibility with async/await-friendly APIs.
- Type-safe element querying and attribute access, plus action execution helpers.
- Permission helpers for checking/requesting Accessibility access and monitoring changes.

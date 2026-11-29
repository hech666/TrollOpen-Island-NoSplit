# 通知上岛

An independent, experimental source reconstruction of the Dynamic Island features/settings observed in TrollOpen 2.0.2. This fork is not the original author's source or release and is not a binary patch. It deliberately removes both the application split-window engine and the reconstructed device-licensing subsystem.

## Scope

- Notification islands, per-app persistent notifications, native full-screen notification actions and native quick reply.
- Native aperture lyrics hooks, existing in-process lyrics notifications and local MediaRemote metadata polling. No online lyrics service, LRC parser or cross-process sender is added.
- SpringBoard-only injection. The release target is **one modern arm64e native RootHide deb**, containing the tweak dylib, PreferenceBundle and settings resources; not a fat/legacy-arm64 fallback or separate rootful/rootless packages.
- No application split windows or Scene/window engine is linked. All three action menus offer only native default action, native quick reply and none.
- Long-press/swipe-down defaults are native quick reply. Stored split selections (numeric 2 or legacy string aliases) resolve to native quick reply without rewriting saved preferences.

## Standalone configuration, not device licensing

This fork does not retrieve a device identifier, query MobileGestalt, compare device digests, create random licensing keys, generate/verify MACs, or require an activation server. The digest list, identity-query implementation, acceptance-state byte and random/MAC subsystem have been deleted from the release sources, not retained behind a forced-success switch. Installing this independent fork does not activate or modify the original package.

The policy now reads normal local preferences:

- `notificationIslandEnabled` controls new notification/resident presentation and interaction; existing per-app resident selection, blocked app/event filters and landscape restrictions remain at their request/layout call sites.
- Lyrics use `LyricsEnabled` / `isEnableShowLyrics` in the independent suite and default OFF. Lyrics remain independent of the notification master switch.
- Lyrics commit rechecks the lyrics enable state and supplies the 1,024-character limit. Font, speed, geometry and metadata/text processing are retained; old external preference-suite fallback is removed for coexistence.
- Action `none` still performs no configured notification action. Turning notifications off retains invalidation/cleanup, and explicit dismiss events can still remove previously displayed elements.

`TOREIslandReadCapabilities`, `TOREIslandCapabilitiesAreCurrent` and `TOREIslandAllowsEvent` are local configuration interfaces. A fully disabled configuration is valid data, not an authorization failure. The 24-byte compatibility snapshot retains its field offsets, but its final eight bytes are reserved zeroes with no authentication meaning. Address-labelled `TORECoreOriginal_*` entry points are compatibility wrappers for the redesigned semantics, **not claims of original behavioral equivalence**.

The resolver retains 22 known native API mappings with their actual record pairs/IDs and class/selector names. These records are API identifiers, not device grants. Twelve unused split/function records were removed. Unknown/malformed references fail lookup and missing classes resolve to nil. Existing caller class/selector checks, PAC handling and typed native IMPs remain. Live hooks are preflighted and installed independently, with per-selector ABI and installation diagnostics; unavailable auxiliary hooks do not prevent the notification banner hook from being attempted. This is not a claim that every private API on every OS has been runtime-tested. No fake system class, custom weak backend, successful authorization stub or `dynamic_lookup` escape is introduced.

## Build and source checks

The intended workflow compiles all release inputs with a modern arm64e-capable compiler, performs strict linking/signing and creates the native RootHide deb. Build artifacts must pass the package verifier; static source checks alone do not prove a valid installable package.

Pinned dependencies are recorded in `BUILD-DEPENDENCIES.json`. The SDK directory is named `iPhoneOS16.5.sdk`, although the supplied SDK metadata reports **16.4**; use/log the actual metadata rather than claiming iOS 16.5 SDK contents. Deployment target is iOS 16.0, not a guarantee that every private aperture API exists on every supported device.

With a prepared native RootHide Theos checkout and SDK:

```sh
python3 scripts/audit_source.py
THEOS=/path/to/roothide/theos sh build.sh
```

For focused local cross-compilation in the Minis toolchain environment, the available modern compiler is `/var/minis/shared/toolchains/arm64e-modern/clang++` and the SDK is `/var/minis/shared/toolchains/sdks/iPhoneOS16.5.sdk`. This compiler must be explicitly used by the build environment; merely setting `ARCHS=arm64e` is not proof of modern arm64e/PAC output.

`audit_source.py` derives component inputs from the Makefile, scans implementation files and local headers (including Preferences), verifies forbidden licensing APIs/tables are absent, checks the real native mapping contracts and preserves ordinary settings/ABI/no-split checks. It writes `SOURCE-AUDIT.json` with current source hashes for traceability, without pinning or asserting the old resolver/policy hashes. The non-linked lyrics adapter is inspected but explicitly distinguished from release input.

## Installation and validation boundaries

Package ID: `com.local.trollopenisland.notificationisland`. The package has distinct installed binary, bundle and PreferenceLoader paths from the original TrollOpen package and does not declare a conflict with `com.charlieleung.trollopenjb`. It replaces the earlier test package `com.local.trollopenisland.nosplit` to avoid overlapping files. All custom runtime classes use independent names; class-symbol aliases, dynamic resolver mappings, the aperture client identifier, preference suite, test/Darwin notifications, local lyrics channel and orientation state file are isolated. No original preferences are migrated, reset or deleted. Notification and lyrics features default OFF: configure this package separately in Settings → 通知上岛. The URL scheme is notificationisland:// (the original dynamicisland:// is not intercepted). Keep the original notification/lyrics-island features OFF while testing this package; enabling both implementations simultaneously can still cause overlapping presentation. Package-manager coexistence and class/config isolation are checked; device-side hook interaction is not proven.

There is no post-install restart, device operation or automatic preference deletion. Compilation, static source audit and deb verification do not establish live hook correctness, arm64e/PAC runtime behavior, notification delivery, lyrics visibility or device compatibility. Those require separate device-side testing, especially enable/disable transitions, resident cleanup, native reply/default actions and absent/private-API cases.

## Reconstruction provenance

Original user-supplied package SHA-256:
`729351a48faf131ff21bfb381431bea145e19bf6978b5e10a6052fb33cefb521`.
Original main fat dylib SHA-256:
`0ab2b44dfce9ee49e6614af439098ddc805efaeaa22b03d8f4dff1f88bf82251`.
These identify reconstruction inputs only; they are not build equivalence assertions. The original deb and sealed r3/r4 material outside this fork are unchanged. `NOSPLIT-SOURCE-MANIFEST.json` records copied-input provenance; `SOURCE-AUDIT.json` records the current audited source state. Diagnostic omissions and reconstruction limitations are not binary-equivalence claims.

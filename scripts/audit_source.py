"""Audit the standalone release's actual source inputs; no upstream hash locks.

This is a static source audit, not a runtime, PAC or installation test. It also
inspects the non-linked lyrics adapter, and records that exclusion explicitly.
"""
from pathlib import Path
import hashlib
import json
import plistlib
import re

R = Path(__file__).resolve().parents[1]


def require(condition, message):
    if not condition:
        raise SystemExit('SOURCE AUDIT FAILED: ' + message)


make = (R / 'Makefile').read_text()
match = re.search(r'^TORE_COMPONENT_DIRS\s*[:?+]?=\s*(.+)$', make, re.M)
require(match is not None, 'missing component list')
components = match[1].split()
require(all('$' not in d and (R / d).is_dir() for d in components),
        'unsupported or missing component directory')
files = sorted({p for d in components + ['source/Preferences']
                for p in (R / d).glob('*') if p.suffix in ('.m', '.mm', '.h', '.inc')})
main_units = [p for p in files if p.suffix in ('.m', '.mm')
              and 'source/Preferences/' not in str(p.relative_to(R))]
excluded_match = re.search(r'\$\(filter-out\s+([^,]+),', make)
excluded = excluded_match[1].split() if excluded_match else []
require(all('$' not in name for name in excluded), 'unsupported exclusion syntax')
release_units = [p for p in files if p.suffix in ('.m', '.mm')
                 and str(p.relative_to(R)) not in excluded]
require('TOJBRLyricsAdapter.mm' not in [p.name for p in release_units],
        'legacy adapter must not be linked alongside native lyrics integration')
require(not (R / 'continuation-action-r4').exists(), 'window engine directory present')

# Search all inspected sources and local headers, a superset of release inputs.
# Observer tokens, PAC ptrauth intrinsics and native requestAuthentication remain
# legitimate APIs: these patterns specifically reject the removed device engine.
forbidden = {
    'device identity query': r'UniqueDeviceID|MGCopyAnswer|MobileGestalt',
    'licensing digest/MAC implementation': r'CommonCrypto|CommonHMAC|CommonDigest|CC_SHA\d*|CCHmac',
    'random key engine': r'SecRandomCopyBytes|kSecRandomDefault',
    'old licensing data/state': r'TOREOriginalDigestSet|TOREOriginalGate(?:Initialized|Result)|'
                              r'TOREOriginalResolverStatus|TOREOriginalResolverEnsureIntegrity|'
                              r'TOREOriginalResolverIntegrityByte|local-whitelist-v1|local-runtime-v1|'
                              r'tojb-dynamic-island-(?:operation|call)-v1',
    '64-hex digest table entry': r'@?"[0-9a-fA-F]{64}"',
    'custom weak linkage': r'weak_import|__attribute__\s*\(\(\s*weak\s*\)\)',
    'removed split implementation': r'TOREElementDirectSplit|TOREOriginal_004030|'
                                    r'TOREOriginal_00431c|TOREOriginal_00dbf8|TOREOriginal_09f4d4',
}
texts = {p: p.read_text() for p in files}
for p, text in texts.items():
    for label, pattern in forbidden.items():
        require(not re.search(pattern, text), f'{p.relative_to(R)} contains {label}')
    for cls in ('TOJBClass012', 'TOJBClass018', 'TOJBClass026'):
        require(not re.search(r'@(implementation|interface)\s+' + cls + r'\b', text),
                f'{p.relative_to(R)} declares removed engine {cls}')

settings = plistlib.loads((R / 'source/Preferences/Resources/DynamicIslandSettings.plist').read_bytes())
items = settings['items'] if isinstance(settings, dict) else settings
menus = [x for x in items if x.get('key') in
         ('MiniIslandTapAction', 'MiniIslandLongPressAction', 'MiniIslandSwipeDownAction')]
require(len(menus) == 3, 'expected three action menus')
for menu in menus:
    require(menu['validValues'] == ['nativeDefault', 'nativeQuickReply', 'none'],
            'action menu contains non-native action')
    require(all('分屏' not in title for title in menu['validTitles']), 'split title still visible')
    expected = 'nativeDefault' if menu['key'] == 'MiniIslandTapAction' else 'nativeQuickReply'
    require(menu['default'] == expected, 'incorrect action default')

resolver = (R / 'continuation-resolver-r4/source/TOREIslandOriginalResolver.m').read_text()
records = {}
for key, body in re.findall(r'@"([0-9a-f]{16}:[0-9a-f]{16}:\d+:\d+)": @\{(.*?)\n        \}',
                            resolver, re.S):
    require(key not in records, 'duplicate resolver reference')
    records[key] = dict(re.findall(r'@"(class|selector)": @"([^"\n]+)"', body))
require(len(records) == 22, 'expected exactly 22 native API records')
# Explicit name-level contracts, not byte/hash assertions. Never replace an
# absent system class with a fabricated class or arbitrary guessed API name.
expected_records = {
    201: ('SBUIFlashlightController', None), 202: ('_SBDefaultScreenshotProvider', None),
    203: (None, 'snapshotterForScreen:'), 204: (None, 'initWithScreen:'),
    205: (None, 'captureScreenshot'), 206: ('FBSystemService', None),
    207: ('FCActivityManager', None), 208: ('SBDeviceApplicationSceneHandle', None),
    209: ('LSApplicationProxy', None),
    210: ('UIApplication', 'systemApertureControllerForMainDisplay'),
    211: ('SBSystemApertureController', 'registerElement:'),
    212: ('SBSystemApertureProvidedContentElement', 'elementIdentifier'),
    213: ('SBSystemApertureViewController', '_primaryContainerView'),
    214: ('SBSystemApertureSceneElement', '_frameInSceneContainerForView:'),
    215: ('SBSystemApertureSceneElement', 'preferredEdgeOutsetsForLayoutMode:suggestedOutsets:maximumOutsets:'),
    216: ('SBSystemApertureSceneElement', 'setLayoutMode:reason:'),
    217: ('DILyricsDoubleScrollLabel', 'setText:'), 218: ('SAUIElementView', 'setNeedsLayout'),
    219: ('BNContentViewController', '_addPresentable:withTransitioningDelegate:incrementingTier:'),
    220: ('SBNotificationPresentableViewController', '_dismissPresentable:withReason:animated:userInfo:'),
    221: ('SBSystemApertureViewController', 'viewWillAppear:'),
    222: ('SBSystemApertureSceneElement', 'elementIdentifier'),
}
for key, record in records.items():
    identifier, flags = map(int, key.split(':')[2:])
    require(identifier in expected_records and flags == 0, 'unsupported resolver ID/flags')
    require((record.get('class'), record.get('selector')) == expected_records[identifier],
            f'incorrect API mapping for reference {identifier}')
require('if (!reference ||' in resolver, 'missing null reference guard')
require('NSClassFromString(value)' in resolver and 'NSSelectorFromString(value)' in resolver,
        'missing real runtime class/selector resolution')
require('TOJBClass012' not in resolver and '@"function"' not in resolver,
        'split/function records retained')
require({int(key.split(':')[2]) for key in records} == set(expected_records),
        'missing or duplicated resolver record ID')
# Check actual callers, not just names/IDs: changing either 64-bit word must
# fail the audit rather than silently making every native lookup return nil.
reference_calls = 0
for p in main_units:
    for a, b, identifier in re.findall(
        r'(?:TOREPresentationOriginal_7a764|TOREElementR4Original_07a764)\('
        r'\s*UINT64_C\((0x[0-9a-f]+)\),\s*UINT64_C\((0x[0-9a-f]+)\),'
        r'\s*(0x[0-9a-f]+|\d+),\s*0\s*,', texts[p], re.I):
        key = f'{int(a, 16):016x}:{int(b, 16):016x}:{int(identifier, 0)}:0'
        require(key in records, f'{p.relative_to(R)} has an unmapped native reference {key}')
        reference_calls += 1
lyrics_native = (R / 'continuation-lyrics-r5/source/TOREIslandNativeLyrics.m').read_text()
lyrics_references = re.findall(r'case\s+(\d+):a=(0x[0-9a-f]+)ULL;b=(0x[0-9a-f]+)ULL;',
                               lyrics_native, re.I)
require({int(row[0]) for row in lyrics_references} == {214, 215, 216, 217, 218, 221, 222},
        'missing native lyrics record builder case')
for identifier, a, b in lyrics_references:
    key = f'{int(a, 16):016x}:{int(b, 16):016x}:{int(identifier)}:0'
    require(key in records, 'native lyrics builder does not match resolver: ' + key)
    reference_calls += 1
require(reference_calls >= 20, 'native reference call-site inspection incomplete')
policy = (R / 'continuation-policy-r4/source/TOREIslandOriginalPolicy.m').read_text()
core = (R / 'continuation-core-r4/source/TOREIslandOriginalCoreFlow.m').read_text()
core_header = (R / 'continuation-core-r4/source/TOREIslandOriginalCoreFlow.h').read_text()
lyrics_policy = (R / 'continuation-lyrics-r5/source/TOREIslandLyricsPolicy.m').read_text()
for literal in ('TOREIslandNotificationEnabled()', 'TOJBRLyricsReadSettings().enabled',
                'record->maximumLyricsLength = 1024', 'record->reserved == 0',
                '@"notification.dismiss"', '@"resident.dismiss"'):
    require(literal in policy, 'missing standalone configuration contract: ' + literal)
require('uint64_t reserved;' in core_header and 'uint64_t token;' not in core_header,
        'capability +16 must be reserved, not an authentication value')
require('TOREIslandAllowsEvent(event, effectiveContext)' in core,
        'core must dispatch the local event policy directly')
require('TOREIslandReadCapabilities(&settings)' in lyrics_policy and
        '!settings.allowLyricsIsland' in lyrics_policy and
        'settings.maximumLyricsLength' in lyrics_policy,
        'lyrics commit must honor current enable state and maximum length')
require('TORECoreOriginal_7c928' not in lyrics_policy and
        'TORECoreOriginal_7cd4c' not in lyrics_policy,
        'lyrics still uses legacy acceptance chain')
interaction = (R / 'continuation-element-r3/source/TOREElementInteraction.m').read_text()
require('if (action == 2)' not in interaction, 'split interaction remains')
require('if (!action)' in interaction and 'TOREElementQuickReply' in interaction and
        'TOREElementNativeDefaultAction' in interaction, 'native/disabled actions missing')
preferences = (R / 'source/Runtime/TOREIslandPreferences.m').read_text()
require('number == 2 ? 3 : number' in preferences and
        'return fallback == 2 ? 3 : fallback;' in preferences,
        'legacy split preference migration missing')
for source, marker in (
    ('continuation-hooks-r4/source/TOREIslandNotificationHooks.m', 'TOREMethodABI'),
    ('continuation-lyrics-r5/source/TOREIslandNativeLyrics.m', 'TORELyricsTypes'),
):
    text = (R / source).read_text()
    require(marker in text and 'class_getInstanceMethod' in text and 'MSHookMessageEx' in text,
            'missing real method ABI preflight: ' + source)
for source, marker in (
    ('continuation-cleanup-r3/source/TOREIslandManagerCleanup.m', 'TOJBNotificationPersistentApplications'),
    ('source/Runtime/TOREIslandEventFilter.m', 'TOJBNotificationIslandBlockedApplications'),
    ('source/Runtime/TOREIslandPreferences.m', 'notificationPersistentIslandDisableLandscape'),
    ('source/Lyrics/TOJBRLyricsSemantics.mm', 'LyricsEnabled'),
):
    require(marker in (R / source).read_text(), 'ordinary feature filtering lost: ' + marker)

result = {
    'standalone_configuration_policy': True,
    'device_licensing_apis_and_tables_absent': True,
    'random_mac_engine_absent': True,
    'capability_reserved_field_has_no_authentication_semantics': True,
    'real_native_reference_mapping_count': len(records),
    'native_reference_callsite_contracts_checked': reference_calls,
    'class_selector_abi_guards_present': True,
    'ordinary_feature_preferences_and_disabled_actions_present': True,
    'split_implementation_absent': True,
    'three_menus_pruned': True,
    'legacy_value_2_maps_to_native_reply': True,
    'native_lyrics_present': True,
    'main_sources': len(main_units),
    'compiled_release_units': len(release_units),
    'compiled_release_sources': [str(p.relative_to(R)) for p in release_units],
    'inspected_but_excluded_from_release': excluded,
    'source_sha256': {str(p.relative_to(R)): hashlib.sha256(p.read_bytes()).hexdigest()
                      for p in files},
}
(R / 'SOURCE-AUDIT.json').write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n')
print(json.dumps({k: v for k, v in result.items()
                  if k not in ('source_sha256', 'compiled_release_sources')},
                 ensure_ascii=False, indent=2))

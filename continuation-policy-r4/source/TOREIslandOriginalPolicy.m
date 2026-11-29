#import "TOREIslandOriginalPolicy.h"
#import "TOREIslandPreferences.h"
#import "TOJBRLyrics.h"
#include <stddef.h>

_Static_assert(offsetof(TOREIslandOriginalCapabilityRecord, version) == 0, "version ABI");
_Static_assert(offsetof(TOREIslandOriginalCapabilityRecord, allowNotificationIsland) == 4, "notification ABI");
_Static_assert(offsetof(TOREIslandOriginalCapabilityRecord, allowResidentNotification) == 5, "resident ABI");
_Static_assert(offsetof(TOREIslandOriginalCapabilityRecord, allowLyricsIsland) == 6, "lyrics ABI");
_Static_assert(offsetof(TOREIslandOriginalCapabilityRecord, allowInteraction) == 7, "interaction ABI");
_Static_assert(offsetof(TOREIslandOriginalCapabilityRecord, maximumLyricsLength) == 8, "maximum ABI");
_Static_assert(offsetof(TOREIslandOriginalCapabilityRecord, reserved) == 16, "reserved ABI");

// These are local feature settings, not entitlements. Read the existing readers
// so the established domains, default values and legacy lyrics keys still apply.
// Do not persist defaults or manufacture a separate accepted/denied state.
BOOL TOREIslandReadCapabilities(TOREIslandOriginalCapabilityRecord *record) {
    if (!record) return NO;
    *record = (TOREIslandOriginalCapabilityRecord){0};
    BOOL notification = TOREIslandNotificationEnabled();
    record->version = 1;
    record->allowNotificationIsland = notification;
    record->allowResidentNotification = notification;
    record->allowInteraction = notification;
    record->allowLyricsIsland = TOJBRLyricsReadSettings().enabled;
    record->maximumLyricsLength = 1024;
    return YES; // A fully disabled configuration is still a valid snapshot.
}

BOOL TOREIslandCapabilitiesAreCurrent(const TOREIslandOriginalCapabilityRecord *record) {
    if (!record) return NO;
    TOREIslandOriginalCapabilityRecord current;
    if (!TOREIslandReadCapabilities(&current)) return NO;
    return record->version == current.version &&
        record->allowNotificationIsland == current.allowNotificationIsland &&
        record->allowResidentNotification == current.allowResidentNotification &&
        record->allowLyricsIsland == current.allowLyricsIsland &&
        record->allowInteraction == current.allowInteraction &&
        record->maximumLyricsLength == current.maximumLyricsLength &&
        record->reserved == 0;
}

BOOL TOREIslandAllowsEvent(NSString *event, id context) {
    if (![event isKindOfClass:NSString.class] || !event.length ||
        ![context isKindOfClass:NSString.class] || ![context length] ||
        [context length] > 512) return NO;
    NSString *lower = event.lowercaseString;
    // Dismissal must keep cleaning up existing elements after the master switch
    // is turned off. This is a teardown operation, not new feature activation.
    if ([lower isEqualToString:@"notification.dismiss"] ||
        [lower isEqualToString:@"resident.dismiss"]) return YES;
    TOREIslandOriginalCapabilityRecord settings;
    if (!TOREIslandReadCapabilities(&settings)) return NO;
    if ([lower hasPrefix:@"lyrics"]) return settings.allowLyricsIsland;
    if ([lower hasPrefix:@"resident"]) return settings.allowResidentNotification;
    if ([lower hasPrefix:@"interaction"]) return settings.allowInteraction;
    if ([lower hasPrefix:@"notification"]) return settings.allowNotificationIsland;
    return NO; // Unknown feature scopes are not enabled implicitly.
}

static BOOL TOREStandaloneBundleArgument(NSString *bundle) {
    return [bundle isKindOfClass:NSString.class] && bundle.length != 0;
}

// Compatibility wrappers: bundle is an input sanity check only, never a device
// identity or a package grant. Validation means "matches current preferences".
uint32_t TORECoreOriginal_7c928(NSString *bundle, TOREIslandOriginalCapabilityRecord *record) {
    if (record) *record = (TOREIslandOriginalCapabilityRecord){0};
    return TOREStandaloneBundleArgument(bundle) && TOREIslandReadCapabilities(record);
}
uint32_t TORECoreOriginal_7cd4c(NSString *bundle, TOREIslandOriginalCapabilityRecord *record) {
    return TOREStandaloneBundleArgument(bundle) && TOREIslandCapabilitiesAreCurrent(record);
}
uint32_t TORECoreOriginal_7cfe8(NSString *event, id context) {
    return TOREIslandAllowsEvent(event, context);
}

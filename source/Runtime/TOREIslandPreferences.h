// Static semantic reconstruction from the supplied TrollOpen 2.0.2 arm64e slice.
// Not original author source. ARC required; no hook registration / authorization bypass.
#import <Foundation/Foundation.h>

FOUNDATION_EXPORT NSString * const TOREIslandDomain;
FOUNDATION_EXPORT NSString * const TOREIslandPreferencesChanged;
// Returns a copy; CFPreferences first, persistent NSUserDefaults domain second.
FOUNDATION_EXPORT id TOREIslandCopyPreference(NSString *key) NS_RETURNS_RETAINED;
FOUNDATION_EXPORT NSString *TOREIslandNonemptyString(id value);
FOUNDATION_EXPORT BOOL TOREIslandNotificationEnabled(void);
// Raw style encoding: normal/unknown=0, compact=1, mini=2. See nil caveat.
FOUNDATION_EXPORT NSInteger TOREIslandStyle(void);
FOUNDATION_EXPORT NSTimeInterval TOREIslandDisplayDuration(void);
// NoSplit: none=0, nativeDefault=1, nativeQuickReply=3; stored legacy value 2 maps to 3.
FOUNDATION_EXPORT NSInteger TOREIslandActionForKey(NSString *key, NSInteger fallback);
FOUNDATION_EXPORT NSInteger TOREIslandActionForValue(id value, NSInteger fallback);
// Orientation API keeps the original numeric policy, not a corrected UIKit policy.
FOUNDATION_EXPORT void TOREIslandRememberOrientation(NSInteger value);
FOUNDATION_EXPORT NSInteger TOREIslandOrientation(id originalOrientationService);
FOUNDATION_EXPORT BOOL TOREIslandDisabledInLandscape(BOOL resident, id orientationService);

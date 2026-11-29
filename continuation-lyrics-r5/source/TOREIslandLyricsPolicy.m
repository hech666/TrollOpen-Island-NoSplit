#import "TOREIslandNativeLyrics.h"
#import "TOREIslandOriginalPolicy.h"

// Standalone feature gate. The legacy callback name is retained as source ABI;
// it now checks ordinary lyrics preferences and bounds, not a device grant.
BOOL TORELyricsR5Gate(NSString *action, NSString *context) {
    if ((action && ![action isKindOfClass:NSString.class]) ||
        (context && ![context isKindOfClass:NSString.class])) return NO;
    NSString *effectiveAction = action.length ? action : @"layout";
    NSString *effectiveContext = context.length ? context : @"lyrics";
    if (![effectiveAction hasPrefix:@"lyrics"])
        effectiveAction = [@"lyrics." stringByAppendingString:effectiveAction];
    return TOREIslandAllowsEvent(effectiveAction, effectiveContext);
}

TOJBRLyricsAuthorization TORELyricsR5Authorization(void) {
    return ^BOOL(NSString *operation, NSString *context, NSUInteger *maximumLength) {
        if (maximumLength) *maximumLength = 0;
        if ([operation isKindOfClass:NSString.class] && [operation isEqualToString:@"commit"]) {
            if (!TORELyricsR5Gate(@"commit", context)) return NO;
            TOREIslandOriginalCapabilityRecord settings;
            if (!TOREIslandReadCapabilities(&settings) || !settings.allowLyricsIsland) return NO;
            if (maximumLength) *maximumLength = (NSUInteger)settings.maximumLyricsLength;
            return YES;
        }
        return TORELyricsR5Gate(operation, context);
    };
}

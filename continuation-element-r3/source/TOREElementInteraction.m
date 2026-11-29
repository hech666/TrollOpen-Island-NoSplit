#import "DIMiniElement.h"
#import "TOREElementNativeHelpers.h"
#import "TOREIslandRemainingSupport.h"

@implementation DIMiniElement (TOREInteraction)
// 0x24a04..0x25390, complete business flow; diagnostic-only logs omitted.
- (void)handleIslandInteraction:(long long)interaction {
    if (!TOREOriginal_021370(@"interaction.notification", [self residentKey] ?: @"element")) return;
    if (_miniInteractionInProgress) return;

    BOOL residentLongPress = NO;
    if (interaction == 2 && ([self isResidentLayout] || _miniResidentLayoutManuallyExpanded)) {
        double now = [[NSDate date] timeIntervalSinceReferenceDate];
        if (_miniHasLastLongPressInteraction && now - _miniLastLongPressInteractionTime < 0.75) return;
        _miniHasLastLongPressInteraction = YES;
        _miniLastLongPressInteractionTime = now;
        residentLongPress = YES;
    } else if (interaction == 1 && _miniResidentLayoutManuallyExpanded) {
        if ([self isFreshManualResidentExpansion]) return;
        [self collapseManualResidentLayoutAnimated:YES];
        return;
    }

    id request = [self notificationRequest];
    if (!request) {
        if (!residentLongPress) return;
        _miniInteractionInProgress = YES;
        if (_miniResidentLayoutManuallyExpanded) [self collapseManualResidentLayoutAnimated:YES];
        else [self exitResidentLayoutAnimated:YES];
        _miniInteractionInProgress = NO;
        return;
    }
    _miniInteractionInProgress = YES;
    if (residentLongPress) {
        if (_miniResidentLayoutManuallyExpanded) [self collapseManualResidentLayoutAnimated:YES];
        else [self exitResidentLayoutAnimated:YES];
        _miniInteractionInProgress = NO;
        return;
    }

    if (((unsigned long long)interaction - 1ULL) > 2ULL) {
        _miniInteractionInProgress = NO;
        return;
    }
    NSString *preferenceKey = @[@"MiniIslandTapAction", @"MiniIslandLongPressAction", @"MiniIslandSwipeDownAction"][(NSUInteger)(interaction - 1)]; // original pointer table 0x12c7a0
    long long action = TOREOriginal_030544(preferenceKey, interaction == 2 ? 3 : interaction); // NoSplit: long-press default is native quick reply.
    if (!action) { _miniInteractionInProgress = NO; return; }
    BOOL invalidatedBeforeAction = [self isResidentLayout] && action != 3;
    if (invalidatedBeforeAction) {
        [[DIMiniIslandManager sharedManager] invalidateElement:self reason:@"resident notification activated"];
    }
    BOOL handled;
    NSString *reason;
    if (action == 3) {
        handled = TOREElementQuickReply(_miniNotificationViewController, request);
        reason = @"native quick reply";
    } else {
        handled = TOREElementNativeDefaultAction(_miniNotificationViewController);
        reason = @"native notification action";
    }
    if (handled) {
        if (!invalidatedBeforeAction) [[DIMiniIslandManager sharedManager] invalidateElement:self reason:reason];
        // Original success path DOES NOT clear _miniInteractionInProgress.
    } else {
        _miniInteractionInProgress = NO;
    }
}
@end

// NoSplit release: the original split implementation is deliberately absent.
// 0x25cbc..0x25dd8. Trigger literal 6, not a guessed generic expansion API.
BOOL TOREElementQuickReply(id controller, id request) {
    id destination = TOREOriginal_030774();
    if (destination && [destination respondsToSelector:@selector(presentModalBannerAndExpandForNotificationRequest:)]) {
        [destination presentModalBannerAndExpandForNotificationRequest:request];
        return YES;
    }
    if (controller && [controller respondsToSelector:@selector(presentLongLookAnimated:trigger:completion:)]) {
        // The original completion descriptor includes one BOOL argument.
        [controller presentLongLookAnimated:YES trigger:6 completion:TOREOriginalBlock_12c630];
        return YES;
    }
    return NO;
}

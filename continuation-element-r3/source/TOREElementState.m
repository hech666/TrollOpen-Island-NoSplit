#import "DIMiniElement.h"

static BOOL TOREActivityHostCapable(id host) { // 0x1f7d0
    return host && [host respondsToSelector:NSSelectorFromString(@"alertWithReason:")]
                && [host respondsToSelector:NSSelectorFromString(@"alertingActivityAssertion")];
}
static BOOL TOREAlertHostCapable(id host) { // 0x1f848
    return host && [host respondsToSelector:NSSelectorFromString(@"alertAssertion")];
}
@implementation DIMiniElement (TOREState)
- (void)setElementHost:(id)host { // 0x1f694
    id oldHost = _miniElementHost;
    _miniElementHost = host;
    if (!_miniActivityHost || _miniActivityHost == oldHost)
        _miniActivityHost = TOREActivityHostCapable(host) ? host : nil;
    if (!_miniAlertHost || _miniAlertHost == oldHost)
        _miniAlertHost = TOREAlertHostCapable(host) ? host : nil;
}
- (void)setLayoutHost:(id)host { // 0x22d74
    id oldHost = _miniLayoutHost;
    _miniLayoutHost = host;
    if (!_miniActivityHost || _miniActivityHost == oldHost)
        _miniActivityHost = TOREActivityHostCapable(host) ? host : nil;
    if (!_miniAlertHost || _miniAlertHost == oldHost)
        _miniAlertHost = TOREAlertHostCapable(host) ? host : nil;
}
- (id)activityHost { // 0x1f8ac
    if (TOREActivityHostCapable(_miniActivityHost)) return _miniActivityHost;
    if (TOREActivityHostCapable(_miniElementHost)) return _miniElementHost;
    if (TOREActivityHostCapable(_miniLayoutHost)) return _miniLayoutHost;
    return nil;
}
- (id)alertHost { // 0x1f980
    if (TOREAlertHostCapable(_miniAlertHost)) return _miniAlertHost;
    if (TOREAlertHostCapable(_miniElementHost)) return _miniElementHost;
    if (TOREAlertHostCapable(_miniLayoutHost)) return _miniLayoutHost;
    return nil;
}
- (BOOL)isFreshManualResidentExpansion { // 0x21ac8..0x21b7c
    if (!_miniResidentLayoutManuallyExpanded || _miniManualResidentExpansionTime <= 0.0) return NO;
    return [[NSDate date] timeIntervalSinceReferenceDate] - _miniManualResidentExpansionTime < 0.9; // [0xffd48]
}
- (void)enterResidentLayoutAnimated:(BOOL)animated { // 0x20fdc..0x21370
    (void)animated; // original uses animated only for diagnostic fields
    if (!TOREOriginal_021370(@"resident.layout", [self residentKey] ?: @"resident")) return;
    if (![self isResident] || _miniResidentLayout || _miniResidentLayoutManuallyExpanded) {
        [self refreshResidentLayoutCount];
        return;
    }
    _miniResidentLayout = YES;
    _miniLayoutMode = 2;
    id provider = _miniContentProvider;
    if ([provider isKindOfClass:[DIMiniLayoutProvider class]]) {
        long long count = TOREOriginal_01fc80([self notificationRequest]);
        [provider setResidentLayoutState:YES count:count];
        [self requestResidentLayoutRefresh];
        TOREOriginal_021534(self); // original business continuation, not elided
    }
}
- (BOOL)collapseManualResidentLayoutAnimated:(BOOL)animated { // 0x21b7c..0x21dfc
    if (!_miniResidentLayoutManuallyExpanded) return NO;
    _miniInteractionInProgress = YES;
    _miniResidentLayoutManuallyExpanded = NO;
    _miniManualResidentExpansionTime = 0.0;
    [self enterResidentLayoutAnimated:animated];
    _miniInteractionInProgress = NO;
    return _miniResidentLayout;
}
/* exitResidentLayoutAnimated: is deliberately NOT implemented here.
 * Full original 0x21dfc..0x22a50 reaches protected aperture resolver at 0x22014;
 * see REPORT. Do not replace that path with a generic host call or empty body.
 */
@end

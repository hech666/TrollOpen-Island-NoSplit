#import "TOREIslandManagerCleanup.h"
#import "TOREIslandDiagnostics.h"
#import <dispatch/dispatch.h>

// 0x29a48: no section means nonpersistent; preserve selection lookup order.
BOOL TOREPresentationOriginal_29a48(id request) {
    id section = TORECleanupOriginal_30954(request);
    if (![section length]) return NO;
    id selected = TORECleanupOriginal_31efc(@"TOJBNotificationPersistentApplications");
    return [selected containsObject:section];
}
id TOREPresentationOriginal_29fa4(id request, id identifier) {
    id section = TORECleanupOriginal_30954(request);
    if ([section length]) return [NSString stringWithFormat:@"app:%@", section];
    if ([identifier length]) return [NSString stringWithFormat:@"request:%@", identifier];
    return @"request:unknown";
}
// 0x28a78: nil never matches nil; pointer identity precedes helper reads.
static BOOL TORECleanupRequestsMatch(id left, id right) {
    if (!left || !right) return NO;
    if (left == right) return YES;
    id a = TORECleanupOriginal_30c48(left);
    id b = TORECleanupOriginal_30c48(right);
    if ([a length] && [b length] && [a isEqualToString:b]) return YES;
    id sectionA = TORECleanupOriginal_30954(left);
    id sectionB = TORECleanupOriginal_30954(right);
    return [sectionA length] && [sectionB length] && [sectionA isEqualToString:sectionB] &&
           [a length] && [b length] && [a isEqualToString:b];
}

@implementation TOREIslandManagerState (TORECleanup)
// 0x26f9c..0x271e0: snapshot before invalidation; no extra assertion loop.
- (void)invalidateAllTransientElementsWithReason:(id)reason {
    NSArray *elements = [[self.activeElementsByIdentifier allValues] copy];
    for (id element in elements) [self invalidateElement:element reason:reason];
    [self.activeElementsByIdentifier removeAllObjects];
    [self.activeAssertionsByIdentifier removeAllObjects];
    self.currentElement = nil;
    self.currentAssertion = nil;
    self.currentRequestIdentifier = nil;
}

// 0x271e0..0x276ec: original diagnostic helper remains explicit, not faked.
- (void)invalidateElement:(id)element reason:(id)reason {
    id diagnosticReason = reason ?: @"<nil>";
    TOREIslandOriginalElementDiagnostic_0x1d8a4(@"manager.invalidateElement.begin", element,
        @{@"reason": diagnosticReason, @"isCurrent": @(element == self.currentElement)});
    if (!element) {
        TOREProviderDiagnostic(@"manager.invalidateElement.skipNil", nil);
        return;
    }
    if (element == self.currentElement) {
        [self invalidateCurrentWithReason:reason];
        return;
    }
    id key = [element residentGroupIdentifier];
    NSMutableDictionary *elements;
    NSMutableDictionary *assertions;
    if ([key length] && self.persistentElementsByIdentifier[key] == element) {
        elements = self.persistentElementsByIdentifier;
        assertions = self.persistentAssertionsByIdentifier;
    } else {
        elements = self.activeElementsByIdentifier;
        assertions = self.activeAssertionsByIdentifier;
    }
    if (![key length] || elements[key] != element) {
        // allKeysForObject: uses object equality; do not turn this fallback into
        // a manual pointer-identity scan or sort its Foundation enumeration order.
        key = [[elements allKeysForObject:element] firstObject];
    }
    if (![key length]) {
        NSLog(@"[NotificationIsland] could not find persistent assertion for element=%@ reason=%@", element, reason);
        return;
    }
    id assertion = assertions[key];
    [elements removeObjectForKey:key];
    [assertions removeObjectForKey:key];
    [self invalidateAssertion:assertion reason:reason];
    TOREProviderDiagnostic(@"manager.invalidateElement.end", @{
        @"element": [NSString stringWithFormat:@"%p", (__bridge void *)element],
        @"identifier": key, @"reason": diagnosticReason,
        @"assertion": assertion ? [NSString stringWithFormat:@"%p", (__bridge void *)assertion] : @"<nil>"
    });
}

// 0x276ec..0x27e2c, dispatch callback 0x27e2c..0x27e88.
- (void)invalidateAllPersistentElementsWithReason:(id)reason {
    if (!NSThread.isMainThread) {
        __weak TOREIslandManagerState *weakSelf = self;
        id reasonCopy = [reason copy];
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf invalidateAllPersistentElementsWithReason:reasonCopy];
        });
        return;
    }
    NSArray *elements = [[self.persistentElementsByIdentifier allValues] copy];
    NSArray *assertionKeys = [[self.persistentAssertionsByIdentifier allKeys] copy];
    id diagnosticReason = reason ?: @"<nil>";
    TOREProviderDiagnostic(@"manager.invalidateAllPersistent.begin", @{
        @"elementCount": @(elements.count), @"assertionCount": @(assertionKeys.count),
        @"reason": diagnosticReason
    });
    for (id element in elements) [self invalidateElement:element reason:reason];
    // A second pass handles assertions without a corresponding element. It uses
    // the original key snapshot but rereads the live dictionary for each key.
    for (id key in assertionKeys) {
        id assertion = self.persistentAssertionsByIdentifier[key];
        if (assertion) {
            [self.persistentAssertionsByIdentifier removeObjectForKey:key];
            [self.persistentElementsByIdentifier removeObjectForKey:key];
            [self invalidateAssertion:assertion reason:reason];
        }
    }
    [self.persistentElementsByIdentifier removeAllObjects];
    [self.persistentAssertionsByIdentifier removeAllObjects];
    TOREProviderDiagnostic(@"manager.invalidateAllPersistent.end", @{
        @"elementCount": @(self.persistentElementsByIdentifier.count),
        @"assertionCount": @(self.persistentAssertionsByIdentifier.count),
        @"reason": diagnosticReason
    });
    // Original does not increment generation or unconditionally clear current.
}

// 0x282f8..0x28a78. No synthetic main-queue hop. Single requests are
// accepted too (0x288fc); only the original three collection classes enumerate.
// NSLog and its residentKey getter reads are diagnostics-only and omitted.
- (void)invalidateElementsForClearedNotificationRequests:(id)requests reason:(id)reason {
    if (!requests) return;
    NSMutableArray *cleared = [NSMutableArray array];
    if ([requests isKindOfClass:NSSet.class] ||
        [requests isKindOfClass:NSArray.class] ||
        [requests isKindOfClass:NSOrderedSet.class]) {
        for (id request in requests) if (request) [cleared addObject:request];
    } else {
        [cleared addObject:requests];
    }
    if (!cleared.count) return;
    NSArray *persistent = [[self.persistentElementsByIdentifier allValues] copy];
    for (id<TORECleanupElement> element in persistent) {
        for (id request in cleared) {
            if (TORECleanupRequestsMatch([element notificationRequest], request)) {
                [self invalidateElement:element reason:reason];
                break;
            }
        }
    }
    NSArray *active = [[self.activeElementsByIdentifier allValues] copy];
    for (id<TORECleanupElement> element in active) {
        for (id request in cleared) {
            if (TORECleanupRequestsMatch([element notificationRequest], request)) {
                [self invalidateElement:element reason:reason];
                break;
            }
        }
    }
    id<TORECleanupElement> current = (id)self.currentElement;
    for (id request in cleared) {
        if (TORECleanupRequestsMatch([current notificationRequest], request)) {
            [self invalidateCurrentWithReason:reason];
            break;
        }
    }
}
@end

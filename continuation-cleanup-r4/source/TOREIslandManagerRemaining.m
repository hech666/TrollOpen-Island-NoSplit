#import "TOREIslandManagerRemaining.h"

// 0x28ec4..0x29a48: full filter body, not a return-NO partial policy.
BOOL TOREPresentationOriginal_28ec4(id request) {
    NSMutableArray *blockedIdentifiers = [NSMutableArray array];
    id selectedEvents = TORECleanupOriginal_3153c();
    for (id event in selectedEvents) {
        // Original rereads the singleton accessor for EACH selected event.
        id table = TORECleanupOriginal_31c68();
        for (id entry in table) {
            if ([entry[@"eventID"] isEqual:event]) {
                id identifiers = entry[@"identifiers"] ?: @[];
                for (id identifier in identifiers) {
                    if ([identifier length] && ![blockedIdentifiers containsObject:identifier]) {
                        [blockedIdentifiers addObject:identifier];
                    }
                }
                break; // only first matching event-table entry, even if empty
            }
        }
    }
    if ([blockedIdentifiers count]) {
        NSMutableArray *requestIdentifiers = [NSMutableArray array];
        void (^append)(id) = ^(id candidate) { // shared block 0x31e7c
            id string = TOREIslandNonemptyString(candidate);
            if ([string length] && ![requestIdentifiers containsObject:string]) {
                [requestIdentifiers addObject:string];
            }
        };
        // Constant object 0x13f8d0, exact original order.
        for (id key in @[@"eventIdentifier", @"eventID", @"notificationIdentifier",
                        @"notificationID", @"requestIdentifier", @"requestID",
                        @"publisherBulletinID", @"bulletinID", @"recordID"]) {
            append(TOREPresentationOriginal_205d0(request, key));
        }
        id bulletin = TOREPresentationOriginal_205d0(request, @"bulletin");
        // Constant object 0x13f8e8.
        for (id key in @[@"eventIdentifier", @"eventID", @"publisherBulletinID",
                        @"bulletinID", @"recordID"]) {
            append(TOREPresentationOriginal_205d0(bulletin, key));
        }
        // 0x293a8..0x294c0: userNotification MUST be read twice, not cached.
        id directContent = TOREPresentationOriginal_205d0(request, @"content");
        id firstSlot = directContent ?: [NSNull null];
        id firstNotification = TOREPresentationOriginal_205d0(request, @"userNotification");
        id firstContent = TOREPresentationOriginal_205d0(firstNotification, @"content");
        id secondSlot = firstContent ?: [NSNull null];
        id secondNotification = TOREPresentationOriginal_205d0(request, @"userNotification");
        id nestedRequest = TOREPresentationOriginal_205d0(secondNotification, @"request");
        id nestedContent = TOREPresentationOriginal_205d0(nestedRequest, @"content");
        id thirdSlot = nestedContent ?: [NSNull null];
        NSArray *contents = @[firstSlot, secondSlot, thirdSlot];
        for (id content in contents) {
            if (content == [NSNull null]) continue; // pointer test, not isEqual:
            // Constant object 0x13f900.
            for (id key in @[@"categoryIdentifier", @"threadIdentifier", @"targetContentIdentifier"]) {
                append(TOREPresentationOriginal_205d0(content, key));
            }
        }
        for (id identifier in requestIdentifiers) {
            if ([blockedIdentifiers containsObject:identifier]) return YES;
        }
    }
    // 0x2975c..0x297cc: always reach blocked-app policy after NO event hit,
    // including when the event selection or its identifier expansion is empty.
    id section = TORECleanupOriginal_30954(request);
    if (![section length]) return NO;
    id blockedApplications = TORECleanupOriginal_31efc(@"TOJBNotificationIslandBlockedApplications");
    return [blockedApplications containsObject:section];
}

@implementation TOREIslandManagerState (TORERemaining)
// 0x28c4c: key snapshot, but element and request are read live in original order.
// No thread hop, generation update, assertion sweep or isValid policy is added.
- (void)prunePersistentElements {
    NSArray *keys = [[self.persistentElementsByIdentifier allKeys] copy];
    for (id key in keys) {
        id<TORERemainingElement> element = self.persistentElementsByIdentifier[key];
        id firstRequest = [element notificationRequest];
        BOOL remove = TOREPresentationOriginal_28ec4(firstRequest);
        if (!remove) {
            id secondRequest = [element notificationRequest]; // deliberately reread
            remove = !TOREPresentationOriginal_29a48(secondRequest);
        }
        if (remove) {
            [self invalidateElement:element reason:@"notification persistence selection changed"];
        }
    }
}

// 0x29ae8: allValues array itself, NOT an added copy; first match only.
// Pure begin/end diagnostics are intentionally omitted. No main-queue dispatch.
- (void)invalidateTestResident {
    NSString *testIdentifier = @"notificationisland-test-notification-persistent";
    id group = TOREPresentationOriginal_29fa4(nil, testIdentifier);
    id matched = nil;
    for (id<TORERemainingElement> element in [self.persistentElementsByIdentifier allValues]) {
        if ([[element residentGroupIdentifier] isEqualToString:group] ||
            [[element residentKey] isEqualToString:testIdentifier]) {
            matched = element;
            break;
        }
    }
    if (matched) {
        [self invalidateElement:matched reason:@"persistent notification test stopped"];
        return; // original skips current fallback when a persistent match exists
    }
    if ([self.currentRequestIdentifier isEqualToString:testIdentifier]) {
        [self invalidateCurrentWithReason:@"persistent notification test stopped"];
    }
}

// 0x2dbc4: dismiss never tears down a persistent entry, even if active also exists.
- (void)dismissRequest:(id<TORERemainingRequest>)request {
    if (!request) return;
    id identifier = TOREIslandNonemptyString([request notificationIdentifier]);
    id group = TOREPresentationOriginal_29fa4(request, identifier);
    if (self.persistentElementsByIdentifier[group]) return;
    id active = self.activeElementsByIdentifier[group];
    if (active) [self invalidateElement:active reason:@"notification dismissed"];
}
@end

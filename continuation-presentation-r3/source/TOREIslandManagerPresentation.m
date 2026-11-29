#import "TOREIslandManagerPresentation.h"

static BOOL TOREPresentationLandscapeDisabled(BOOL resident) { // 0x2a988
    NSUInteger orientation = (NSUInteger)TOREPresentationOriginal_322d0();
    if (orientation - (NSUInteger)3 > (NSUInteger)1) return NO;
    id preference = TOREIslandCopyPreference(resident ?
        @"notificationPersistentIslandDisableLandscape" : @"notificationIslandDisableLandscape");
    return [preference respondsToSelector:@selector(boolValue)] ? [preference boolValue] : NO;
}

static NSString *TOREPresentationTimeString(id request) { // 0x2ab7c
    NSDate *date = nil;
    for (id key in @[@"timestamp", @"date", @"creationDate"]) { // 0x13f948
        id candidate = TOREPresentationOriginal_205d0(request, key);
        if ([candidate isKindOfClass:[NSDate class]]) { date = candidate; break; }
    }
    if (!date) date = [NSDate date];
    NSDateFormatter *formatter = [NSDateFormatter new];
    [formatter setLocale:[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"]];
    [formatter setDateFormat:@"HH:mm"];
    return [formatter stringFromDate:date];
}

@implementation TOREIslandManagerState (TOREPresentationR3)

- (void)showTitle:(id)title message:(id)message icon:(id)icon appName:(id)name time:(id)time
           style:(long long)style requestIdentifier:(id)identifier resident:(BOOL)resident
 notificationViewController:(id)controller notificationRequest:(id)request
      completion:(TOREIslandPresentationCompletion)completion { // 0x2b2c0
    if (TOREPresentationLandscapeDisabled(resident) ||
        !TOREPresentationOriginal_21370(resident ? @"resident.show" : @"notification.show",
                                       [identifier length] ? identifier : @"notification")) {
        if (completion) completion(NO);
        return;
    }
    id residentGroup = resident ? TOREPresentationOriginal_29fa4(request, identifier) : nil;
    dispatch_block_t present = ^{ // original block invoke 0x2b694
        unsigned long long generation = 0;
        if (resident) {
            generation = [self beginResidentPresentationForGroup:residentGroup];
            id previous = self.persistentElementsByIdentifier[residentGroup];
            if (previous) [self invalidateElement:previous
                reason:@"updated by newer notification from the same App"];
        } else {
            id group = TOREPresentationOriginal_29fa4(request, identifier);
            id previous = self.persistentElementsByIdentifier[group];
            if (previous) [self invalidateElement:previous
                reason:@"replaced by newer notification from the same App"];
            id active = self.activeElementsByIdentifier[group];
            if (active) [self invalidateElement:active
                reason:@"updated by newer notification from the same App"];
        }
        id currentGroup = resident ? residentGroup : TOREPresentationOriginal_29fa4(request, identifier);
        if (self.currentElement && [[self.currentElement residentGroupIdentifier]
                                   isEqualToString:currentGroup]) {
            [self invalidateCurrentWithReason:resident ?
                @"replaced by same-App resident notification" :
                @"replaced by same-App TrollOpen notification"];
        }
        [self presentTitle:title message:message icon:icon appName:name time:time style:style
          requestIdentifier:identifier resident:resident notificationViewController:controller
        notificationRequest:request residentGeneration:generation attempt:0 completion:completion];
    };
    if ([NSThread isMainThread]) present();
    else dispatch_async(dispatch_get_main_queue(), present);
}

- (void)presentTitle:(id)title message:(id)message icon:(id)icon appName:(id)name time:(id)time
              style:(long long)style requestIdentifier:(id)identifier resident:(BOOL)resident
 notificationViewController:(id)notificationController notificationRequest:(id)request
 residentGeneration:(unsigned long long)generation attempt:(unsigned long long)attempt
         completion:(TOREIslandPresentationCompletion)completion { // 0x2ba94
    void *caller = ptrauth_strip(__builtin_return_address(0), ptrauth_key_return_address);
    if (TOREPresentationLandscapeDisabled(resident) ||
        !TOREPresentationOriginal_21370(resident ? @"resident.present" : @"notification.present",
                                       [identifier length] ? identifier : @"notification")) {
        if (completion) completion(NO);
        return;
    }
    id application = [UIApplication sharedApplication];
    // 0x2bbcc..0x2bda0: preserve the actual protected lookup inputs.
    TOREPresentationProtectedReference reference;
    reference = TOREPresentationOriginal_7a764(UINT64_C(0xd2a41e7b90c35618),
        UINT64_C(0x4f8c2b17e6a0d935), 0xd2, 0, caller);
    Class applicationClass = TOREPresentationOriginal_7a924(&reference);
    reference = TOREPresentationOriginal_7a764(UINT64_C(0xd2a41e7b90c35618),
        UINT64_C(0x4f8c2b17e6a0d935), 0xd2, 0, caller);
    SEL controllerSelector = TOREPresentationOriginal_7a9f0(&reference);
    reference = TOREPresentationOriginal_7a764(UINT64_C(0xb7e0932c5a1468fd),
        UINT64_C(0x1c6d84f0a2b9357e), 0xd3, 0, caller);
    Class controllerClass = TOREPresentationOriginal_7a924(&reference);
    reference = TOREPresentationOriginal_7a764(UINT64_C(0xb7e0932c5a1468fd),
        UINT64_C(0x1c6d84f0a2b9357e), 0xd3, 0, caller);
    SEL registrationSelector = TOREPresentationOriginal_7a9f0(&reference);
    reference = TOREPresentationOriginal_7a764(UINT64_C(0x8a51d6f30c2e947b),
        UINT64_C(0xe49b1072c8f563ad), 0xd4, 0, caller);
    Class providedElementClass = TOREPresentationOriginal_7a924(&reference);
    reference = TOREPresentationOriginal_7a764(UINT64_C(0x8a51d6f30c2e947b),
        UINT64_C(0xe49b1072c8f563ad), 0xd4, 0, caller);
    SEL serverElementSelector = TOREPresentationOriginal_7a9f0(&reference);
    Class elementClass = (__bridge Class)(void *)&TOREOriginalDIMiniElementSymbol;
    if (!applicationClass || !controllerClass || !providedElementClass ||
        !controllerSelector || !registrationSelector || !serverElementSelector ||
        ![application isKindOfClass:applicationClass] ||
        ![elementClass isSubclassOfClass:providedElementClass]) {
        if (completion) completion(NO);
        return;
    }
    id residentGroup = resident ? TOREPresentationOriginal_29fa4(request, identifier) : nil;
    if (resident && ![self isCurrentResidentPresentationGeneration:generation forGroup:residentGroup]) {
        if (completion) completion(NO);
        return;
    }
    // 0x2c0d8: original dynamic system-controller getter, selector NOT guessed.
    id controller = ((id (*)(id, SEL))objc_msgSend)(application, controllerSelector);
    if (!controller || ![controller isKindOfClass:controllerClass]) {
        // 0x2c29c: attempts 0..9 retry after 250,000,000 ns; attempt 10 fails.
        if (attempt <= 9) {
            __weak TOREIslandManagerState *weakSelf = self;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, INT64_C(250000000)),
                dispatch_get_main_queue(), ^{ // 0x2d1e0: nil self is NOT a synthetic completion
                    TOREIslandManagerState *strongSelf = weakSelf;
                    [strongSelf presentTitle:title message:message icon:icon appName:name time:time
                        style:style requestIdentifier:identifier resident:resident
                        notificationViewController:notificationController notificationRequest:request
                        residentGeneration:generation attempt:attempt + 1 completion:completion];
                });
        } else if (completion) completion(NO);
        return;
    }
    Class identifierClass = (__bridge Class)(void *)&TOREOriginalDIMiniIdentifierSymbol;
    id identifying = [(id<TOREIslandPresentationIdentifier>)[identifierClass alloc]
        initWithElementIdentifier:[NSString stringWithFormat:@"element-%@", identifier]];
    id<TOREIslandPresentationElement> element = [(id<TOREIslandPresentationElement>)[elementClass alloc]
        initWithTitle:title message:message icon:icon appName:name time:time style:style
        identifier:identifying notificationViewController:notificationController notificationRequest:request];
    if (!element || ![element respondsToSelector:serverElementSelector]) {
        if (completion) completion(NO);
        return;
    }
    if (resident && ![self isCurrentResidentPresentationGeneration:generation forGroup:residentGroup]) {
        if (completion) completion(NO); // 0x2c968: drop unregistered stale element
        return;
    }
    [element setResident:resident];
    [element setResidentKey:[identifier copy]];
    [element setResidentGroupIdentifier:resident ? [residentGroup copy] :
        [TOREPresentationOriginal_29fa4(request, identifier) copy]];
    // Provider/view/back-reference reads used only for omitted diagnostics.
    if (![controller respondsToSelector:registrationSelector]) {
        if (completion) completion(NO);
        return;
    }
    // 0x2c60c: REAL registration message; sends element itself as the sole arg.
    id<TOREIslandPresentationAssertion> assertion =
        ((id (*)(id, SEL, id))objc_msgSend)(controller, registrationSelector, element);
    if (!assertion) {
        if (completion) completion(NO);
        return;
    }
    if (resident && ![self isCurrentResidentPresentationGeneration:generation forGroup:residentGroup]) {
        [self invalidateAssertion:assertion reason:@"resident notification superseded during registration"];
        if (completion) completion(NO);
        return;
    }
    if (resident) {
        self.persistentElementsByIdentifier[residentGroup] = element;
        self.persistentAssertionsByIdentifier[residentGroup] = assertion;
        if ([assertion respondsToSelector:@selector(addInvalidationBlock:)]) {
            __weak TOREIslandManagerState *weakSelf = self;
            __weak id weakAssertion = assertion;
            id group = [residentGroup copy];
            [assertion addInvalidationBlock:^{ // 0x2d380
                TOREIslandManagerState *manager = weakSelf;
                id invalidated = weakAssertion;
                if (manager && invalidated &&
                    manager.persistentAssertionsByIdentifier[group] == invalidated) {
                    [manager.persistentAssertionsByIdentifier removeObjectForKey:group];
                    [manager.persistentElementsByIdentifier removeObjectForKey:group];
                }
            }];
        }
        double duration = TOREIslandDisplayDuration();
        __weak TOREIslandManagerState *weakSelf = self;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(duration * NSEC_PER_SEC)),
            dispatch_get_main_queue(), ^{ // 0x2d538
                TOREIslandManagerState *manager = weakSelf;
                if ([manager isCurrentResidentPresentationGeneration:generation forGroup:residentGroup] &&
                    manager.persistentElementsByIdentifier[residentGroup] == element &&
                    [element canEnterResidentLayout]) {
                    if (TOREPresentationOriginal_21370(@"resident.layout", identifier ?: @"resident")) {
                        [element enterResidentLayoutAnimated:YES];
                    } else {
                        [manager invalidateElement:element reason:@"dynamic island core lease unavailable"];
                    }
                }
            });
    } else {
        id group = [element residentGroupIdentifier];
        self.activeElementsByIdentifier[group] = element;
        self.activeAssertionsByIdentifier[group] = assertion;
        if ([assertion respondsToSelector:@selector(addInvalidationBlock:)]) {
            __weak TOREIslandManagerState *weakSelf = self;
            __weak id weakAssertion = assertion;
            id capturedGroup = [group copy];
            [assertion addInvalidationBlock:^{ // 0x2d8b4
                TOREIslandManagerState *manager = weakSelf;
                id invalidated = weakAssertion;
                if (!manager || !invalidated ||
                    manager.activeAssertionsByIdentifier[capturedGroup] != invalidated) return;
                [manager.activeAssertionsByIdentifier removeObjectForKey:capturedGroup];
                [manager.activeElementsByIdentifier removeObjectForKey:capturedGroup];
                if ([[manager.currentElement residentGroupIdentifier] length] &&
                    [[manager.currentElement residentGroupIdentifier] isEqualToString:capturedGroup]) {
                    manager.currentElement = nil;
                    manager.currentAssertion = nil;
                    manager.currentRequestIdentifier = nil;
                }
            }];
        }
        self.currentElement = element;
        self.currentAssertion = assertion;
        self.currentRequestIdentifier = [identifier copy];
    }
    TOREPresentationOriginal_21534(element); // preserved BEFORE completion(YES)
    if (completion) completion(YES);
    if (!resident) { // transient timer is armed AFTER completion, not before
        double duration = TOREIslandDisplayDuration();
        __weak TOREIslandManagerState *weakSelf = self;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(duration * NSEC_PER_SEC)),
            dispatch_get_main_queue(), ^{ // 0x2dad0
                TOREIslandManagerState *manager = weakSelf;
                if (manager.activeElementsByIdentifier[[element residentGroupIdentifier]] == element) {
                    [manager invalidateElement:element reason:@"MiniIsland timeout"];
                }
            });
    }
}

- (void)showRequest:(id)request completion:(TOREIslandPresentationCompletion)completion { // 0x2a094
    [self showRequest:request notificationViewController:nil completion:completion];
}

- (void)showRequest:(id<TOREIslandPresentationRequest>)request
 notificationViewController:(id)controller
        completion:(TOREIslandPresentationCompletion)completion { // 0x2a0a0
    if (!request || TOREPresentationOriginal_28ec4(request)) {
        if (completion) completion(NO);
        return;
    }
    BOOL resident = TOREPresentationOriginal_29a48(request);
    if (TOREPresentationLandscapeDisabled(resident) || !TOREIslandNotificationEnabled()) {
        if (completion) completion(NO);
        return;
    }
    id gateIdentifier = TOREIslandNonemptyString([request notificationIdentifier]);
    if (!TOREPresentationOriginal_21370(resident ? @"resident.show" : @"notification.show",
        [gateIdentifier length] ? gateIdentifier : @"request")) {
        if (completion) completion(NO);
        return;
    }
    id<TOREIslandPresentationContent> content = [request content];
    id title = TOREIslandNonemptyString([content title]);
    id subtitle = TOREIslandNonemptyString([content subtitle]);
    id message = TOREIslandNonemptyString([content message]);
    id combinedMessage;
    if ([subtitle length] && [message length] && ![subtitle isEqualToString:message]) {
        combinedMessage = [NSString stringWithFormat:@"%@\n%@", subtitle, message];
    } else if ([subtitle length]) combinedMessage = subtitle;
    else combinedMessage = [message length] ? message : @" ";
    id icon = TOREPresentationOriginal_1eecc(request, controller);
    id identifier = TOREIslandNonemptyString([request notificationIdentifier]);
    if (![identifier length]) identifier = [NSString stringWithFormat:@"%p", (__bridge void *)request];

    // Original constant array 0x13f918, in this exact order.
    id applicationName = nil;
    id nameContent = [request content];
    for (id key in @[@"applicationName", @"appName", @"senderDisplayName"]) {
        applicationName = TOREPresentationOriginal_32388(nameContent, key);
        if ([applicationName length]) break;
    }
    if (![applicationName length]) {
        id section = TOREIslandNonemptyString([request sectionIdentifier]);
        Class proxyClass = NSClassFromString(@"LSApplicationProxy");
        SEL proxySelector = NSSelectorFromString(@"applicationProxyForIdentifier:");
        if ([section length] && [proxyClass respondsToSelector:proxySelector]) {
            id proxy = ((id (*)(id, SEL, id))objc_msgSend)(proxyClass, proxySelector, section);
            // Original constant array 0x13f930.
            for (id key in @[@"localizedName", @"applicationName", @"name"]) {
                applicationName = TOREPresentationOriginal_32388(proxy, key);
                if ([applicationName length]) break;
            }
        }
        if (![applicationName length]) {
            if ([section length]) {
                id last = [[section componentsSeparatedByString:@"."] lastObject];
                applicationName = [last length] ? last : @"通知";
            } else applicationName = @"通知";
        }
    }
    id time = TOREPresentationTimeString(request);
    long long style = TOREIslandStyle();
    [self showTitle:title message:combinedMessage icon:icon appName:applicationName time:time
        style:style requestIdentifier:identifier resident:resident notificationViewController:controller
        notificationRequest:request completion:completion];
}

- (void)showTestTitle:(id)title message:(id)message resident:(BOOL)resident
   requestIdentifier:(id)identifier { // 0x2af80
    if (!TOREPresentationOriginal_21370(resident ? @"resident.show" : @"notification.show",
        [identifier length] ? identifier : @"test")) return;
    if (!TOREIslandNotificationEnabled() || TOREPresentationLandscapeDisabled(resident)) return;
    id requestIdentifier = [identifier length] ? identifier : [[NSUUID UUID] UUIDString];
    id time = TOREPresentationTimeString(nil);
    long long style = TOREIslandStyle();
    [self showTitle:title message:message icon:nil appName:@"TrollOpen" time:time style:style
        requestIdentifier:requestIdentifier resident:resident notificationViewController:nil
        notificationRequest:nil completion:nil];
}

- (void)showTitle:(id)title message:(id)message { // 0x2b2b4
    [self showTestTitle:title message:message resident:NO requestIdentifier:nil];
}
@end

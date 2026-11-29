#import "DIMiniElement.h"
#import "TOREElementNativeHelpers.h"
#import <dispatch/dispatch.h>
/* Original global blocks remain explicit link boundaries, not empty callbacks. */
extern id TOREOriginalBlock_12c560;
extern id TOREOriginalBlock_12c580;
extern id TOREOriginalBlock_12c5a0;
extern void (^TOREOriginalBlock_12c5c0)(BOOL);
BOOL TOREElementNativeDefaultAction(id controller) { // 0x25390..0x25a38
    if (!controller) return NO;
    id request = [controller notificationRequest];
    if (request) {
        NSArray *identifiers = @[TOREOriginal_030954(request) ?: @"", TOREOriginal_030c48(request) ?: @""];
        BOOL replayKit = NO;
        for (NSString *identifier in identifiers) {
            NSString *lower = [identifier lowercaseString];
            if ([lower containsString:@"replaykit"] || [lower containsString:@"screenrecord"]) { replayKit = YES; break; }
        }
        if (replayKit && TOREOriginal_0306c4(controller)) return YES;
    }
    if (TOREOriginal_030f18(request)) {
        NSURL *url = TOREOriginal_030fec(request);
        UIApplication *application = [UIApplication sharedApplication];
        if (url && application && [application respondsToSelector:@selector(openURL:options:completionHandler:)]) {
            TOREOriginal_03085c();
            // 0x3126c: captured request/app/url; main-thread sync or main async.
            void (^launch)(void) = ^{
                TOREOriginal_0312bc(request);
                [application openURL:url options:@{} completionHandler:TOREOriginalBlock_12c5c0];
            };
            if ([NSThread isMainThread]) launch();
            else dispatch_async(dispatch_get_main_queue(), launch);
            return YES;
        }
    }
    id action = TOREOriginal_03073c(request);
    id destination = TOREOriginal_030774();
    id dispatcher = TOREOriginal_0307e8(destination);
    if (action && dispatcher && [dispatcher respondsToSelector:@selector(destination:executeAction:forNotificationRequest:requestAuthentication:withParameters:completion:)]) {
        TOREOriginal_03085c();
        [dispatcher destination:destination executeAction:action forNotificationRequest:request requestAuthentication:NO withParameters:nil completion:TOREOriginalBlock_12c560];
        return YES;
    }
    if (action && destination && [destination respondsToSelector:@selector(notificationViewController:executeAction:withParameters:completion:)]) {
        TOREOriginal_03085c();
        [destination notificationViewController:controller executeAction:action withParameters:nil completion:TOREOriginalBlock_12c580];
        return YES;
    }
    if (TOREOriginal_0306c4(controller)) return YES;
    if ([controller respondsToSelector:@selector(customContentRequestsDefaultAction:)]) {
        TOREOriginal_03085c();
        [controller customContentRequestsDefaultAction:nil];
        return YES;
    }
    id delegate = TOREOriginal_0308b4(controller, @selector(delegate));
    if (action && delegate && [delegate respondsToSelector:@selector(notificationViewController:executeAction:withParameters:completion:)]) {
        TOREOriginal_03085c();
        [delegate notificationViewController:controller executeAction:action withParameters:nil completion:TOREOriginalBlock_12c5a0];
        return YES;
    }
    return NO;
}

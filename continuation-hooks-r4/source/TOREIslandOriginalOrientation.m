#import "TOREIslandOriginalOrientation.h"
#import <objc/message.h>
#import <math.h>

// Real original external dependency (_jbroot import); required at strict link.
// No NULL-on-purpose shim or replacement root-path policy is supplied.
extern const char *jbroot(const char *path);

static NSArray<NSString *> *TORESharedStatePaths(void) { // 0x4753c
    const char *rooted = jbroot("/var/mobile/NotificationIsland/shared_state.plist");
    NSString *path = (rooted && rooted[0]) ? [NSString stringWithUTF8String:rooted] : nil;
    return path.length ? @[path] : @[];
}

// 0x394d4: shared-state synchronization called by init AND every orientation
// change. This is not a license gate. Preserve original keyboard defaults and
// sbLandscape write (omitting it would silently change the ctor's real work).
static void TOREWriteLandscapeState(BOOL landscape) {
    NSDictionary *newest = nil;
    NSDate *newestDate = nil;
    for (NSString *path in TORESharedStatePaths()) {
        NSDictionary *candidate = [NSDictionary dictionaryWithContentsOfFile:path];
        if (![candidate isKindOfClass:NSDictionary.class]) continue;
        id stamp = [[NSFileManager defaultManager] attributesOfItemAtPath:path error:NULL][NSFileModificationDate];
        if ([stamp isKindOfClass:NSDate.class]) {
            if (!newest || !newestDate || [stamp compare:newestDate] != NSOrderedAscending) {
                newest = candidate;
                newestDate = stamp;
            }
        } else if (!newest) newest = candidate;
    }
    NSMutableDictionary *state = [newest isKindOfClass:NSDictionary.class] ?
        [newest mutableCopy] : [NSMutableDictionary dictionary];
    state[@"sbLandscape"] = @(landscape);
    // The original makes a second mutable copy before normalization.
    NSMutableDictionary *normalized = [state isKindOfClass:NSDictionary.class] ?
        [state mutableCopy] : [NSMutableDictionary dictionary];
    id offsetValue = normalized[@"offsetKeyboard"];
    double offset = 60.0;
    if ([offsetValue respondsToSelector:@selector(doubleValue)]) {
        double value = [offsetValue doubleValue];
        if (isfinite(value) && value >= 0.0) offset = value;
    }
    normalized[@"offsetKeyboard"] = @(offset);
    id oldLandscape = normalized[@"sbLandscape"];
    normalized[@"sbLandscape"] = @([oldLandscape respondsToSelector:@selector(boolValue)] ?
                                    [oldLandscape boolValue] : NO);
    for (NSString *path in TORESharedStatePaths()) {
        if (!path.length) continue;
        NSString *directory = [path stringByDeletingLastPathComponent];
        if (directory.length && ![[NSFileManager defaultManager]
            createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:NULL]) continue;
        [normalized writeToFile:path atomically:YES];
    }
}

@protocol TOREOriginalSpringBoardOrientation <NSObject>
+ (id)sharedApplication;
- (void)addActiveOrientationObserver:(id)observer;
- (void)removeActiveOrientationObserver:(id)observer;
- (long long)activeInterfaceOrientation;
@end

@implementation NIOrientationService
+ (instancetype)sharedInstance { // 0x39340, block 0x393e0
    static NIOrientationService *instance;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ instance = [[self alloc] init]; });
    return instance;
}
- (instancetype)init { // 0x3941c
    self = [super init];
    if (self) {
        _handlers = [NSMutableDictionary dictionary];
        [self TOJBMETHOD317];
        NSUInteger orientation = (NSUInteger)[self activeInterfaceOrientation];
        TOREWriteLandscapeState(orientation - (NSUInteger)3 < (NSUInteger)2);
    }
    return self;
}
- (id)springBoardApplication { // 0x39bd8
    Class cls = NSClassFromString(@"SpringBoard");
    id app = [(id<TOREOriginalSpringBoardOrientation>)cls sharedApplication];
    return [app isKindOfClass:cls] ? app : nil;
}
- (void)TOJBMETHOD317 { // 0x39c74
    if (_registeredAsObserver) return;
    id<TOREOriginalSpringBoardOrientation> app = [self springBoardApplication];
    if (app && [app respondsToSelector:@selector(addActiveOrientationObserver:)]) {
        [app addActiveOrientationObserver:self];
        _registeredAsObserver = YES;
    }
}
- (void)TOJBMETHOD109:(long long)orientation duration:(double)duration { // 0x39d0c
    // The original accepts 1..3 here, NOT the usual UIKit 1..4 range.
    if ((NSUInteger)orientation - (NSUInteger)1 > (NSUInteger)2)
        orientation = [self activeInterfaceOrientation];
    TOREWriteLandscapeState((NSUInteger)orientation - (NSUInteger)3 < (NSUInteger)2);
    if (!isfinite(duration) || duration < 0.0) duration = 0.0;
    NSArray *handlers = [_handlers allValues];
    for (TOREIslandOriginalOrientationHandler handler in handlers)
        if (handler) handler((NSInteger)orientation, duration);
}
- (void)activeInterfaceOrientationDidChangeToOrientation:(long long)orientation
                                willAnimateWithDuration:(double)duration
                                        fromOrientation:(long long)oldOrientation { // 0x39ec4
    (void)oldOrientation; // original tail branch forwards x2/d0 and ignores x3
    [self TOJBMETHOD109:orientation duration:duration];
}
- (void)activeInterfaceOrientationWillChangeToOrientation:(long long)orientation { // 0x39ec8
    (void)orientation; // genuine original ret; not a replacement implementation
}
- (void)TOJBMETHOD006:(TOREIslandOriginalOrientationHandler)handler forIdentifier:(id)identifier { // 0x39ecc
    if (!handler || !identifier) return;
    [self TOJBMETHOD317];
    _handlers[identifier] = [handler copy];
}
- (void)TOJBMETHOD126:(id)identifier { // 0x39fac
    if (identifier) [_handlers removeObjectForKey:identifier];
}
- (long long)activeInterfaceOrientation { // 0x3a010
    [self TOJBMETHOD317];
    id<TOREOriginalSpringBoardOrientation> app = [self springBoardApplication];
    return app && [app respondsToSelector:@selector(activeInterfaceOrientation)] ?
        [app activeInterfaceOrientation] : 1;
}
- (void)dealloc { // 0x3a094; ARC supplies super dealloc and .cxx_destruct
    if (_registeredAsObserver) {
        id<TOREOriginalSpringBoardOrientation> app = [self springBoardApplication];
        if (app && [app respondsToSelector:@selector(removeActiveOrientationObserver:)])
            [app removeActiveOrientationObserver:self];
    }
}
@end

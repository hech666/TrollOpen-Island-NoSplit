#ifndef TORE_ISLAND_ORIGINAL_ORIENTATION_H
#define TORE_ISLAND_ORIGINAL_ORIENTATION_H
#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>
/* Original NIOrientationService, class_t 0x152f40; NOT a made-up dependency.
 * This module supplies its real implementation. Constructor selectors are
 * handler removal/registration, not authorization BOOL-returning methods. */
typedef void (^TOREIslandOriginalOrientationHandler)(NSInteger orientation, double duration);
// Exact original protocol_t 0x1541d8, including its three-piece didChange selector.
@protocol SBUIActiveOrientationObserver <NSObject>
- (void)activeInterfaceOrientationDidChangeToOrientation:(long long)orientation
                                willAnimateWithDuration:(double)duration
                                        fromOrientation:(long long)oldOrientation;
- (void)activeInterfaceOrientationWillChangeToOrientation:(long long)orientation;
@end
@interface NIOrientationService : NSObject <SBUIActiveOrientationObserver> {
    NSMutableDictionary *_handlers; // 0x08
    BOOL _registeredAsObserver;     // 0x10
}
+ (instancetype)sharedInstance;
- (id)springBoardApplication;
- (void)TOJBMETHOD317;
- (void)TOJBMETHOD109:(long long)orientation duration:(double)duration;
- (void)activeInterfaceOrientationDidChangeToOrientation:(long long)orientation
                                willAnimateWithDuration:(double)duration
                                        fromOrientation:(long long)oldOrientation;
- (void)activeInterfaceOrientationWillChangeToOrientation:(long long)orientation;
- (void)TOJBMETHOD006:(TOREIslandOriginalOrientationHandler)handler forIdentifier:(id)identifier;
- (void)TOJBMETHOD126:(id)identifier;
- (long long)activeInterfaceOrientation;
@end
#endif

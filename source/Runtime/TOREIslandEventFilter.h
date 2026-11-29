// Semantic reconstruction; not original source. ARC required.
#import <Foundation/Foundation.h>
FOUNDATION_EXPORT NSArray<NSDictionary *> *TOREIslandEventTable(void);
FOUNDATION_EXPORT NSArray<NSNumber *> *TOREIslandNormalizeBlockedEvents(id rawValue);
FOUNDATION_EXPORT NSArray<NSString *> *TOREIslandNormalizeApplicationList(id rawValue);
FOUNDATION_EXPORT NSArray<NSNumber *> *TOREIslandBlockedEvents(void);
FOUNDATION_EXPORT NSArray<NSString *> *TOREIslandApplicationsForKey(NSString *key);
// Call the original _shouldSuppressElement:allowsSuppressionForSystemChromeSuppression:
// FIRST, then supply its exact boolean result. This function only adds suppression.
FOUNDATION_EXPORT BOOL TOREIslandShouldSuppressNativeElement(id element, BOOL originalResult,
                                                    NSString *__autoreleasing *matchedIdentifier);

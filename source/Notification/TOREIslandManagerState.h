#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>

/* Recovered original-method subset, NOT a show/presentation backend.
 * Standalone renamed class: original NIIslandManager (0x152dd8).
 * No NIIslandElement/SAAssertion/SystemAperture class is implemented here.
 */

/* These selectors belong to real external objects. Declaration only.
 * NIIslandElement metadata: diagnosticResidentLayoutManuallyExpanded returns
 * _Bool; residentGroupIdentifier is an object/copy property.
 */
@protocol TOREIslandOriginalElementSelectors <NSObject>
- (BOOL)diagnosticResidentLayoutManuallyExpanded;
- (id)residentGroupIdentifier;
@end

@protocol TOREIslandOriginalAssertionSelectors <NSObject>
@optional
- (void)invalidateWithReason:(id)reason;
- (void)invalidate;
@end

/* Evidence-address labels, NOT recovered original C symbol names.
 * Intentionally unresolved; no weak, fallback, fake bridge or no-op body.
 * 0x13408: diagnostic(event, fields).
 * 0x1d8a4: diagnosticElement(event, element, fields).
 * Supply real original implementations when integrating; this unit alone
 * only supports syntax/object compilation, not a linked runnable backend.
 */
FOUNDATION_EXPORT void TOREIslandOriginalDiagnostic_0x13408(
    NSString *event, NSDictionary *fields);
FOUNDATION_EXPORT void TOREIslandOriginalElementDiagnostic_0x1d8a4(
    NSString *event, id element, NSDictionary *fields);

@interface TOREIslandManagerState : NSObject {
    /* Original arm64e layout, offsets relative to NSObject instance start. */
    id<TOREIslandOriginalElementSelectors> _currentElement;    // 0x08 NIIslandElement *
    id _currentAssertion;                                    // 0x10 SAAssertion *
    NSString *_currentRequestIdentifier;                    // 0x18
    unsigned long long _residentPresentationGeneration;      // 0x20
    NSMutableDictionary *_residentPresentationGenerationsByGroup; // 0x28
    NSMutableDictionary *_activeElementsByIdentifier;        // 0x30
    NSMutableDictionary *_activeAssertionsByIdentifier;      // 0x38
    NSMutableDictionary *_persistentElementsByIdentifier;    // 0x40
    NSMutableDictionary *_persistentAssertionsByIdentifier;  // 0x48
}
@property (nonatomic, retain) id<TOREIslandOriginalElementSelectors> currentElement;
@property (nonatomic, retain) id currentAssertion;
@property (nonatomic, copy) NSString *currentRequestIdentifier;
@property (nonatomic) unsigned long long residentPresentationGeneration;
@property (nonatomic, retain) NSMutableDictionary *residentPresentationGenerationsByGroup;
@property (nonatomic, retain) NSMutableDictionary *activeElementsByIdentifier;
@property (nonatomic, retain) NSMutableDictionary *activeAssertionsByIdentifier;
@property (nonatomic, retain) NSMutableDictionary *persistentElementsByIdentifier;
@property (nonatomic, retain) NSMutableDictionary *persistentAssertionsByIdentifier;

+ (id)sharedManager; // 0x2674c (+ once block at 0x26790)
- (id)manualExpandedResidentElement; // 0x268d0
- (void)invalidateAssertion:(id)assertion reason:(id)reason; // 0x26ac8
- (void)invalidateCurrentWithReason:(id)reason; // 0x26b80
- (unsigned long long)beginResidentPresentationForGroup:(id)group; // 0x27f08
- (BOOL)isCurrentResidentPresentationGeneration:(unsigned long long)generation
                                      forGroup:(id)group; // 0x281fc
@end

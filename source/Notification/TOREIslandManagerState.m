#import "TOREIslandManagerState.h"

@implementation TOREIslandManagerState
@synthesize currentElement = _currentElement;
@synthesize currentAssertion = _currentAssertion;
@synthesize currentRequestIdentifier = _currentRequestIdentifier;
@synthesize residentPresentationGeneration = _residentPresentationGeneration;
@synthesize residentPresentationGenerationsByGroup = _residentPresentationGenerationsByGroup;
@synthesize activeElementsByIdentifier = _activeElementsByIdentifier;
@synthesize activeAssertionsByIdentifier = _activeAssertionsByIdentifier;
@synthesize persistentElementsByIdentifier = _persistentElementsByIdentifier;
@synthesize persistentAssertionsByIdentifier = _persistentAssertionsByIdentifier;

+ (id)sharedManager {
    // 0x154768 object / 0x154770 once token; fixed class, NOT [self new].
    static TOREIslandManagerState *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [TOREIslandManagerState new]; // original fixed DIMiniIslandManager
        manager.residentPresentationGenerationsByGroup = [NSMutableDictionary dictionary];
        manager.activeElementsByIdentifier = [NSMutableDictionary dictionary];
        manager.activeAssertionsByIdentifier = [NSMutableDictionary dictionary];
        manager.persistentElementsByIdentifier = [NSMutableDictionary dictionary];
        manager.persistentAssertionsByIdentifier = [NSMutableDictionary dictionary];
    });
    return manager;
}

- (id)manualExpandedResidentElement {
    // 0x26910..0x26998: snapshot allValues, use its enumeration order.
    for (id<TOREIslandOriginalElementSelectors> element in
         [[self.persistentElementsByIdentifier allValues] copy]) {
        if ([element diagnosticResidentLayoutManuallyExpanded]) {
            return element;
        }
    }
    // 0x269cc..0x26a04 reads currentElement twice on the true branch.
    // Do not replace with a retained candidate returned from the first read.
    if ([self.currentElement diagnosticResidentLayoutManuallyExpanded]) {
        return self.currentElement;
    }
    return nil;
}

- (void)invalidateAssertion:(id)assertion reason:(id)reason {
    // 0x26b04 prefers invalidateWithReason:; never invokes both selectors.
    id<TOREIslandOriginalAssertionSelectors> target = assertion;
    if ([target respondsToSelector:@selector(invalidateWithReason:)]) {
        [target invalidateWithReason:reason];
    } else if ([target respondsToSelector:@selector(invalidate)]) {
        [target invalidate];
    }
    // nil / neither selector: original performs no invalidation, no success return.
    // No catch: external exceptions propagate through ARC cleanup.
}

- (void)invalidateCurrentWithReason:(id)reason {
    id diagnosticReason = reason ?: @"<nil>";
    {
        // Preserve diagnostic property reads and their order before state snapshot.
        id diagnosticElement = self.currentElement;
        id assertionPresence = self.currentAssertion;
        id assertionText = @"<nil>";
        if (assertionPresence) {
            assertionText = [NSString stringWithFormat:@"%p",
                             (__bridge void *)self.currentAssertion];
        }
        id identifier = self.currentRequestIdentifier;
        TOREIslandOriginalElementDiagnostic_0x1d8a4(
            @"manager.invalidateCurrent.begin", diagnosticElement,
            @{@"reason": diagnosticReason,
              @"currentAssertion": assertionText,
              @"currentIdentifier": identifier ?: @"<nil>"});
    }

    // 0x26d08..0x26d40: fresh state reads AFTER the begin diagnostic.
    id<TOREIslandOriginalElementSelectors> element = self.currentElement;
    id assertion = self.currentAssertion;
    id group = [element residentGroupIdentifier];
    // 0x26d44 length gate; 0x26d70 pointer identity (not isEqual:).
    // NO request:unknown normalization in this method.
    if ([group length] && self.activeElementsByIdentifier[group] == element) {
        [self.activeElementsByIdentifier removeObjectForKey:group];
        [self.activeAssertionsByIdentifier removeObjectForKey:group];
    }

    // 0x26dd8, 0x26de4, 0x26df0: clear all current pointers first.
    self.currentAssertion = nil;
    self.currentElement = nil;
    self.currentRequestIdentifier = nil;
    [self invalidateAssertion:assertion reason:reason]; // original nil reason preserved
    // Does not delete persistent maps or alter any presentation generation.
    TOREIslandOriginalDiagnostic_0x13408(@"manager.invalidateCurrent.end",
                                       @{@"reason": diagnosticReason});
}

- (unsigned long long)beginResidentPresentationForGroup:(id)group {
    id key = [group length] ? group : @"request:unknown";
    // Separate global and per-group counters. Unsigned additions wrap at 64 bits.
    self.residentPresentationGeneration = self.residentPresentationGeneration + 1ULL;
    NSUInteger previous = [self.residentPresentationGenerationsByGroup[key]
                           unsignedIntegerValue];
    NSUInteger generation = previous + (NSUInteger)1;
    self.residentPresentationGenerationsByGroup[key] =
        [NSNumber numberWithUnsignedInteger:generation];

    // 0x28010..0x280dc: log counts only; no actual replacement in this method.
    NSNumber *generationField = [NSNumber numberWithUnsignedInteger:generation];
    NSNumber *globalField = [NSNumber numberWithUnsignedInteger:
                            (NSUInteger)self.residentPresentationGeneration];
    NSNumber *countField = [NSNumber numberWithUnsignedInteger:
                           [self.persistentElementsByIdentifier count]];
    TOREIslandOriginalDiagnostic_0x13408(
        @"manager.beginResidentPresentation",
        @{@"generation": generationField,
          @"globalGeneration": globalField,
          @"group": key,
          @"requestCountBeforeReplacement": countField});
    return (unsigned long long)generation; // old group + 1, NOT globalGeneration
}

- (BOOL)isCurrentResidentPresentationGeneration:(unsigned long long)generation
                                      forGroup:(id)group {
    // 0x28228 normalization precedes zero-generation early-out.
    id key = [group length] ? group : @"request:unknown";
    if (generation == 0) {
        return NO;
    }
    return generation == [self.residentPresentationGenerationsByGroup[key]
                          unsignedIntegerValue];
}
@end

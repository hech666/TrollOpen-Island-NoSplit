#ifndef TORE_ISLAND_ORIGINAL_RESOLVER_H
#define TORE_ISLAND_ORIGINAL_RESOLVER_H
#import "TOREIslandManagerPresentation.h"

/* Address labels are source compatibility identifiers, not original exports.
 * The existing 32-byte reference layout and exact record keys are retained.
 * The implementation maps known records to real names; it has no device state,
 * acceptance byte, initialization gate, or licensing interface. Caller/PAC bits
 * remain opaque record payload and do not participate in the name lookup. */
FOUNDATION_EXPORT BOOL TOREPresentationOriginal_7ad4c(
    TOREPresentationProtectedReference *reference, NSString *__autoreleasing *outString);
FOUNDATION_EXPORT BOOL TOREPresentationOriginal_7aecc(
    TOREPresentationProtectedReference *reference, NSString *__autoreleasing *outString);
#endif

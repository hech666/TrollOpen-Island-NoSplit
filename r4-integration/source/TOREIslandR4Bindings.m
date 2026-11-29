#import "TOREIslandOriginalHelpers.h"
#import "TOREIslandOriginalResolver.h"
#import "TOREElementRemainingDependencies.h"
#import "TOREIslandPreferences.h"
#include <string.h>

// Each bridge below forwards to an actual recovered implementation. There are
// no unresolved-symbol suppressions, optional backends or success fallbacks.
extern BOOL TOREOriginal_021370(NSString *, id);
extern void TOREOriginal_021534(id);
extern long long TOREOriginal_01fc80(id);

id TOREPresentationOriginal_205d0(id object, id key) {
    return TOREOriginal_0205d0(object,key);
}
BOOL TOREPresentationOriginal_21370(NSString *event,id context) {
    return TOREOriginal_021370(event,context);
}
void TOREPresentationOriginal_21534(id element) { TOREOriginal_021534(element); }
id TORECleanupOriginal_30954(id request) { return TOREOriginal_030954(request); }
id TORECleanupOriginal_30c48(id request) { return TOREOriginal_030c48(request); }
id TORECleanupOriginal_31efc(NSString *key) { return TOREOriginal_031efc(key); }

BOOL TOREElementR4Original_021370(NSString *event,id context) {
    return TOREOriginal_021370(event,context);
}
id TOREElementR4Original_030358(NSString *key) { return TOREOriginal_030358(key); }
NSString *TOREElementR4Original_0263cc(id value) { return TOREIslandNonemptyString(value); }
id TOREElementR4Original_0205d0(id object,NSString *key) {
    return TOREOriginal_0205d0(object,key);
}
long long TOREElementR4Original_01fc80(id request) { return TOREOriginal_01fc80(request); }

_Static_assert(sizeof(TOREElementR4ProtectedReference)==sizeof(TOREPresentationProtectedReference),
               "the two recovered callers use the same original 32-byte record");
TOREElementR4ProtectedReference TOREElementR4Original_07a764(
        uint64_t a,uint64_t b,uint32_t token,uint32_t zero,void *caller) {
    TOREPresentationProtectedReference original=TOREPresentationOriginal_7a764(a,b,token,zero,caller);
    TOREElementR4ProtectedReference result;
    memcpy(&result,&original,sizeof(result));
    return result;
}
Class TOREElementR4Original_07a924(TOREElementR4ProtectedReference *reference) {
    if (!reference) return TOREPresentationOriginal_7a924(NULL);
    TOREPresentationProtectedReference original;
    memcpy(&original,reference,sizeof(original));
    return TOREPresentationOriginal_7a924(&original);
}
SEL TOREElementR4Original_07a9f0(TOREElementR4ProtectedReference *reference) {
    if (!reference) return TOREPresentationOriginal_7a9f0(NULL);
    TOREPresentationProtectedReference original;
    memcpy(&original,reference,sizeof(original));
    return TOREPresentationOriginal_7a9f0(&original);
}
// Original 0x2d19c copies the record, then calls the same Class resolver.
Class TOREElementR4Original_02d19c(TOREElementR4ProtectedReference *reference) {
    TOREPresentationProtectedReference original;
    // Original ldp q0,q1,[x0] is unconditional; caller supplies a valid record.
    memcpy(&original,reference,sizeof(original));
    return TOREPresentationOriginal_7a924(&original);
}

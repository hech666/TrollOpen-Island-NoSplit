#import "TOREIslandPreferences.h"
#import "TOREElementNativeHelpers.h"
#import "TOREIslandManagerPresentation.h"

// Namespace bindings to ALREADY reconstructed implementations. Not original
// exported names. No gate, resolver, split, orientation or host backend is faked.
NSString *TOREOriginal_0263cc(id value) {
    return TOREIslandNonemptyString(value); // original 0x263cc
}
long long TOREOriginal_030544(NSString *key, long long fallback) {
    // 0x3055c explicitly calls 0x30358 first: this takes a KEY, not a value.
    return TOREIslandActionForKey(key, (NSInteger)fallback);
}
id TOREPresentationOriginal_1eecc(id request, id controller) {
    return TOREElementResolveRequestIcon(request, controller);
}
id TOREPresentationOriginal_32388(id object, id key) {
    // Original 0x32398 -> 0x205d0, then 0x323a8 -> 0x263cc.
    // The safe-KVC helper itself remains a mandatory strong dependency.
    return TOREIslandNonemptyString(TOREOriginal_0205d0(object, key));
}

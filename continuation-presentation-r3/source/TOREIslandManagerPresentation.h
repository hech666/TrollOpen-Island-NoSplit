#import "TOREIslandManagerState.h"
#import "TOREIslandPreferences.h" // already recovered Runtime helper module, read-only reuse
#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <ptrauth.h>

/* Original presentation-method subset. No system/assertion class implementation.
 * Diagnostics intentionally omitted; business gates and message order retained.
 */
typedef void (^TOREIslandPresentationCompletion)(BOOL success);

@protocol TOREIslandPresentationElement <TOREIslandOriginalElementSelectors>
- (id)initWithTitle:(id)title message:(id)message icon:(id)icon appName:(id)name
              time:(id)time style:(long long)style identifier:(id)identifier
 notificationViewController:(id)controller notificationRequest:(id)request;
- (void)setResident:(BOOL)resident;
- (void)setResidentKey:(id)key;
- (void)setResidentGroupIdentifier:(id)group;
- (BOOL)canEnterResidentLayout;
- (void)enterResidentLayoutAnimated:(BOOL)animated;
@end
@protocol TOREIslandPresentationIdentifier <NSObject>
- (id)initWithElementIdentifier:(id)identifier;
@end
@protocol TOREIslandPresentationAssertion <NSObject>
- (void)addInvalidationBlock:(dispatch_block_t)block;
@end
@protocol TOREIslandPresentationRequest <NSObject>
- (id)notificationIdentifier;
- (id)sectionIdentifier;
- (id)content;
@end
@protocol TOREIslandPresentationContent <NSObject>
- (id)title;
- (id)subtitle;
- (id)message;
@end

/* Strong references to REAL original class symbols. Declaration-only aliases;
 * no fabricated superclass declaration and no replacement runtime class.
 */
extern const char TOREOriginalDIMiniElementSymbol __asm("_OBJC_CLASS_$_DIMiniElement");
extern const char TOREOriginalDIMiniIdentifierSymbol __asm("_OBJC_CLASS_$_DIMiniIdentifier");

/* Address labels below are not claims of original exported symbol names.
 * All unresolved interfaces are mandatory, never weak or success stubs.
 * 0x21370 is the original protected core-lease gate: DO NOT replace by YES.
 */
FOUNDATION_EXPORT BOOL TOREPresentationOriginal_21370(NSString *event, id identifier);
FOUNDATION_EXPORT void TOREPresentationOriginal_21534(id element);
FOUNDATION_EXPORT id TOREPresentationOriginal_29fa4(id request, id identifier);
FOUNDATION_EXPORT BOOL TOREPresentationOriginal_28ec4(id request);
FOUNDATION_EXPORT BOOL TOREPresentationOriginal_29a48(id request);
FOUNDATION_EXPORT id TOREPresentationOriginal_205d0(id object, id key);
FOUNDATION_EXPORT id TOREPresentationOriginal_1eecc(id request, id controller);
FOUNDATION_EXPORT id TOREPresentationOriginal_32388(id object, id key);
FOUNDATION_EXPORT NSInteger TOREPresentationOriginal_322d0(void);

/* Opaque 32-byte result, as observed in the x8 indirect-result ABI.
 * Protected class/selector resolver internals are NOT restored or bypassed.
 * Token values 0xd2/0xd3/0xd4 and original constants stay in the caller.
 */
typedef struct { uint64_t words[4]; } TOREPresentationProtectedReference;
FOUNDATION_EXPORT TOREPresentationProtectedReference TOREPresentationOriginal_7a764(
    uint64_t a, uint64_t b, uint32_t token, uint32_t zero, void *caller);
FOUNDATION_EXPORT Class TOREPresentationOriginal_7a924(TOREPresentationProtectedReference *reference);
FOUNDATION_EXPORT SEL TOREPresentationOriginal_7a9f0(TOREPresentationProtectedReference *reference);

@interface TOREIslandManagerState (TOREPresentationOriginalDependencies)
- (void)invalidateElement:(id)element reason:(id)reason;
@end
@interface TOREIslandManagerState (TOREPresentationR3)
- (void)showRequest:(id)request completion:(TOREIslandPresentationCompletion)completion;
- (void)showRequest:(id)request notificationViewController:(id)controller
        completion:(TOREIslandPresentationCompletion)completion;
- (void)showTestTitle:(id)title message:(id)message resident:(BOOL)resident requestIdentifier:(id)identifier;
- (void)showTitle:(id)title message:(id)message;
- (void)showTitle:(id)title message:(id)message icon:(id)icon appName:(id)name time:(id)time
           style:(long long)style requestIdentifier:(id)identifier resident:(BOOL)resident
 notificationViewController:(id)controller notificationRequest:(id)request
      completion:(TOREIslandPresentationCompletion)completion;
- (void)presentTitle:(id)title message:(id)message icon:(id)icon appName:(id)name time:(id)time
              style:(long long)style requestIdentifier:(id)identifier resident:(BOOL)resident
 notificationViewController:(id)controller notificationRequest:(id)request
 residentGeneration:(unsigned long long)generation attempt:(unsigned long long)attempt
         completion:(TOREIslandPresentationCompletion)completion;
@end

#pragma once
#import <UIKit/UIKit.h>
/* Original-address suffixes identify evidence, not linkable original exports.
 * Required strong imports: parent must bind recovered implementations; no
 * authorization success, generic backend or silent nil fallback is supplied.
 */
extern BOOL TOREElementR4Original_021370(NSString *scope, id context);
extern id TOREElementR4Original_030358(NSString *preferenceKey);
extern NSString *TOREElementR4Original_0263cc(id value);

#include <stdint.h>
/* Observed x8 indirect-result return of 32 opaque bytes. Do not decode tokens
 * here or replace a failed resolver with guessed class/selector strings. */
typedef struct { uint64_t words[4]; } TOREElementR4ProtectedReference;
extern TOREElementR4ProtectedReference TOREElementR4Original_07a764(
    uint64_t first, uint64_t second, uint32_t token, uint32_t zero, void *caller);
extern Class TOREElementR4Original_07a924(TOREElementR4ProtectedReference *reference);
extern SEL TOREElementR4Original_07a9f0(TOREElementR4ProtectedReference *reference);
extern Class TOREElementR4Original_02d19c(TOREElementR4ProtectedReference *reference);
extern id TOREElementR4Original_0205d0(id object, NSString *key);
extern long long TOREElementR4Original_01fc80(id request);

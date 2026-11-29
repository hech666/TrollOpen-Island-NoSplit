#pragma once
#import <UIKit/UIKit.h>

// Canonical address-named strong helpers, original arm64e virtual addresses.
FOUNDATION_EXPORT id TOREOriginal_0205d0(id object, NSString *key);
FOUNDATION_EXPORT id TOREOriginal_0308b4(id object, SEL selector);
FOUNDATION_EXPORT UIImage *TOREOriginal_02fee8(id object);
FOUNDATION_EXPORT UIImage *TOREOriginal_02ff1c(id object);
FOUNDATION_EXPORT UIImage *TOREOriginal_02ffd0(id object);
FOUNDATION_EXPORT NSString *TOREOriginal_030954(id request);
FOUNDATION_EXPORT NSString *TOREOriginal_030c48(id request);
FOUNDATION_EXPORT NSArray<NSString *> *TOREOriginal_031efc(NSString *preferenceKey);
FOUNDATION_EXPORT id TOREOriginal_030358(NSString *preferenceKey);
// Already strongly implemented by r3 integration: do not redefine here.
extern NSString *TOREOriginal_0263cc(id value);

FOUNDATION_EXPORT BOOL TOREOriginal_0306c4(id controller);
FOUNDATION_EXPORT id TOREOriginal_03073c(id request);
FOUNDATION_EXPORT id TOREOriginal_030774(void);
FOUNDATION_EXPORT id TOREOriginal_0307e8(id destination);
FOUNDATION_EXPORT void TOREOriginal_03085c(void);
FOUNDATION_EXPORT BOOL TOREOriginal_030f18(id request);
FOUNDATION_EXPORT NSURL *TOREOriginal_030fec(id request);
FOUNDATION_EXPORT void TOREOriginal_0312bc(id request);
// Original bss byte at154760. Integrator must bind any recovered readers to
// this same storage; the original delayed callback at308ac is a RET, not a reset.
FOUNDATION_EXPORT BOOL TOREOriginalGlobal_154760;
FOUNDATION_EXPORT BOOL TOREOriginal_012ed0(void); // actual shared-byte getter
FOUNDATION_EXPORT void TOREOriginal_03152c(void); // distinct reset, NOT timer callback

#pragma once
#import <Foundation/Foundation.h>

/* Strong address-labelled reconstructions; compile with ARC and blocks.
 * Shared preferences / event normalization / orientation cache remain in Runtime.
 */
FOUNDATION_EXPORT long long TOREOriginal_01fc80(id request);
FOUNDATION_EXPORT id TORECleanupOriginal_3153c(void);
FOUNDATION_EXPORT id TORECleanupOriginal_31c68(void);
FOUNDATION_EXPORT long long TOREPresentationOriginal_322d0(void);
FOUNDATION_EXPORT id TOREOriginalBlock_12c560;
FOUNDATION_EXPORT id TOREOriginalBlock_12c580;
FOUNDATION_EXPORT id TOREOriginalBlock_12c5a0;
FOUNDATION_EXPORT void (^TOREOriginalBlock_12c5c0)(BOOL);
/* The original block descriptor is v12@?0B8; preserve its BOOL parameter. */
FOUNDATION_EXPORT void (^TOREOriginalBlock_12c630)(BOOL);
FOUNDATION_EXPORT void TOREIslandOriginalDiagnostic_0x13408(NSString *event, NSDictionary *fields);
FOUNDATION_EXPORT void TOREIslandOriginalElementDiagnostic_0x1d8a4(NSString *event, id element, NSDictionary *fields);

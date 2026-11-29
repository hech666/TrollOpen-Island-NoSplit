#pragma once
#import <Foundation/Foundation.h>
// Implemented in DIMiniViewProvider.m from 0x1351c and 0x13408.
// The independent notification module has its own diagnostic sequence counter.
FOUNDATION_EXPORT NSString *TOREViewDescription(id object);
FOUNDATION_EXPORT void TOREProviderDiagnostic(NSString *event, NSDictionary *fields);

#pragma once
#import <UIKit/UIKit.h>
#include <stdint.h>
// Standalone preference snapshot. The 24-byte layout is retained for source ABI
// compatibility; +16 is reserved, always zero, and is not an authorization value.
typedef struct {
    uint32_t version;                 // +0
    uint8_t allowNotificationIsland;   // +4
    uint8_t allowResidentNotification; // +5
    uint8_t allowLyricsIsland;         // +6
    uint8_t allowInteraction;          // +7
    uint64_t maximumLyricsLength;      // +8
    uint64_t reserved;                 // +16
} TOREIslandOriginalCapabilityRecord;
_Static_assert(sizeof(TOREIslandOriginalCapabilityRecord)==24, "standalone capability record ABI");
extern uint32_t TORECoreOriginal_7c928(NSString *bundle, TOREIslandOriginalCapabilityRecord *record);
extern uint32_t TORECoreOriginal_7cd4c(NSString *bundle, TOREIslandOriginalCapabilityRecord *record);
extern uint32_t TORECoreOriginal_7cfe8(NSString *event, id context);
extern id TOREOriginal_0205d0(id object, id key);
extern BOOL TOREOriginal_021370(NSString *event, id context);
extern void TOREOriginal_021534(id element);

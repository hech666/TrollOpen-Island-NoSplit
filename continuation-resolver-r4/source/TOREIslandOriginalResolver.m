#import "TOREIslandOriginalResolver.h"
#include <stddef.h>
#include <stdint.h>

_Static_assert(sizeof(TOREPresentationProtectedReference) == 32, "original x8 result size");
_Static_assert(offsetof(TOREPresentationProtectedReference, words[3]) == 24, "caller offset");

/* Standalone record-to-name map. The 22 retained native feature records use
 * the recovered literal pairs/IDs and actual class/selector names. Removed
 * window-engine/function records are not part of this no-split build. This
 * table is an API mapping, not a device list or an authorization decision. */
static NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *
TOREStandaloneReferenceDictionary(void) {
    static NSDictionary *table;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ table = @{
        @"19c4a7e2f8603d5b:d5731b9e024ca68f:218:0": @{
            @"class": @"SAUIElementView",
            @"selector": @"setNeedsLayout",
        },
        @"21c8a5f4e73d906b:8e6b0392d4a17c5f:207:0": @{
            @"class": @"FCActivityManager",
        },
        @"48f2c19e7b6a0d35:b9d40a63e2f7815c:205:0": @{
            @"selector": @"captureScreenshot",
        },
        @"4c8f2a61d9b307e5:f1a56e803c2d947b:220:0": @{
            @"class": @"SBNotificationPresentableViewController",
            @"selector": @"_dismissPresentable:withReason:animated:userInfo:",
        },
        @"5e19c4a7f3028db6:c8b6712d0f4593ae:222:0": @{
            @"class": @"SBSystemApertureSceneElement",
            @"selector": @"elementIdentifier",
        },
        @"6b1d0f83a94c2e17:c3e59a02f7b841ad:201:0": @{
            @"class": @"SBUIFlashlightController",
        },
        @"6d2b9f40a8c517e3:b0517acd3e2968f4:214:0": @{
            @"class": @"SBSystemApertureSceneElement",
            @"selector": @"_frameInSceneContainerForView:",
        },
        @"72e5b1c904af386d:a8d260f31c7b549e:219:0": @{
            @"class": @"BNContentViewController",
            @"selector": @"_addPresentable:withTransitioningDelegate:incrementingTier:",
        },
        @"7e39b2c6d105a84f:a4f61e097bc83d20:209:0": @{
            @"class": @"LSApplicationProxy",
        },
        @"8a51d6f30c2e947b:e49b1072c8f563ad:212:0": @{
            @"class": @"SBSystemApertureProvidedContentElement",
            @"selector": @"elementIdentifier",
        },
        @"97b4e6d031ac8f25:c0f1739d5a62b84e:204:0": @{
            @"selector": @"initWithScreen:",
        },
        @"a4d6c2e8197b503f:0f83b7d25a6e194c:216:0": @{
            @"class": @"SBSystemApertureSceneElement",
            @"selector": @"setLayoutMode:reason:",
        },
        @"a7d392e14b806c5f:58c1f4b6e029d7a3:202:0": @{
            @"class": @"_SBDefaultScreenshotProvider",
        },
        @"b2d70e4a9c6138f5:065fa8c31e2b947d:221:0": @{
            @"class": @"SBSystemApertureViewController",
            @"selector": @"viewWillAppear:",
        },
        @"b7e0932c5a1468fd:1c6d84f0a2b9357e:211:0": @{
            @"class": @"SBSystemApertureController",
            @"selector": @"registerElement:",
        },
        @"c91e47b2d6038af5:58f0a4c71d2e963b:215:0": @{
            @"class": @"SBSystemApertureSceneElement",
            @"selector": @"preferredEdgeOutsetsForLayoutMode:suggestedOutsets:maximumOutsets:",
        },
        @"d2a41e7b90c35618:4f8c2b17e6a0d935:210:0": @{
            @"class": @"UIApplication",
            @"selector": @"systemApertureControllerForMainDisplay",
        },
        @"d6a13c7e90b54f28:35e8f0a1c49d762b:206:0": @{
            @"class": @"FBSystemService",
        },
        @"e4206b9ca51d7f38:1f8a3c74d60e2b95:203:0": @{
            @"selector": @"snapshotterForScreen:",
        },
        @"e7815b03c24d96af:3a6f0d9bc815427e:217:0": @{
            @"class": @"DILyricsDoubleScrollLabel",
            @"selector": @"setText:",
        },
        @"f0a75d3c18e69b42:6c29d8b1a403f75e:208:0": @{
            @"class": @"SBDeviceApplicationSceneHandle",
        },
        @"f3c8175a6e2b904d:27a96d01c4e538bf:213:0": @{
            @"class": @"SBSystemApertureViewController",
            @"selector": @"_primaryContainerView",
        },
    }; });
    return table;
}

/* 0x7adc4: lookup is formatted from words 0,1 plus the two 32-bit fields.
 * Word 3 (caller) is preserved in the record/copy but never enters this key.
 * No runtime class/selector is guessed or registered with fabricated names.
 */
static NSString *TOREStandaloneReferenceName(TOREPresentationProtectedReference *reference,
                                  NSString *kind) {
    if (!reference || reference->words[0] == 0 || reference->words[1] == 0 ||
        (uint32_t)reference->words[2] == 0 ||
        (uint32_t)(reference->words[2] >> 32) != 0) return nil;
    NSString *key = [NSString stringWithFormat:@"%016llx:%016llx:%u:%u",
        (unsigned long long)reference->words[0],
        (unsigned long long)reference->words[1],
        (unsigned int)(uint32_t)reference->words[2],
        (unsigned int)(uint32_t)(reference->words[2] >> 32)];
    return TOREStandaloneReferenceDictionary()[key][kind];
}

BOOL TOREPresentationOriginal_7ad4c(TOREPresentationProtectedReference *reference,
                                   NSString *__autoreleasing *outString) {
    NSString *value = TOREStandaloneReferenceName(reference, @"class");
    if (outString) *outString = value;
    return value.length != 0;
}

BOOL TOREPresentationOriginal_7aecc(TOREPresentationProtectedReference *reference,
                                   NSString *__autoreleasing *outString) {
    NSString *value = TOREStandaloneReferenceName(reference, @"selector");
    if (outString) *outString = value;
    return value.length != 0;
}

TOREPresentationProtectedReference TOREPresentationOriginal_7a764(
    uint64_t a, uint64_t b, uint32_t recordID, uint32_t zero, void *caller) {
    TOREPresentationProtectedReference result;
    result.words[0] = a;
    result.words[1] = b;
    /* Retain the record ID and flags at offsets 16 and 20. */
    result.words[2] = (uint64_t)recordID | ((uint64_t)zero << 32);
    result.words[3] = (uint64_t)(uintptr_t)caller;
    return result;
}

Class TOREPresentationOriginal_7a924(TOREPresentationProtectedReference *reference) {
    if (!reference || reference->words[0] == 0 || reference->words[1] == 0 ||
        (uint32_t)reference->words[2] == 0 ||
        (uint32_t)(reference->words[2] >> 32) != 0) return Nil;
    TOREPresentationProtectedReference copy = *reference;
    NSString *value = nil;
    BOOL found = TOREPresentationOriginal_7ad4c(&copy, &value);
    return found && value.length != 0 ? NSClassFromString(value) : Nil;
}

SEL TOREPresentationOriginal_7a9f0(TOREPresentationProtectedReference *reference) {
    if (!reference || reference->words[0] == 0 || reference->words[1] == 0 ||
        (uint32_t)reference->words[2] == 0 ||
        (uint32_t)(reference->words[2] >> 32) != 0) return NULL;
    TOREPresentationProtectedReference copy = *reference;
    NSString *value = nil;
    BOOL found = TOREPresentationOriginal_7aecc(&copy, &value);
    return found && value.length != 0 ? NSSelectorFromString(value) : NULL;
}

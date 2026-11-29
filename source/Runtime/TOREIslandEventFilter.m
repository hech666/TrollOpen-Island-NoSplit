#import "TOREIslandEventFilter.h"
#import "TOREIslandPreferences.h"
#import <objc/message.h>

// 0x31c68, once initializer 0x31e64 -> exact constant table.
NSArray<NSDictionary *> *TOREIslandEventTable(void) {
    return
#include "TOREIslandEventTable.inc"
    ;
}

// 0x31cac. Event 8 is an old alias for screen recording event 1.
static NSNumber *CanonicalEvent(NSInteger value) {
    if (value == 8) return @1;
    for (NSDictionary *row in TOREIslandEventTable())
        if ([row[@"eventID"] integerValue] == value) return @(value);
    return nil;
}

// 0x3153c: array, dictionary keys, or scalar; split commas/semicolons/CR/LF;
// ignore unknown entries, preserve first occurrence. Dictionary VALUES are ignored.
NSArray<NSNumber *> *TOREIslandNormalizeBlockedEvents(id raw) {
    if (!raw) return @[];
    NSArray *values = [raw isKindOfClass:NSArray.class] ? raw :
                     [raw isKindOfClass:NSDictionary.class] ? [raw allKeys] : @[raw];
    NSMutableArray *result = [NSMutableArray array];
    NSCharacterSet *separators = [NSCharacterSet characterSetWithCharactersInString:@",;\r\n"];
    NSCharacterSet *whitespace = NSCharacterSet.whitespaceAndNewlineCharacterSet;
    NSCharacterSet *notDigit = NSCharacterSet.decimalDigitCharacterSet.invertedSet;
    for (id value in values) {
        NSArray *parts = [value isKindOfClass:NSString.class] ?
                 [value componentsSeparatedByCharactersInSet:separators] : @[value];
        for (id item in parts) {
            NSNumber *number = nil;
            if ([item isKindOfClass:NSNumber.class]) number = CanonicalEvent([item integerValue]);
            else {
                NSString *original = TOREIslandNonemptyString(item);
                if (original.length) {
                    NSString *text = [original stringByTrimmingCharactersInSet:whitespace];
                    if ([text rangeOfCharacterFromSet:notDigit].location == NSNotFound)
                        number = CanonicalEvent(text.integerValue);
                    else {
                        for (NSDictionary *row in TOREIslandEventTable()) {
                            for (NSString *identifier in row[@"identifiers"] ?: @[]) {
                                if ([text caseInsensitiveCompare:identifier] == NSOrderedSame) {
                                    number = row[@"eventID"];
                                    break;
                                }
                            }
                            if (number) break;
                        }
                    }
                }
            }
            if (number && ![result containsObject:number]) [result addObject:number];
        }
    }
    return result;
}

// 0x31efc. Unlike events, application values accept only NSString or NSArray;
// reject dictionaries and non-string array members. Bundle IDs remain case-sensitive.
NSArray<NSString *> *TOREIslandNormalizeApplicationList(id raw) {
    if (!raw) return @[];
    NSArray *values = [raw isKindOfClass:NSArray.class] ? raw :
                     [raw isKindOfClass:NSString.class] ? @[raw] : @[];
    NSMutableArray *result = [NSMutableArray array];
    NSCharacterSet *split = [NSCharacterSet characterSetWithCharactersInString:@",;\r\n"];
    NSCharacterSet *trim = NSCharacterSet.whitespaceAndNewlineCharacterSet;
    for (id item in values) {
        if (![item isKindOfClass:NSString.class]) continue;
        for (NSString *part in [item componentsSeparatedByCharactersInSet:split]) {
            NSString *text = [part stringByTrimmingCharactersInSet:trim];
            if (text.length && ![result containsObject:text]) [result addObject:text];
        }
    }
    return result;
}
NSArray<NSNumber *> *TOREIslandBlockedEvents(void) {
    return TOREIslandNormalizeBlockedEvents(TOREIslandCopyPreference(@"TOJBNotificationIslandBlockedEvents"));
}
NSArray<NSString *> *TOREIslandApplicationsForKey(NSString *key) {
    return TOREIslandNormalizeApplicationList(TOREIslandCopyPreference(key));
}

// 0x32900. This is guarded object-valued messaging, not KVC or exception swallowing.
static NSString *StringProperty(id receiver, NSString *name) {
    SEL selector = NSSelectorFromString(name);
    if (!receiver || !selector || ![receiver respondsToSelector:selector]) return nil;
    return TOREIslandNonemptyString(((id (*)(id, SEL))objc_msgSend)(receiver, selector));
}

// Normal-return policy from 0x2f238..0x2f9a8; diagnostics omitted. The original IMP
// is evaluated by the caller first. No master-enabled check gates native event hiding.
BOOL TOREIslandShouldSuppressNativeElement(id element, BOOL originalResult,
                                         NSString *__autoreleasing *matchedIdentifier) {
    if (matchedIdentifier) *matchedIdentifier = nil;
    if (!element) return originalResult;
    id settings = nil;
    SEL sceneSelector = NSSelectorFromString(@"sceneClientSettings");
    if ([element respondsToSelector:sceneSelector])
        settings = ((id (*)(id, SEL))objc_msgSend)(element, sceneSelector);
    NSString *bundle = StringProperty(settings, @"SBUISA_associatedAppBundleIdentifier");
    if (bundle.length && [TOREIslandApplicationsForKey(@"TOJBNotificationIslandBlockedApplications")
                               containsObject:bundle]) {
        if (matchedIdentifier) *matchedIdentifier = [NSString stringWithFormat:@"app:%@",bundle];
        return YES;
    }
    NSArray *blocked = TOREIslandBlockedEvents();
    if (!blocked.count) return originalResult;
    NSString *elementID = StringProperty(element, @"elementIdentifier");
    for (NSNumber *event in blocked) {
        NSDictionary *row = nil;
        for (NSDictionary *candidate in TOREIslandEventTable())
            if ([candidate[@"eventID"] isEqual:event]) { row = candidate; break; }
        if (!row) continue;
        NSString *identifier = row[@"identifier"];
        BOOL matched = NO;
        if ([row[@"matchClientIdentifier"] boolValue]) {
            NSString *client = StringProperty(element, @"clientIdentifier");
            matched = client.length && [client rangeOfString:identifier options:NSCaseInsensitiveSearch].location != NSNotFound;
        } else if ([row[@"matchDescription"] boolValue]) {
            NSString *description = [element description];
            matched = description.length && [description containsString:identifier];
        } else {
            for (NSString *alias in row[@"identifiers"] ?: @[]) {
                if (elementID.length && [elementID caseInsensitiveCompare:alias] == NSOrderedSame) {
                    matched = YES; break;
                }
            }
        }
        if (matched) {
            if (matchedIdentifier) *matchedIdentifier = identifier;
            return YES;
        }
    }
    return originalResult;
}

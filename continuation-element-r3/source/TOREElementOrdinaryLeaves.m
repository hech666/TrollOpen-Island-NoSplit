#import "DIMiniElement.h"
@protocol TOREElementMinimalProviderABI <NSObject>
- (BOOL)isMinimalPresentationPossible;
@end
@implementation DIMiniElement (TOREOrdinaryLeaves)
- (BOOL)hasAlertBehavior { return ![self isResident]; } // 0x1f588
- (BOOL)isMinimalPresentationPossible { // 0x1f5a4
    id<TOREElementMinimalProviderABI> provider = _miniContentProvider;
    return _miniResidentLayout && [provider isKindOfClass:[DIMiniLayoutProvider class]] && [provider isMinimalPresentationPossible];
}
- (BOOL)isInteractiveDismissalEnabled { return YES; } // 0x22d34 literal 1
- (BOOL)isProvidedViewConcentric:(id)view inLayoutMode:(long long)mode { // 0x22d3c literal 0
    (void)view; (void)mode; return NO;
}
- (long long)systemApertureCustomLayout { return 0; } // 0x22d44
- (BOOL)isRequestingMenuPresentation { return NO; } // 0x22d4c
- (unsigned long long)layoutAxis { return 0; } // 0x22d54
- (void)setLayoutAxis:(unsigned long long)axis { (void)axis; } // 0x22d5c original ret-only, not a filler
@end

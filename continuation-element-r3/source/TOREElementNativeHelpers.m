#import "DIMiniElement.h"
#import "TOREElementNativeHelpers.h"

UIView *TOREElementExtractLeading(id provider) { // 0x1f2c0
    if (!provider) return nil;
    id candidate = TOREOriginal_0205d0(provider, @"leadingContentViewProvider");
    if ([candidate respondsToSelector:@selector(providedView)]) candidate = [candidate providedView];
    return [candidate isKindOfClass:[UIView class]] ? candidate : nil;
}
UIImage *TOREElementLeadingImage(id leading) { // 0x1f420
    if (!leading) return nil;
    id head = TOREOriginal_0205d0(leading, @"headView");
    UIImage *image = TOREOriginal_02ff1c(TOREOriginal_0205d0(head, @"image"));
    return image ?: TOREOriginal_02fee8(leading);
}
UIImage *TOREElementResolveRequestIcon(id request, id controller) { // 0x1eecc
    id effectiveRequest = request ?: [controller notificationRequest];
    id look = nil;
    if (controller && [controller respondsToSelector:@selector(_lookViewIfLoaded)]) look = [controller _lookViewIfLoaded];
    UIImage *image = TOREOriginal_02fee8(TOREOriginal_0205d0(look, @"prominentIconView"));
    if (image) return image;
    image = TOREOriginal_02ff1c(TOREOriginal_0205d0(look, @"prominentIcon"));
    if (image) return image;
    id contentView = TOREOriginal_0205d0(look, @"notificationContentView");
    image = TOREOriginal_02fee8(TOREOriginal_0205d0(contentView, @"prominentIconView"));
    if (image) return image;
    image = TOREOriginal_02ff1c(TOREOriginal_0205d0(contentView, @"prominentIcon"));
    if (image) return image;
    id staticProvider = nil;
    if (controller && [controller respondsToSelector:@selector(staticContentProvider)]) staticProvider = [controller staticContentProvider];
    image = TOREOriginal_02fee8(TOREOriginal_0205d0(staticProvider, @"communicationAvatar"));
    if (image) return image;
    image = TOREOriginal_02ff1c([[effectiveRequest content] icon]);
    if (image) return image;
    image = TOREOriginal_02ff1c(TOREOriginal_0205d0(staticProvider, @"prominentIcon"));
    if (image) return image;
    return TOREOriginal_02ffd0(TOREOriginal_0205d0(staticProvider, @"icons"));
}

@implementation NIIslandElement (TORENativeProvider)
- (void)syncStaticContentProvider { // 0x22f80
    id mini = [self miniContentProvider];
    if (mini && [mini respondsToSelector:@selector(notificationView)] &&
        [mini notificationView]) return;
    if (_miniNotificationViewController && [_miniNotificationViewController respondsToSelector:@selector(staticContentProvider)]) {
        id provider = [_miniNotificationViewController staticContentProvider];
        if (provider) [self setContentProvider:provider];
    }
}
- (BOOL)usesNativeStaticProvider { // 0x22eb0
    [self adoptNativeStaticProviderIfAvailable];
    id provider = _miniContentProvider;
    return [provider isKindOfClass:[NILayoutProvider class]]
        && ![provider notificationView] && [provider nativeLeadingView] != nil;
}
- (id)nativeLeadingView { // 0x23294
    if (!_miniNativeLeadingView) {
        id provider = _miniContentProvider;
        if ([provider isKindOfClass:[NILayoutProvider class]]) _miniNativeLeadingView = [provider nativeLeadingView];
    }
    return _miniNativeLeadingView;
}
// 0x2301c..0x23294: adopt leading view but keep the existing layout provider.
- (void)adoptNativeStaticProviderIfAvailable {
    id controller = _miniNotificationViewController;
    if (!controller || ![controller respondsToSelector:@selector(staticContentProvider)]) return;
    id nativeProvider = [controller staticContentProvider];
    id provider = _miniContentProvider;
    if (![provider isKindOfClass:[NILayoutProvider class]]) return;
    UIImage *requestIcon = TOREElementResolveRequestIcon(_miniNotificationRequest, controller);
    if (requestIcon) [provider updateIcon:requestIcon];
    UIView *leading = TOREElementExtractLeading(nativeProvider);
    if (!leading) return;
    UIImage *nativeImage = TOREElementLeadingImage(leading);
    if (!requestIcon && nativeImage) [provider updateIcon:nativeImage];
    if ([provider nativeLeadingView] != leading) {
        [provider setNativeLeadingView:leading];
        [[provider primaryContentViewProvider] setElement:self];
        _miniNativeLeadingView = leading;
        _miniNativeLayoutContainer = nil;
        _miniNativeConstraintsInstalled = NO;
    } else {
        _miniNativeLeadingView = leading;
    }
}
@end

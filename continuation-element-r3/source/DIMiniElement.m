#import "DIMiniElement.h"
#import "TOREElementNativeHelpers.h"

/* Original bytes only. Pure diagnostic dictionaries, sampling and NSLog omitted.
 * Missing methods remain DECLARED, not replaced by empty or success stubs.
 */
@implementation NIIslandElement
@synthesize miniContentProvider = _miniContentProvider;
@synthesize miniTitle = _miniTitle, miniMessage = _miniMessage;
@synthesize residentKey = _miniResidentKey;
@synthesize residentGroupIdentifier = _miniResidentGroupIdentifier;

// 0x1e3cc..0x1e3f8
- (id)initWithTitle:(id)title message:(id)message icon:(id)icon appName:(id)appName time:(id)time style:(long long)style identifier:(id)identifier {
    return [self initWithTitle:title message:message icon:icon appName:appName time:time style:style identifier:identifier notificationViewController:nil notificationRequest:nil];
}
// 0x1e3f8..0x1e584
- (id)initWithTitle:(id)title message:(id)message icon:(id)icon appName:(id)appName time:(id)time style:(long long)style identifier:(id)identifier notificationViewController:(id)controller {
    return [self initWithTitle:title message:message icon:icon appName:appName time:time style:style identifier:identifier notificationViewController:controller notificationRequest:[controller notificationRequest]];
}
// 0x1e584..0x1eecc; weak block invoke 0x1f52c..0x1f588.
- (id)initWithTitle:(id)title message:(id)message icon:(id)icon appName:(id)appName time:(id)time style:(long long)style identifier:(id)identifier notificationViewController:(id)controller notificationRequest:(id)request {
    id normalizedTitle = [title length] ? title : @"通知";
    id normalizedMessage = [message length] ? message : @" ";
    id effectiveRequest = request ?: [controller notificationRequest];
    id requestIcon = TOREElementResolveRequestIcon(effectiveRequest, controller);
    id chosenIcon = requestIcon ?: icon;
    id nativeLeading = nil;
    if (controller && [controller respondsToSelector:@selector(staticContentProvider)])
        nativeLeading = TOREElementExtractLeading([controller staticContentProvider]);
    id nativeImage = TOREElementLeadingImage(nativeLeading);
    if (!requestIcon && nativeImage) chosenIcon = nativeImage;
    else if (!chosenIcon && [UIImage respondsToSelector:@selector(systemImageNamed:)])
        chosenIcon = [UIImage systemImageNamed:@"bell.fill"];
    NILayoutProvider *provider = [[NILayoutProvider alloc]
        initWithStyle:style icon:chosenIcon
        appName:([appName length] ? appName : @"通知")
        time:([time length] ? time : @"--:--")
        title:normalizedTitle message:normalizedMessage nativeLeadingView:nativeLeading];
    self = [super initWithIdentifier:identifier contentProvider:provider];
    if (self) {
        _miniContentProvider = provider;
        _miniNotificationViewController = controller;
        _miniNotificationRequest = effectiveRequest;
        _miniNativeLeadingView = nativeLeading;
        _miniStyle = style;
        [self syncStaticContentProvider];
        [[provider normalViewProvider] setElement:self];
        [[provider runtimeLeadingProvider] setElement:self];
        [[provider runtimeMinimalProvider] setElement:self];
        [[provider runtimeTrailingProvider] setElement:self];
        __weak NIIslandElement *weakSelf = self;
        void (^handler)(long long) = ^(long long interaction) {
            NIIslandElement *strongSelf = weakSelf;
            [strongSelf handleIslandInteraction:interaction];
        };
        [[provider notificationView] setInteractionHandler:handler];
        [[provider runtimeLeadingView] setInteractionHandler:handler];
        [[provider runtimeTrailingView] setInteractionHandler:handler];
        _miniTitle = [normalizedTitle copy];
        _miniMessage = [normalizedMessage copy];
        _miniClientIdentifier = [[identifier clientIdentifier] copy];
        _miniElementIdentifier = [[identifier elementIdentifier] copy];
        _miniLayoutMode = 3;
        [self setMinimumSupportedLayoutMode:3];
        [self setPreferredLayoutMode:3];
        [self setMaximumSupportedLayoutMode:3];
    }
    return self;
}
// 0x1d730; logs omitted, assignment and layout-mode reset retained.
- (void)setResident:(BOOL)resident {
    _miniResident = resident;
    if (!_miniResidentLayout) _miniLayoutMode = 3;
}
- (BOOL)isResident { return _miniResident; } // 0x26508
- (BOOL)isResidentLayout { return _miniResidentLayout; } // 0x1fab0
- (id)notificationRequest { return _miniNotificationRequest; } // 0x249f0
- (id)clientIdentifier { return _miniClientIdentifier; } // 0x1f644
- (id)elementIdentifier { return _miniElementIdentifier; } // 0x1f658
- (id)uniqueElementIdentifier { return _miniElementIdentifier; } // 0x1f66c
- (long long)styleForMiniElement { return _miniStyle; } // 0x23354
- (long long)layoutMode { return _miniLayoutMode; } // 0x1fa54
- (long long)maximumSupportedLayoutMode { return 3; } // 0x1fa68
- (long long)minimumSupportedLayoutMode { return _miniResidentLayout ? 1 : 3; } // 0x1fa70
- (long long)preferredLayoutMode { return _miniResidentLayout ? 2 : 3; } // 0x1fa90
- (id)elementHost { return _miniElementHost; } // 0x1f680
- (id)layoutHost { return _miniLayoutHost; } // 0x22d60
- (void)setActivityHost:(id)host { _miniActivityHost = host; } // weak, 0x1f96c
- (void)setAlertHost:(id)host { _miniAlertHost = host; } // weak, 0x1fa40
- (id)contentProvider { return [self miniContentProvider]; } // 0x246f8
- (id)ContentProvider {
    id mini = [self miniContentProvider];
    // When our own view exists, keep both provider spellings on the same
    // owned provider. The native static provider remains an icon source only.
    if (mini && [mini respondsToSelector:@selector(notificationView)] &&
        [mini notificationView]) return mini;
    return _miniStaticContentProvider ?: mini;
} // 0x24694, standalone provider-route guard
- (void)setContentProvider:(id)provider { _miniStaticContentProvider = provider; } // 0x246e4
- (BOOL)canEnterResidentLayout { return [self isResident] && !_miniResidentLayoutManuallyExpanded; } // 0x21a80
- (BOOL)diagnosticResidentLayoutManuallyExpanded { return _miniResidentLayoutManuallyExpanded; }
- (id)diagnosticLayoutHost { return _miniLayoutHost; }
- (id)diagnosticElementHost { return _miniElementHost; }
- (id)diagnosticRuntimeInteractionHost { return _miniRuntimeInteractionHost; }
- (id)diagnosticRuntimeLongPressGestureRecognizer { return _miniRuntimeLongPressGestureRecognizer; }
@end

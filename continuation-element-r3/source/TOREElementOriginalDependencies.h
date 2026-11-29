#pragma once
#import <UIKit/UIKit.h>

/* Explicit unresolved original-code boundaries: NO fallback implementation,
 * no authorization-success constant, no generic stand-in backend.
 * Address suffixes are original arm64e virtual addresses, NOT dlsym symbols.
 */
extern BOOL TOREOriginal_021370(NSString *scope, id context); // protected scope gate
extern long long TOREOriginal_030544(NSString *preferenceKey, long long fallback); // action parser
extern void TOREOriginal_0312bc(id request);
extern NSString *TOREOriginal_030954(id request);
extern NSString *TOREOriginal_030c48(id request);
extern BOOL TOREOriginal_0306c4(id controller);
extern BOOL TOREOriginal_030f18(id request);
extern NSURL *TOREOriginal_030fec(id request);
extern id TOREOriginal_03073c(id request);
extern id TOREOriginal_030774(void);
extern id TOREOriginal_0307e8(id destination);
extern void TOREOriginal_03085c(void); // real business pre-action side effect
extern id TOREOriginal_0308b4(id object, SEL selector);
extern long long TOREOriginal_01fc80(id request);
extern void TOREOriginal_021534(id element); // not assumed diagnostic

/* These declarations describe the external imported class and private messages
 * for compile-only use; NO implementation of the SystemAperture backend exists
 * here. DIMiniElement's superclass import IS this exact original class symbol.
 * The superclass of this imported external class is not established by our dylib.
 */
#ifndef TORE_ELEMENT_EXTERNAL_BASE_HEADER
__attribute__((objc_root_class))
@interface SBSystemApertureProvidedContentElement <NSObject>
+ (id)alloc;
- (id)initWithIdentifier:(id)identifier contentProvider:(id)provider;
- (void)setMinimumSupportedLayoutMode:(long long)mode;
- (void)setPreferredLayoutMode:(long long)mode;
- (void)setMaximumSupportedLayoutMode:(long long)mode;
@end
#else
#import TORE_ELEMENT_EXTERNAL_BASE_HEADER
#endif

@interface NSObject (TOREElementOriginalMessages)
- (id)notificationRequest;
- (id)staticContentProvider;
- (id)_lookViewIfLoaded;
- (id)content;
- (id)icon;
- (id)image;
- (id)providedView;
- (id)normalViewProvider;
- (id)runtimeLeadingProvider;
- (id)runtimeMinimalProvider;
- (id)runtimeTrailingProvider;
- (id)notificationView;
- (id)runtimeLeadingView;
- (id)runtimeTrailingView;
- (id)nativeLeadingView;
- (id)primaryContentViewProvider;
- (void)setElement:(id)element;
- (void)setInteractionHandler:(void (^)(long long))handler;
- (void)setResidentLayoutState:(BOOL)state count:(long long)count;
- (void)updateResidentCount:(long long)count;
- (void)updateIcon:(id)icon;
- (void)setNativeLeadingView:(id)view;
- (void)setMinimalContentViewProvider:(id)provider;
- (void)setSecondaryContentViewProvider:(id)provider;
- (id)clientIdentifier;
- (id)elementIdentifier;
- (id)sectionIdentifier;
- (id)notificationIdentifier;
+ (id)sharedManager;
- (void)invalidateElement:(id)element reason:(NSString *)reason;
- (void)presentModalBannerAndExpandForNotificationRequest:(id)request;
- (void)presentLongLookAnimated:(BOOL)animated trigger:(long long)trigger completion:(void (^)(BOOL finished))completion;
- (void)destination:(id)destination executeAction:(id)action forNotificationRequest:(id)request requestAuthentication:(BOOL)authenticate withParameters:(id)parameters completion:(id)completion;
- (void)notificationViewController:(id)controller executeAction:(id)action withParameters:(id)parameters completion:(id)completion;
- (void)customContentRequestsDefaultAction:(id)content;
@end

#ifndef TORE_ELEMENT_LAYOUT_PROVIDER_HEADER
@interface DIMiniLayoutProvider : NSObject
- (id)initWithStyle:(long long)style icon:(id)icon appName:(id)appName time:(id)time title:(id)title message:(id)message nativeLeadingView:(id)view;
@end
#else
#import TORE_ELEMENT_LAYOUT_PROVIDER_HEADER
#endif

@interface DIMiniIslandManager : NSObject
+ (id)sharedManager;
- (void)invalidateElement:(id)element reason:(NSString *)reason;
@end

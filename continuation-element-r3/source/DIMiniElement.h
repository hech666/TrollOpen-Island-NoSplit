#pragma once
#import "TOREElementOriginalDependencies.h"
// Original class 0x152db0; superclass is an IMPORT, not NSObject.
@interface NIIslandElement : SBSystemApertureProvidedContentElement <UIGestureRecognizerDelegate> {
@protected
    long long _miniLayoutMode; // original +0x8
    id _miniElementHost; // original +0x10
    id _miniLayoutHost; // original +0x18
    __weak id _miniActivityHost; // original +0x20
    __weak id _miniAlertHost; // original +0x28
    id _miniNotificationViewController; // original +0x30
    id _miniStaticContentProvider; // original +0x38
    UIView * _miniNativeLeadingView; // original +0x40
    UIView * _miniNativeLayoutContainer; // original +0x48
    BOOL _miniNativeConstraintsInstalled; // original +0x50
    long long _miniStyle; // original +0x58
    NSString * _miniClientIdentifier; // original +0x60
    NSString * _miniElementIdentifier; // original +0x68
    id _miniNotificationRequest; // original +0x70
    BOOL _miniResident; // original +0x78
    BOOL _miniResidentLayout; // original +0x79
    BOOL _miniResidentLayoutManuallyExpanded; // original +0x7a
    NSString * _miniResidentGroupIdentifier; // original +0x80
    double _miniManualResidentExpansionTime; // original +0x88
    __weak id _miniRuntimeInteractionHost; // original +0x90
    UILongPressGestureRecognizer * _miniRuntimeLongPressGestureRecognizer; // original +0x98
    BOOL _miniHasLastLongPressInteraction; // original +0xa0
    double _miniLastLongPressInteractionTime; // original +0xa8
    NSString * _miniResidentKey; // original +0xb0
    BOOL _miniInteractionInProgress; // original +0xb8
    BOOL _miniSuppressed; // original +0xb9
    id _miniContentProvider; // original +0xc0
    NSString * _miniTitle; // original +0xc8
    NSString * _miniMessage; // original +0xd0
}
@property(nonatomic,strong) id miniContentProvider;
@property(nonatomic,copy) NSString *miniTitle;
@property(nonatomic,copy) NSString *miniMessage;
@property(nonatomic,getter=isResident) BOOL resident;
@property(nonatomic,copy) NSString *residentKey;
@property(nonatomic,copy) NSString *residentGroupIdentifier;
@property(nonatomic,readonly,getter=isResidentLayout) BOOL residentLayout;
@property(nonatomic,readonly) id notificationRequest;
@end

/* Original selector declarations, including explicitly unrecovered methods.
 * A declaration here is NOT an implementation; see the generated coverage
 * manifest for implemented and unresolved selectors. Keeping this separate
 * allows the reconstructed storage/initialization unit to compile without
 * suppressing -Wincomplete-implementation or inventing method bodies.
 */
@interface NIIslandElement (TOREOriginalDeclaredMessages)
- (void)setResident:(BOOL)arg0;
- (BOOL)hasAlertBehavior;
- (BOOL)isMinimalPresentationPossible;
- (id)clientIdentifier;
- (id)elementIdentifier;
- (id)uniqueElementIdentifier;
- (id)elementHost;
- (void)setElementHost:(id)arg0;
- (id)activityHost;
- (void)setActivityHost:(id)arg0;
- (id)alertHost;
- (void)setAlertHost:(id)arg0;
- (long long)layoutMode;
- (long long)maximumSupportedLayoutMode;
- (long long)minimumSupportedLayoutMode;
- (long long)preferredLayoutMode;
- (BOOL)isResidentLayout;
- (BOOL)diagnosticResidentLayoutManuallyExpanded;
- (id)diagnosticLayoutHost;
- (id)diagnosticElementHost;
- (id)diagnosticRuntimeInteractionHost;
- (id)diagnosticRuntimeLongPressGestureRecognizer;
- (void)refreshResidentLayoutCount;
- (void)requestResidentLayoutRefresh;
- (void)installRuntimeLongPressOnHostView:(id)arg0;
- (void)removeRuntimeLongPress;
- (void)handleRuntimeLongPress:(id)arg0;
- (BOOL)gestureRecognizer:(id)arg0 shouldRecognizeSimultaneouslyWithGestureRecognizer:(id)arg1;
- (void)enterResidentLayoutAnimated:(BOOL)arg0;
- (BOOL)canEnterResidentLayout;
- (BOOL)isFreshManualResidentExpansion;
- (BOOL)collapseManualResidentLayoutAnimated:(BOOL)arg0;
- (void)exitResidentLayoutAnimated:(BOOL)arg0;
- (void)setLayoutMode:(long long)arg0 reason:(long long)arg1;
- (BOOL)isInteractiveDismissalEnabled;
- (BOOL)isProvidedViewConcentric:(id)arg0 inLayoutMode:(long long)arg1;
- (long long)systemApertureCustomLayout;
- (BOOL)isRequestingMenuPresentation;
- (unsigned long long)layoutAxis;
- (void)setLayoutAxis:(unsigned long long)arg0;
- (id)layoutHost;
- (void)setLayoutHost:(id)arg0;
- (BOOL)usesNativeStaticProvider;
- (void)syncStaticContentProvider;
- (void)adoptNativeStaticProviderIfAvailable;
- (id)nativeLeadingView;
- (long long)styleForMiniElement;
- (void)layoutHostContainerViewWillLayoutSubviews:(id)arg0;
- (void)contentProviderWillTransitionToSize:(CGSize)arg0 inContainerView:(id)arg1 transitionCoordinator:(id)arg2;
- (CGSize)sizeThatFitsSize:(CGSize)size forProvidedView:(id)view inLayoutMode:(long long)mode;
- (NSDirectionalEdgeInsets)preferredEdgeOutsetsForLayoutMode:(long long)mode suggestedOutsets:(NSDirectionalEdgeInsets)suggested maximumOutsets:(NSDirectionalEdgeInsets)maximum;
- (void)layoutHostContainerViewDidLayoutSubviews:(id)arg0;
- (id)leadingView;
- (id)minimalView;
- (id)detachedMinimalView;
- (id)trailingView;
- (id)ContentProvider;
- (void)setContentProvider:(id)arg0;
- (id)contentProvider;
- (BOOL)hasActivityBehavior;
- (BOOL)isAffiliatedWithSessionMonitor;
- (id)keyColor;
- (double)preferredAlertingDuration:(double)arg0;
- (BOOL)preventsSwipeToHide;
- (BOOL)preventsAutomaticDismissal;
- (BOOL)preventsInteractiveDismissal;
- (BOOL)_canShowWhileLocked;
- (id)notificationRequest;
- (void)handleIslandInteraction:(long long)arg0;
- (BOOL)handleElementViewEvent:(long long)arg0;
- (void)simulateTap;
- (void)pullDownAction;
- (BOOL)elementRequestsNegativeResponse:(id)arg0;
- (BOOL)elementRequestsSignificantUpdateTransition:(id)arg0;
- (BOOL)acceptsFullScreenTransitionFromSceneWithIdentifier:(id)arg0 ofBundleId:(id)arg1;
- (BOOL)isFixedInOrientation;
- (BOOL)isSuppressed;
- (void)setSuppressed:(BOOL)arg0;
- (BOOL)shouldSuppressElementWhilePresentingAppWithBundleId:(id)arg0;
- (id)launchAction;
- (id)launchURL;
- (BOOL)isResident;
- (id)residentKey;
- (void)setResidentKey:(id)arg0;
- (id)residentGroupIdentifier;
- (void)setResidentGroupIdentifier:(id)arg0;
- (id)miniContentProvider;
- (void)setMiniContentProvider:(id)arg0;
- (id)miniTitle;
- (void)setMiniTitle:(id)arg0;
- (id)miniMessage;
- (void)setMiniMessage:(id)arg0;
- (id)initWithTitle:(id)title message:(id)message icon:(id)icon appName:(id)appName time:(id)time style:(long long)style identifier:(id)identifier;
- (id)initWithTitle:(id)title message:(id)message icon:(id)icon appName:(id)appName time:(id)time style:(long long)style identifier:(id)identifier notificationViewController:(id)controller;
- (id)initWithTitle:(id)title message:(id)message icon:(id)icon appName:(id)appName time:(id)time style:(long long)style identifier:(id)identifier notificationViewController:(id)controller notificationRequest:(id)request;
@end

#pragma once
#import "DIMiniViewProvider.h"
#import "DIMiniNotificationView.h"
#import "DIMiniRuntimeViews.h"

// Exact protocol requirements from original ObjC protocol table at 0x154088.
@protocol SBUISystemApertureContentProviding <NSObject>
- (id)actionContentViewProvider;
- (id)leadingContentViewProvider;
- (id)minimalContentViewProvider;
- (id)primaryContentViewProvider;
- (id)secondaryContentViewProvider;
- (id)trailingContentViewProvider;
@end

@interface DIMiniLayoutProvider : NSObject <SBUISystemApertureContentProviding> {
    BOOL _layoutConstraintsInstalled;
    BOOL _minimalPresentationActive;
    id<SBUISystemApertureContentViewProviding> _actionContentViewProvider;
    id<SBUISystemApertureContentViewProviding> _leadingContentViewProvider;
    id<SBUISystemApertureContentViewProviding> _minimalContentViewProvider;
    id<SBUISystemApertureContentViewProviding> _primaryContentViewProvider;
    id<SBUISystemApertureContentViewProviding> _secondaryContentViewProvider;
    id<SBUISystemApertureContentViewProviding> _trailingContentViewProvider;
    DIMiniNotificationView *_notificationView;
    UIView *_nativeLeadingView;
    long long _style;
    __weak UIView *_layoutContainer;
    NSArray *_notificationViewConstraints;
    DIMiniRuntimeLeadingView *_runtimeLeadingView;
    UIImageView *_runtimeMinimalView;
    UIImageView *_runtimeDetachedMinimalView;
    DIMiniRuntimeTrailingView *_runtimeTrailingView;
    DIMiniViewProvider *_normalViewProvider;
    DIMiniViewProvider *_runtimeLeadingProvider;
    DIMiniViewProvider *_runtimeMinimalProvider;
    DIMiniViewProvider *_runtimeTrailingProvider;
    double _residentStableContainerWidth;
}
@property(nonatomic,strong) id<SBUISystemApertureContentViewProviding> actionContentViewProvider;
@property(nonatomic,strong) id<SBUISystemApertureContentViewProviding> leadingContentViewProvider;
@property(nonatomic,strong) id<SBUISystemApertureContentViewProviding> minimalContentViewProvider;
@property(nonatomic,strong) id<SBUISystemApertureContentViewProviding> primaryContentViewProvider;
@property(nonatomic,strong) id<SBUISystemApertureContentViewProviding> secondaryContentViewProvider;
@property(nonatomic,strong) id<SBUISystemApertureContentViewProviding> trailingContentViewProvider;
@property(nonatomic,strong) DIMiniNotificationView *notificationView;
@property(nonatomic,strong) UIView *nativeLeadingView;
@property(nonatomic) long long style;
@property(nonatomic,weak) UIView *layoutContainer;
@property(nonatomic) BOOL layoutConstraintsInstalled;
@property(nonatomic,strong) NSArray *notificationViewConstraints;
@property(nonatomic,strong) DIMiniRuntimeLeadingView *runtimeLeadingView;
@property(nonatomic,strong) UIImageView *runtimeMinimalView;
@property(nonatomic,strong) UIImageView *runtimeDetachedMinimalView;
@property(nonatomic,strong) DIMiniRuntimeTrailingView *runtimeTrailingView;
@property(nonatomic,strong) DIMiniViewProvider *normalViewProvider;
@property(nonatomic,strong) DIMiniViewProvider *runtimeLeadingProvider;
@property(nonatomic,strong) DIMiniViewProvider *runtimeMinimalProvider;
@property(nonatomic,strong) DIMiniViewProvider *runtimeTrailingProvider;
@property(nonatomic) BOOL minimalPresentationActive;
@property(nonatomic) double residentStableContainerWidth;
- (id)initWithStyle:(long long)style icon:(id)icon appName:(id)name time:(id)time title:(id)title message:(id)message;
- (id)initWithStyle:(long long)style icon:(id)icon appName:(id)name time:(id)time title:(id)title message:(id)message nativeLeadingView:(id)view;
- (void)setResidentLayoutState:(BOOL)state count:(long long)count;
- (void)detachRuntimeViews;
- (void)layoutResidentRuntimeViews;
- (void)updateResidentCount:(long long)count;
- (void)updateIcon:(id)icon;
- (id)leadingView;
- (id)minimalView;
- (id)detachedMinimalView;
- (id)trailingView;
- (void)updateLayoutConstraintsForResidentState;
- (void)layoutHostContainerViewWillLayoutSubviews:(id)host;
- (NSDirectionalEdgeInsets)preferredEdgeOutsetsForLayoutMode:(long long)mode suggestedOutsets:(NSDirectionalEdgeInsets)suggested maximumOutsets:(NSDirectionalEdgeInsets)maximum;
- (BOOL)isInteractiveDismissalEnabled;
- (BOOL)isMinimalPresentationPossible;
@end

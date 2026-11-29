// Static reconstruction from TrollOpen 2.0.2 arm64e metadata and IMPs.
// Compile with ARC. Do not load alongside the original same-named classes.
#import <UIKit/UIKit.h>

// Protocol members are from the input binary's ObjC protocol tables, not guessed SDK APIs.
@protocol SAElementIdentifying <NSObject>
@required
- (id)clientIdentifier;
- (id)elementIdentifier;
@end
@protocol SBUISystemApertureContentViewProviding <NSObject>
@required
- (id)providedView;
@optional
- (id)contentContainer;
- (void)setContentContainer:(id)container;
@end

FOUNDATION_EXPORT NSString * const DIMiniConfirmedClientIdentifier;
FOUNDATION_EXPORT NSString * const DIMiniConfirmedLeadingAccessibilityIdentifier;
FOUNDATION_EXPORT NSString * const DIMiniConfirmedTrailingAccessibilityIdentifier;

@interface DIMiniIdentifier : NSObject <SAElementIdentifying> {
    NSString *_clientIdentifier;
    NSString *_elementIdentifier;
}
@property(nonatomic, copy) NSString *clientIdentifier;
@property(nonatomic, copy) NSString *elementIdentifier;
- (instancetype)initWithElementIdentifier:(NSString *)identifier;
@end

@interface DIMiniViewProvider : NSObject <SBUISystemApertureContentViewProviding> {
    __weak id _element;
    id _contentContainer;
    UIView *_view;
}
@property(nonatomic, weak) id element;
@property(nonatomic, strong) id contentContainer;
@property(nonatomic, strong) UIView *view;
- (instancetype)initWithView:(UIView *)view;
- (id)providedView;
@end

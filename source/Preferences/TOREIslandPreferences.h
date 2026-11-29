// Static reconstruction of TrollOpen 2.0.2 Prefs (arm64e), NOT original source.
// Original IMPs and deliberate integration changes are documented in PREFS-REPORT.md.
#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <Preferences/PSSliderTableCell.h>
#import <Preferences/PSTableCell.h>

FOUNDATION_EXPORT NSString *const TOREPreferencesDomain;
FOUNDATION_EXPORT NSString *const TOREBlockedEventsKey;
FOUNDATION_EXPORT NSArray<NSDictionary *> *TOREIslandEventDefinitions(void);
FOUNDATION_EXPORT NSArray<NSNumber *> *TORENormalizeBlockedEvents(id rawValue);
FOUNDATION_EXPORT NSArray<NSNumber *> *TOREReadBlockedEvents(void);

@interface TOREDynamicIslandSettingsController : PSListController
- (BOOL)rh_loadBundleAtLogicalPath:(NSString *)path;
- (void)openAppSelection:(PSSpecifier *)specifier;
- (void)testNotification:(id)sender;
- (void)testPersistentNotification:(id)sender;
- (void)stopPersistentNotificationTest:(id)sender;
@end

@interface TORENotificationIslandEventSelectionController : PSListController
- (void)toggleEventForSpecifier:(PSSpecifier *)specifier;
@end

@interface TORELabeledSliderCell : PSSliderTableCell {
    UIStackView *_stackView;
    UILabel *_sliderLabel;
    UILabel *_valueLabel;
    UISlider *_customSlider;
}
- (BOOL)usesIntegerValueStyleForSpecifier:(PSSpecifier *)specifier;
- (double)normalizedValue:(double)value integerStyle:(BOOL)integerStyle;
- (NSString *)displayStringForValue:(double)value integerStyle:(BOOL)integerStyle;
- (BOOL)defersSetterUntilSliderRelease;
- (double)updateDisplayedValueForSlider:(UISlider *)slider;
- (void)commitSliderValue:(UISlider *)slider;
- (void)setCustomSliderValue;
- (void)sliderValueChanged:(UISlider *)slider;
- (void)sliderValuePreview:(UISlider *)slider;
- (void)sliderValueCommit:(UISlider *)slider;
@end

@interface TOREMenuPickerCell : PSTableCell {
    UIButton *_menuButton;
    NSArray *_menuValues;
}
- (void)rebuildMenuWithTitles:(NSArray<NSString *> *)titles values:(NSArray *)values;
@end

// Relevant portion of the original TOJPrefsStyle, independently namespaced.
@interface TOREPrefsStyle : NSObject
+ (UIColor *)tore_dynamicColorLight:(UIColor *)light dark:(UIColor *)dark;
+ (UIColor *)tore_backgroundColor;
+ (UIColor *)tore_cellColor;
+ (UIColor *)tore_separatorColor;
+ (UIColor *)tore_groupTextColor;
+ (UIColor *)tore_primaryTextColor;
+ (UIColor *)tore_secondaryTextColor;
+ (UIColor *)tore_accentColor;
+ (UIColor *)tore_colorFromHexString:(NSString *)string fallback:(UIColor *)fallback;
+ (UIImage *)tore_iconImageWithSymbolName:(NSString *)name color:(UIColor *)color;
+ (void)applyStyleToListController:(PSListController *)controller;
+ (void)applyStyleToCell:(UITableViewCell *)cell specifier:(PSSpecifier *)specifier;
@end

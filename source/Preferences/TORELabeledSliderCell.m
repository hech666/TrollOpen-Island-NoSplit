// Reconstructed TOJLabeledSliderCell, arm64e 0x1ecac..0x20197.
#import "TOREIslandPreferences.h"
#import <math.h>

// Selector observed at 0x1fb58. Header-only declaration, not a replacement UIKit method.
@interface UIView (TOREObservedAncestorController)
- (UIViewController *)_viewControllerForAncestor;
@end

@implementation TORELabeledSliderCell
// 0x1ecac / 0x1ed2c / 0x1ed40.
- (BOOL)usesIntegerValueStyleForSpecifier:(PSSpecifier *)specifier {
    id flag = [specifier propertyForKey:@"tojIntegerValue"];
    return flag && [flag respondsToSelector:@selector(boolValue)] ? [flag boolValue] : NO;
}
- (double)normalizedValue:(double)value integerStyle:(BOOL)integerStyle {
    return integerStyle ? (double)llround(value) : value;
}
- (NSString *)displayStringForValue:(double)value integerStyle:(BOOL)integerStyle {
    return integerStyle ? [NSString stringWithFormat:@"%ld", (long)llround(value)] :
        [NSString stringWithFormat:@"%.2f", value];
}
// 0x1eda4. NOT a general isContinuous key; ONLY LyricsScrollSpeed is deferred.
- (BOOL)defersSetterUntilSliderRelease {
    return [[[self specifier] propertyForKey:@"key"] isEqualToString:@"LyricsScrollSpeed"];
}
// 0x1ee10.
- (double)updateDisplayedValueForSlider:(UISlider *)slider {
    BOOL integerStyle = [self usesIntegerValueStyleForSpecifier:self.specifier];
    double value = [self normalizedValue:slider.value integerStyle:integerStyle];
    if (integerStyle && fabs((double)slider.value-value) > .001) [slider setValue:(float)value animated:NO];
    _valueLabel.text = [self displayStringForValue:value integerStyle:integerStyle];
    return value;
}
// 0x1ef10. Non-integer setters receive NSNumber<float>, not double or formatted text.
- (void)commitSliderValue:(UISlider *)slider {
    BOOL integerStyle = [self usesIntegerValueStyleForSpecifier:self.specifier];
    double value = [self updateDisplayedValueForSlider:slider];
    id number = integerStyle ? @((NSInteger)llround(value)) : @((float)value);
    [self.specifier performSetterWithValue:number];
}
// 0x1f000.
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier specifier:(PSSpecifier *)specifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier specifier:specifier];
    if (!self) return nil;
    [specifier setProperty:@44 forKey:@"height"];
    self.control.hidden = YES;
    self.control.userInteractionEnabled = NO;
    _customSlider = [[UISlider alloc] initWithFrame:CGRectZero];
    _customSlider.minimumValue = [[specifier propertyForKey:@"min"] floatValue];
    _customSlider.maximumValue = [[specifier propertyForKey:@"max"] floatValue];
    BOOL integerStyle = [self usesIntegerValueStyleForSpecifier:specifier];
    id value = [specifier performGetter] ?: [specifier propertyForKey:@"default"];
    _customSlider.value = (float)[self normalizedValue:[value floatValue] integerStyle:integerStyle];
    _customSlider.translatesAutoresizingMaskIntoConstraints = NO;
    _customSlider.tintColor = [TOREPrefsStyle tore_accentColor];
    if (@available(iOS 13.0, *)) _customSlider.minimumTrackTintColor = [TOREPrefsStyle tore_accentColor];
    _sliderLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    _sliderLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    _sliderLabel.text = [specifier propertyForKey:@"label"];
    _sliderLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_sliderLabel setContentHuggingPriority:750 forAxis:UILayoutConstraintAxisHorizontal];
    _valueLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    _valueLabel.font = [UIFont monospacedDigitSystemFontOfSize:14 weight:UIFontWeightSemibold];
    _valueLabel.text = [self displayStringForValue:_customSlider.value integerStyle:integerStyle];
    _valueLabel.userInteractionEnabled = YES;
    _valueLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _valueLabel.textAlignment = NSTextAlignmentRight;
    [_valueLabel setContentHuggingPriority:750 forAxis:UILayoutConstraintAxisHorizontal];
    [_valueLabel sizeToFit];
    CGFloat leading = [[specifier propertyForKey:@"tojIconName"] length] ? 52 : 15;
    _stackView = [[UIStackView alloc] initWithArrangedSubviews:@[_sliderLabel, _customSlider, _valueLabel]];
    _stackView.alignment = UIStackViewAlignmentCenter;
    _stackView.axis = UILayoutConstraintAxisHorizontal;
    _stackView.distribution = UIStackViewDistributionFill;
    _stackView.spacing = 8;
    _stackView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.contentView addSubview:_stackView];
    [NSLayoutConstraint activateConstraints:@[
        [_stackView.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:8],
        [_stackView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:leading],
        [_stackView.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-15],
        [_stackView.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-8],
        [_valueLabel.widthAnchor constraintGreaterThanOrEqualToConstant:50]
    ]];
    if ([self defersSetterUntilSliderRelease]) {
        [_customSlider addTarget:self action:@selector(sliderValuePreview:) forControlEvents:UIControlEventValueChanged];
        [_customSlider addTarget:self action:@selector(sliderValueCommit:)
            forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
    } else {
        [_customSlider addTarget:self action:@selector(sliderValueChanged:) forControlEvents:UIControlEventTouchDragInside];
        [_customSlider addTarget:self action:@selector(sliderValueChanged:) forControlEvents:UIControlEventTouchDragOutside];
        [_customSlider addTarget:self action:@selector(sliderValueChanged:) forControlEvents:UIControlEventValueChanged];
    }
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(setCustomSliderValue)];
    tap.numberOfTapsRequired = 1;
    [_valueLabel addGestureRecognizer:tap];
    self.contentView.backgroundColor = [TOREPrefsStyle tore_cellColor];
    _sliderLabel.textColor = [TOREPrefsStyle tore_primaryTextColor];
    _valueLabel.textColor = [TOREPrefsStyle tore_secondaryTextColor];
    return self;
}
// 0x1f98c; text-field block 0x1fc38; setting block 0x1fcd4.
- (void)setCustomSliderValue {
    BOOL integerStyle = [self usesIntegerValueStyleForSpecifier:self.specifier];
    NSString *current = [self displayStringForValue:_customSlider.value integerStyle:integerStyle];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"输入数值"
        message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
        if (self->_customSlider.minimumValue < 0) field.keyboardType = UIKeyboardTypeNumbersAndPunctuation;
        else field.keyboardType = integerStyle ? UIKeyboardTypeNumberPad : UIKeyboardTypeDecimalPad;
        field.text = current;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"设置" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        UITextField *field = alert.textFields[0];
        // Original uses integerValue for integer style: input "16.8" becomes 16.
        double value = integerStyle ? (double)field.text.integerValue : (double)field.text.floatValue;
        value = [self normalizedValue:value integerStyle:integerStyle];
        if (value > self->_customSlider.maximumValue) value = self->_customSlider.maximumValue;
        else if (value < self->_customSlider.minimumValue) value = self->_customSlider.minimumValue;
        [self->_customSlider setValue:(float)value animated:YES];
        [self commitSliderValue:self->_customSlider];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    UIViewController *presenter = [self _viewControllerForAncestor];
    if (!presenter) presenter = UIApplication.sharedApplication.keyWindow.rootViewController;
    [presenter presentViewController:alert animated:YES completion:nil];
}
// 0x1fe0c is semantically the same write sequence as 0x1ef10.
- (void)sliderValueChanged:(UISlider *)slider { [self commitSliderValue:slider]; }
- (void)sliderValuePreview:(UISlider *)slider { [self updateDisplayedValueForSlider:slider]; }
- (void)sliderValueCommit:(UISlider *)slider { [self commitSliderValue:slider]; }
// 0x1ff04.
- (void)tintColorDidChange {
    [super tintColorDidChange];
    _sliderLabel.textColor = [TOREPrefsStyle tore_primaryTextColor];
    _valueLabel.textColor = [TOREPrefsStyle tore_secondaryTextColor];
    _customSlider.tintColor = [TOREPrefsStyle tore_accentColor];
}
// 0x1fff0. It does NOT re-read the slider value, label or range here.
- (void)refreshCellContentsWithSpecifier:(PSSpecifier *)specifier {
    [super refreshCellContentsWithSpecifier:specifier];
    self.contentView.backgroundColor = [TOREPrefsStyle tore_cellColor];
    _sliderLabel.textColor = [TOREPrefsStyle tore_primaryTextColor];
    _valueLabel.textColor = [TOREPrefsStyle tore_secondaryTextColor];
    _customSlider.tintColor = [TOREPrefsStyle tore_accentColor];
}
// 0x2011c .cxx_destruct is produced by ARC; not written as a callable method.
@end

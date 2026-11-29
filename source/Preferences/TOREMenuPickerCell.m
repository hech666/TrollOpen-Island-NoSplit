// Reconstructed TOJMenuPickerCell, arm64e 0x22c20..0x23c3f.
#import "TOREIslandPreferences.h"
#import <QuartzCore/QuartzCore.h>

@implementation TOREMenuPickerCell
// 0x22c20.
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier specifier:(PSSpecifier *)specifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier specifier:specifier];
    if (!self) return nil;
    [specifier setProperty:@50 forKey:@"height"];
    NSArray *titles = [specifier propertyForKey:@"validTitles"] ?: @[];
    NSArray *values = [specifier propertyForKey:@"validValues"] ?: @[];
    _menuValues = values;
    _menuButton = [UIButton buttonWithType:UIButtonTypeSystem];
    _menuButton.translatesAutoresizingMaskIntoConstraints = NO;
    _menuButton.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    _menuButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    _menuButton.contentEdgeInsets = UIEdgeInsetsMake(6, 10, 6, 10);
    _menuButton.layer.cornerRadius = 10;
    _menuButton.layer.borderWidth = 1;
    _menuButton.clipsToBounds = YES;
    _menuButton.showsTouchWhenHighlighted = NO;
    _menuButton.adjustsImageWhenHighlighted = NO;
    _menuButton.adjustsImageWhenDisabled = NO;
    _menuButton.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    if (@available(iOS 13.0, *)) {
        [_menuButton setImage:[UIImage systemImageNamed:@"chevron.down"] forState:UIControlStateNormal];
        _menuButton.imageEdgeInsets = UIEdgeInsetsMake(0, 6, 0, -6);
    }
    UIColor *primary = [TOREPrefsStyle tore_primaryTextColor];
    [_menuButton setTitleColor:primary forState:UIControlStateNormal];
    [_menuButton setTitleColor:primary forState:UIControlStateHighlighted];
    [_menuButton setTitleColor:primary forState:UIControlStateSelected];
    [_menuButton setTitleColor:primary forState:UIControlStateSelected | UIControlStateHighlighted];
    [self.contentView addSubview:_menuButton];
    self.contentView.backgroundColor = [TOREPrefsStyle tore_cellColor];
    self.textLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    self.textLabel.textColor = primary;
    self.detailTextLabel.hidden = YES;
    self.detailTextLabel.text = @"";
    [self.textLabel setContentHuggingPriority:750 forAxis:UILayoutConstraintAxisHorizontal];
    [self.textLabel setContentCompressionResistancePriority:750 forAxis:UILayoutConstraintAxisHorizontal];
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    [NSLayoutConstraint activateConstraints:@[
        [_menuButton.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_menuButton.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.textLabel.trailingAnchor constant:12],
        [_menuButton.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-15],
        [_menuButton.heightAnchor constraintEqualToConstant:34],
        [_menuButton.widthAnchor constraintLessThanOrEqualToAnchor:self.contentView.widthAnchor multiplier:.55]
    ]];
    [self rebuildMenuWithTitles:titles values:values];
    return self;
}

// 0x233f4; the action's body is sub_2386c. No new defaults are written on creation.
- (void)rebuildMenuWithTitles:(NSArray<NSString *> *)titles values:(NSArray *)values {
    id current = [self.specifier performGetter] ?: [self.specifier propertyForKey:@"default"];
    NSUInteger selected = 0;
    if (current) {
        for (NSUInteger i = 0; i < values.count; i++) {
            if ([values[i] isEqual:current]) { selected = i; break; }
        }
    }
    NSString *title = selected < titles.count ? titles[selected] : @"";
    if (!title.length) title = @"请选择";
    [_menuButton setTitle:title forState:UIControlStateNormal];
    // Original gates the entire menu branch at 15.0, despite UIMenu existing earlier.
    // On iOS 14 there is no alternative picker handler in the recovered method.
    if (@available(iOS 15.0, *)) {
        NSMutableArray<UIAction *> *actions = [NSMutableArray array];
        for (NSUInteger i = 0; i < titles.count; i++) {
            NSString *optionTitle = titles[i];
            id optionValue = i < values.count ? values[i] : nil;
            UIAction *action = [UIAction actionWithTitle:optionTitle image:nil identifier:nil handler:^(UIAction *sender) {
                if (!optionValue) return;
                [self.specifier performSetterWithValue:optionValue];
                [self->_menuButton setTitle:optionTitle forState:UIControlStateNormal];
                [self rebuildMenuWithTitles:titles values:values];
            }];
            action.state = selected == i ? UIMenuElementStateOn : UIMenuElementStateOff;
            [actions addObject:action];
        }
        _menuButton.menu = [UIMenu menuWithTitle:@"" children:actions];
        _menuButton.showsMenuAsPrimaryAction = YES;
        _menuButton.changesSelectionAsPrimaryAction = NO;
    }
    _menuButton.layer.borderColor = [[TOREPrefsStyle tore_secondaryTextColor] colorWithAlphaComponent:.35].CGColor;
    _menuButton.backgroundColor = UIColor.clearColor;
}
// 0x23998.
- (void)refreshCellContentsWithSpecifier:(PSSpecifier *)specifier {
    [super refreshCellContentsWithSpecifier:specifier];
    NSArray *titles = [specifier propertyForKey:@"validTitles"] ?: @[];
    NSArray *values = [specifier propertyForKey:@"validValues"] ?: @[];
    _menuValues = values;
    self.contentView.backgroundColor = [TOREPrefsStyle tore_cellColor];
    self.textLabel.textColor = [TOREPrefsStyle tore_primaryTextColor];
    self.textLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    self.detailTextLabel.hidden = YES;
    self.detailTextLabel.text = @"";
    [self rebuildMenuWithTitles:titles values:values];
}
// .cxx_destruct 0x23bec and block copy/dispose helpers are generated by ARC.
@end

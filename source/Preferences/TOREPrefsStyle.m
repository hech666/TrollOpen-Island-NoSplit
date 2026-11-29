// Relevant TOJPrefsStyle implementation, reconstructed from 0x1abe0..0x1bba3.
#import "TOREIslandPreferences.h"

@implementation TOREPrefsStyle
+ (UIColor *)tore_dynamicColorLight:(UIColor *)light dark:(UIColor *)dark {
    if (@available(iOS 13.0, *)) {
        return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
            return traits.userInterfaceStyle == UIUserInterfaceStyleDark ? dark : light;
        }];
    }
    return light;
}
+ (UIColor *)tore_backgroundColor {
    return [self tore_dynamicColorLight:[UIColor colorWithRed:.95 green:.96 blue:.98 alpha:1]
                                  dark:[UIColor colorWithRed:.06 green:.07 blue:.09 alpha:1]];
}
+ (UIColor *)tore_cellColor {
    return [self tore_dynamicColorLight:[UIColor colorWithRed:1 green:1 blue:1 alpha:1]
                                  dark:[UIColor colorWithRed:.12 green:.13 blue:.16 alpha:1]];
}
+ (UIColor *)tore_separatorColor {
    return [self tore_dynamicColorLight:[UIColor colorWithRed:.87 green:.88 blue:.90 alpha:1]
                                  dark:[UIColor colorWithRed:.20 green:.22 blue:.26 alpha:1]];
}
+ (UIColor *)tore_groupTextColor {
    return [self tore_dynamicColorLight:[UIColor colorWithRed:.33 green:.38 blue:.45 alpha:1]
                                  dark:[UIColor colorWithRed:.65 green:.70 blue:.78 alpha:1]];
}
+ (UIColor *)tore_primaryTextColor {
    if (@available(iOS 13.0, *)) return UIColor.labelColor;
    return UIColor.blackColor;
}
+ (UIColor *)tore_secondaryTextColor {
    if (@available(iOS 13.0, *)) return UIColor.secondaryLabelColor;
    return UIColor.darkGrayColor;
}
+ (UIColor *)tore_accentColor {
    return [self tore_dynamicColorLight:[UIColor colorWithRed:1 green:.48 blue:.20 alpha:1]
                                  dark:[UIColor colorWithRed:1 green:.62 blue:.28 alpha:1]];
}
+ (UIColor *)tore_colorFromHexString:(NSString *)string fallback:(UIColor *)fallback {
    if (!string || !string.length) return fallback;
    NSString *hex = [[string stringByTrimmingCharactersInSet:
                      NSCharacterSet.whitespaceAndNewlineCharacterSet] uppercaseString];
    if ([hex hasPrefix:@"#"]) hex = [hex substringFromIndex:1];
    if (hex.length != 6) return fallback;
    unsigned int rgb = 0;
    if (![[NSScanner scannerWithString:hex] scanHexInt:&rgb]) return fallback;
    // Deliberately does not add an isAtEnd test that the original lacks.
    return [UIColor colorWithRed:((rgb >> 16) & 255) / 255.0
                           green:((rgb >> 8) & 255) / 255.0 blue:(rgb & 255) / 255.0 alpha:1];
}
+ (UIImage *)tore_iconImageWithSymbolName:(NSString *)name color:(UIColor *)color {
    if (!name.length || !color) return nil;
    if (@available(iOS 13.0, *)) {
        UIImageSymbolConfiguration *configuration =
            [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightSemibold];
        UIImage *symbol = [UIImage systemImageNamed:name withConfiguration:configuration] ?: [UIImage systemImageNamed:name];
        if (!symbol) return nil;
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(28, 28), NO, 0);
        UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 28, 28) cornerRadius:8];
        [[color colorWithAlphaComponent:.18] setFill];
        [path fill];
        UIImage *tinted = [symbol imageWithTintColor:color renderingMode:UIImageRenderingModeAlwaysOriginal];
        CGSize size = tinted.size;
        [tinted drawInRect:CGRectMake((28-size.width)/2, (28-size.height)/2, size.width, size.height)];
        UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        return image;
    }
    return nil;
}
+ (void)applyStyleToListController:(PSListController *)controller {
    if (![controller respondsToSelector:@selector(table)]) return;
    UITableView *table = controller.table;
    table.backgroundColor = [self tore_backgroundColor];
    table.separatorColor = [self tore_separatorColor];
    table.separatorInset = UIEdgeInsetsMake(0, 52, 0, 16);
    table.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    if (@available(iOS 15.0, *)) table.sectionHeaderTopPadding = 8;
    controller.view.tintColor = [self tore_accentColor];
}
+ (void)applyStyleToCell:(UITableViewCell *)cell specifier:(PSSpecifier *)specifier {
    if (!cell || !specifier) return;
    NSString *type = [specifier propertyForKey:@"cell"];
    if ([type isEqualToString:@"PSGroupCell"]) {
        cell.backgroundColor = UIColor.clearColor;
        cell.textLabel.textColor = [self tore_groupTextColor];
        cell.textLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return;
    }
    cell.backgroundColor = [self tore_cellColor];
    cell.textLabel.textColor = [self tore_primaryTextColor];
    cell.detailTextLabel.textColor = [self tore_secondaryTextColor];
    cell.textLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    cell.detailTextLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    cell.tintColor = [self tore_accentColor];
    if ([type isEqualToString:@"PSTitleValueCell"]) {
        cell.textLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        cell.textLabel.textColor = [self tore_secondaryTextColor];
    }
    NSString *name = [specifier propertyForKey:@"tojIconName"];
    UIColor *color = [self tore_colorFromHexString:[specifier propertyForKey:@"tojIconColor"]
                                         fallback:[self tore_accentColor]];
    UIImage *image = [self tore_iconImageWithSymbolName:name color:color];
    if (image) {
        cell.imageView.image = image;
        cell.imageView.contentMode = UIViewContentModeCenter;
    }
}
@end

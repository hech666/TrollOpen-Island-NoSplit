// Static reconstruction; selectors/IMPs are mapped in PREFS-REPORT.md.
#import "TOREIslandPreferences.h"
#import <CoreFoundation/CoreFoundation.h>
#import <objc/message.h>

// Original Prefs imports _jbroot from @loader_path/.jbroot/usr/lib/libroothide.dylib.
extern const char *jbroot(const char *logicalPath);

// Observed AltList optional selectors, not implementations supplied by this project.
@protocol TOREAltListOptional
- (instancetype)initWithSpecifier:(PSSpecifier *)specifier;
- (void)setSpecifier:(PSSpecifier *)specifier;
- (void)setTitle:(NSString *)title;
- (void)setParentController:(id)controller;
- (void)setRootController:(id)controller;
@end

static void TOREPostDarwin(NSString *name) {
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
        (__bridge CFStringRef)name, NULL, NULL, true);
}

static void TOREWriteTestRequest(NSDictionary *request, NSString *notification) {
    CFPreferencesSetAppValue(CFSTR("dynamicIslandTestRequest"),
        (__bridge CFPropertyListRef)request, (__bridge CFStringRef)TOREPreferencesDomain);
    CFPreferencesAppSynchronize((__bridge CFStringRef)TOREPreferencesDomain);
    TOREPostDarwin(notification);
}

@implementation TOREDynamicIslandSettingsController

// 0x6424. Resources/DynamicIslandSettings.plist only remaps class names to TORE.
- (NSMutableArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [[self loadSpecifiersFromPlistName:@"DynamicIslandSettings" target:self] mutableCopy];
    }
    return _specifiers;
}

// NoSplit-only read compatibility. Never rewrites the user's stored domain.
- (id)readPreferenceValue:(PSSpecifier *)specifier {
    id value = [super readPreferenceValue:specifier];
    NSString *key = [specifier propertyForKey:@"key"];
    BOOL actionKey = [@[@"MiniIslandTapAction", @"MiniIslandLongPressAction", @"MiniIslandSwipeDownAction"] containsObject:key];
    if (actionKey) {
        if ([value isKindOfClass:NSNumber.class] && [value integerValue] == 2)
            return @"nativeQuickReply";
        if ([value isKindOfClass:NSString.class] &&
            ([value caseInsensitiveCompare:@"notificationSplit"] == NSOrderedSame ||
             [value caseInsensitiveCompare:@"split"] == NSOrderedSame))
            return @"nativeQuickReply";
    }
    return value;
}

// 0x64b4 / 0x6518.
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"通知上岛";
    [TOREPrefsStyle applyStyleToListController:self];
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [TOREPrefsStyle applyStyleToListController:self];
}

// 0x656c. No /var/jb scan, no download, no alternate class invented.
- (BOOL)rh_loadBundleAtLogicalPath:(NSString *)path {
    if (!path.length) return NO;
    const char *mapped = jbroot(path.UTF8String);
    NSString *translated = (mapped && mapped[0]) ? [NSString stringWithUTF8String:mapped] : nil;
    NSArray *candidates = translated ? @[translated, path] : @[path];
    for (NSString *candidate in candidates) {
        NSBundle *bundle = [NSBundle bundleWithPath:candidate];
        if (bundle && [bundle load]) return YES;
    }
    return NO;
}

// 0x6760. Entire specifier (including key/sections/search flags) is passed to AltList.
- (void)openAppSelection:(PSSpecifier *)specifier {
    if (!specifier) return;
    NSString *className = @"ATLApplicationListMultiSelectionController";
    if (!NSClassFromString(className)) {
        [self rh_loadBundleAtLogicalPath:@"/Library/Frameworks/AltList.framework"];
        [self rh_loadBundleAtLogicalPath:@"/Library/PreferenceBundles/AltList.bundle"];
    }
    Class controllerClass = NSClassFromString(className);
    if (!controllerClass) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"无法打开应用列表"
            message:@"请先安装 AltList（com.opa334.altlist）" preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    id<TOREAltListOptional> allocated = [controllerClass alloc];
    id<TOREAltListOptional> controller;
    if ([(id)allocated respondsToSelector:@selector(initWithSpecifier:)]) {
        controller = [allocated initWithSpecifier:specifier];
    } else {
        controller = [(id)allocated init];
        if ([(id)controller respondsToSelector:@selector(setSpecifier:)]) [controller setSpecifier:specifier];
    }
    if (![(id)controller isKindOfClass:PSListController.class]) return;
    [controller setTitle:specifier.name];
    if ([(id)controller respondsToSelector:@selector(setParentController:)]) [controller setParentController:self];
    if ([(id)controller respondsToSelector:@selector(setRootController:)]) [controller setRootController:self.rootController];
    [self.navigationController pushViewController:(UIViewController *)controller animated:YES];
}

// 0x69d0. This writes a request; it does NOT synthesize a local UNNotification.
- (void)testNotification:(id)sender {
    TOREWriteTestRequest(@{@"title": @"通知上岛测试", @"message": @"这是一条测试通知"},
        @"com.local.trollopenisland.notificationisland-testNotification");
}
// 0x6ab4 / 0x6be0: present in binary, but NOT exposed by this version's island plist.
- (void)testPersistentNotification:(id)sender {
    TOREWriteTestRequest(@{@"title": @"通知常驻测试", @"message": @"这是一条通知常驻测试",
        @"resident": @YES, @"requestIdentifier": @"notificationisland-test-notification-persistent"},
        @"com.local.trollopenisland.notificationisland-testNotification");
}
- (void)stopPersistentNotificationTest:(id)sender {
    TOREWriteTestRequest(nil, @"com.local.trollopenisland.notificationisland-stopPersistentNotificationTest");
}

// 0x6c48.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [super tableView:tableView cellForRowAtIndexPath:indexPath];
    [TOREPrefsStyle applyStyleToCell:cell specifier:[self specifierAtIndexPath:indexPath]];
    return cell;
}
@end

@implementation TORENotificationIslandEventSelectionController
// 0x6d0c. Group + twelve PSButtonCell rows. selectedEvent is view state, not a defaults key.
- (NSMutableArray *)specifiers {
    if (!_specifiers) {
        NSSet *blocked = [NSSet setWithArray:TOREReadBlockedEvents()];
        NSMutableArray *items = [NSMutableArray array];
        PSSpecifier *group = [PSSpecifier preferenceSpecifierNamed:@"系统事件" target:self
            set:NULL get:NULL detail:Nil cell:PSGroupCell edit:Nil];
        [group setProperty:@"勾选后，对应的系统事件不会进入通知上岛。可多选。" forKey:@"footerText"];
        [items addObject:group];
        for (NSDictionary *event in TOREIslandEventDefinitions()) {
            NSString *title = event[@"title"], *identifier = event[@"identifier"];
            NSNumber *eventID = event[@"eventID"];
            if (!title.length || !identifier.length || !eventID) continue;
            PSSpecifier *row = [PSSpecifier preferenceSpecifierNamed:title target:self
                set:NULL get:NULL detail:Nil cell:PSButtonCell edit:Nil];
            row.buttonAction = @selector(toggleEventForSpecifier:);
            [row setProperty:eventID forKey:@"eventID"];
            [row setProperty:identifier forKey:@"eventIdentifier"];
            [row setProperty:@([blocked containsObject:eventID]) forKey:@"selectedEvent"];
            NSString *iconName = event[@"iconName"];
            if (iconName.length) {
                [row setProperty:iconName forKey:@"tojIconName"];
                [row setProperty:@"#FF9500" forKey:@"tojIconColor"];
            }
            [items addObject:row];
        }
        _specifiers = items;
    }
    return _specifiers;
}
// 0x77f4 / 0x7858.
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"禁止事件";
    [TOREPrefsStyle applyStyleToListController:self];
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    _specifiers = nil;
    [self reloadSpecifiers];
    [TOREPrefsStyle applyStyleToListController:self];
}
// 0x78d0. Preserves normalized order; toggling writes an NSArray<NSNumber *>.
- (void)toggleEventForSpecifier:(PSSpecifier *)specifier {
    NSNumber *eventID = [specifier propertyForKey:@"eventID"];
    if (![eventID isKindOfClass:NSNumber.class]) return;
    NSMutableArray *blocked = [TOREReadBlockedEvents() mutableCopy];
    NSUInteger index = [blocked indexOfObject:eventID];
    if (index == NSNotFound) [blocked addObject:eventID];
    else [blocked removeObjectAtIndex:index];
    CFPreferencesSetAppValue((__bridge CFStringRef)TOREBlockedEventsKey,
        (__bridge CFArrayRef)[blocked copy], (__bridge CFStringRef)TOREPreferencesDomain);
    CFPreferencesAppSynchronize((__bridge CFStringRef)TOREPreferencesDomain);
    TOREPostDarwin(@"com.local.trollopenisland.notificationisland-updated");
    [specifier setProperty:@((int)(index == NSNotFound)) forKey:@"selectedEvent"];
    [self.table reloadData];
}
// 0x7a78. Does not mutate the default blue button color to an inferred custom color.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [super tableView:tableView cellForRowAtIndexPath:indexPath];
    PSSpecifier *specifier = [self specifierAtIndexPath:indexPath];
    [TOREPrefsStyle applyStyleToCell:cell specifier:specifier];
    BOOL selected = [[specifier propertyForKey:@"selectedEvent"] boolValue];
    cell.accessoryType = selected ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    cell.textLabel.font = [UIFont systemFontOfSize:16 weight:selected ? UIFontWeightSemibold : UIFontWeightRegular];
    cell.textLabel.numberOfLines = 1;
    return cell;
}
@end

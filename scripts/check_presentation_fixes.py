"""Source regression contracts, not UIKit or render-server execution."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
view=(R/'source/Notification/DIMiniNotificationView.m').read_text()
header=(R/'source/Notification/DIMiniNotificationView.h').read_text()
provider=(R/'continuation-provider-r3/source/DIMiniLayoutProvider.m').read_text()
assert '- (void)ni_prepareForPresentation;' in header
assert provider.index('_notificationView.frame=') < provider.index('[_notificationView ni_prepareForPresentation]')
prepare=view.split('- (void)ni_prepareForPresentation {',1)[1].split('- (void)didMoveToWindow {',1)[0]
for text in ['[UIView performWithoutAnimation:', '[self setNeedsLayout]', '[self layoutIfNeeded]', 'NIPrepareNotificationLayerTree(self)', '[CATransaction setDisableActions:YES]']:
 assert text in prepare,text
assert view.index('[view setNeedsDisplay]') < view.index('[view.layer displayIfNeeded]')
assert 'for (UIView *child in view.subviews) NIPrepareNotificationLayerTree(child)' in view
assert 'if (self.window) [self ni_prepareForPresentation]' in view
layout=view.split('- (void)layoutSubviews {',1)[1].split('// Interaction methods',1)[0]
assert layout.index('_scrollLabel.frame =') < layout.index('if (!self.window || [self isResidentLayout]') < layout.index('_scrollAnimationPending = YES')
delayed=layout.split('NINotificationView *view = weakSelf;',1)[1]
assert delayed.index('view->_scrollAnimationPending = NO') < delayed.index('if (!view.window || [view isResidentLayout]) return') < delayed.index('view->_scrollAnimationStarted = YES')
assert '[CATransaction flush]' not in view
assert not any(text in view for text in ['UIScreenDidConnectNotification','isCaptured','captureState','startCapture'])
constraints=provider.split('- (void)updateLayoutConstraintsForResidentState {',1)[1].split('// 1c7e4',1)[0]
for text in ['UIView *container=view.superview;', 'old.count==4', '!constraint.active', 'constraint.firstItem!=view', 'constraint.secondItem!=container', '[NSLayoutConstraint deactivateConstraints:old ?: @[]]']:
 assert text in constraints,text
assert constraints.count('[view.topAnchor constraintEqualToAnchor:container.topAnchor')==1
print('PASS source contracts: owned first-frame preparation, onscreen marquee, active host constraints; not a device render test')

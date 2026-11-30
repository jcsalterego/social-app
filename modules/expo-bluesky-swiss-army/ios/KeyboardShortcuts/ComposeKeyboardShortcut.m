#import "ComposeKeyboardShortcut.h"

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

NSNotificationName const ComposePublishShortcutNotification = @"ComposePublishShortcutNotification";

static BOOL publishShortcutEnabled = NO;
static BOOL globalShortcutsEnabled = NO;

static UIViewController *ComposeRootViewController(void)
{
  for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
    if (![scene isKindOfClass:UIWindowScene.class] ||
        scene.activationState != UISceneActivationStateForegroundActive) {
      continue;
    }
    for (UIWindow *window in ((UIWindowScene *)scene).windows) {
      if (window.isKeyWindow) {
        return window.rootViewController;
      }
    }
  }
  return nil;
}

static NSArray<UIKeyCommand *> *ComposeTextViewKeyCommands(id self, SEL selector)
{
  Class textViewClass = object_getClass(self);
  Class superclass = class_getSuperclass(textViewClass);
  Method superclassMethod = class_getInstanceMethod(superclass, selector);
  NSArray<UIKeyCommand *> *commands = nil;
  if (superclassMethod) {
    IMP implementation = method_getImplementation(superclassMethod);
    commands = ((id (*)(id, SEL))implementation)(self, selector);
  }

  if (!publishShortcutEnabled) {
    return commands ?: @[];
  }

  UIKeyCommand *publishCommand = [UIKeyCommand keyCommandWithInput:@"\r"
                                                    modifierFlags:UIKeyModifierCommand
                                                           action:@selector(bsky_handlePublishShortcut:)];
  return [(commands ?: @[]) arrayByAddingObject:publishCommand];
}

static void ComposeTextViewPublishShortcut(id self, SEL selector, UIKeyCommand *command)
{
  (void)self;
  (void)selector;
  (void)command;
  if (publishShortcutEnabled) {
    [[NSNotificationCenter defaultCenter] postNotificationName:ComposePublishShortcutNotification
                                                        object:nil];
  }
}

static NSArray<UIKeyCommand *> *ComposeRootKeyCommands(id self, SEL selector)
{
  Class rootClass = object_getClass(self);
  Class superclass = class_getSuperclass(rootClass);
  Method superclassMethod = class_getInstanceMethod(superclass, selector);
  NSArray<UIKeyCommand *> *commands = nil;
  if (superclassMethod) {
    IMP implementation = method_getImplementation(superclassMethod);
    commands = ((id (*)(id, SEL))implementation)(self, selector);
  }

  if (!globalShortcutsEnabled) {
    return commands ?: @[];
  }

  UIKeyCommand *composeCommand = [UIKeyCommand keyCommandWithInput:@"n"
                                                   modifierFlags:0
                                                          action:@selector(bsky_handleGlobalShortcut:)];
  UIKeyCommand *searchCommand = [UIKeyCommand keyCommandWithInput:@"/"
                                                  modifierFlags:0
                                                         action:@selector(bsky_handleGlobalShortcut:)];
  return [[commands ?: @[] arrayByAddingObject:composeCommand] arrayByAddingObject:searchCommand];
}

static BOOL ComposeRootCanBecomeFirstResponder(id self, SEL selector)
{
  (void)self;
  (void)selector;
  return YES;
}

static void ComposeRootGlobalShortcut(id self, SEL selector, UIKeyCommand *command)
{
  (void)self;
  (void)selector;
  if (globalShortcutsEnabled) {
    [[NSNotificationCenter defaultCenter] postNotificationName:@"GlobalKeyboardShortcutNotification"
                                                        object:command.input];
  }
}

@implementation ComposeKeyboardShortcut

+ (void)installOnTextView
{
  Class textViewClass = NSClassFromString(@"RCTUITextView");
  if (!textViewClass) {
    return;
  }

  SEL keyCommandsSelector = @selector(keyCommands);
  Method existingMethod = class_getInstanceMethod(textViewClass, keyCommandsSelector);
  if (existingMethod &&
      class_getMethodImplementation(textViewClass, keyCommandsSelector) != (IMP)ComposeTextViewKeyCommands) {
    class_addMethod(textViewClass,
                    keyCommandsSelector,
                    (IMP)ComposeTextViewKeyCommands,
                    method_getTypeEncoding(existingMethod));
  }

  class_addMethod(textViewClass,
                  @selector(bsky_handlePublishShortcut:),
                  (IMP)ComposeTextViewPublishShortcut,
                  "v@:@");
}

+ (void)setPublishShortcutEnabled:(BOOL)enabled
{
  [self installOnTextView];
  publishShortcutEnabled = enabled;
}

+ (void)setGlobalShortcutsEnabled:(BOOL)enabled
{
  globalShortcutsEnabled = enabled;
  UIViewController *rootViewController = ComposeRootViewController();
  if (!rootViewController) {
    return;
  }

  Class rootClass = object_getClass(rootViewController);
  SEL keyCommandsSelector = @selector(keyCommands);
  Method existingMethod = class_getInstanceMethod(rootClass, keyCommandsSelector);
  if (existingMethod &&
      class_getMethodImplementation(rootClass, keyCommandsSelector) != (IMP)ComposeRootKeyCommands) {
    class_addMethod(rootClass,
                    keyCommandsSelector,
                    (IMP)ComposeRootKeyCommands,
                    method_getTypeEncoding(existingMethod));
  }
  class_addMethod(rootClass,
                  @selector(canBecomeFirstResponder),
                  (IMP)ComposeRootCanBecomeFirstResponder,
                  "B@:");
  class_addMethod(rootClass,
                  @selector(bsky_handleGlobalShortcut:),
                  (IMP)ComposeRootGlobalShortcut,
                  "v@:@");

  if (enabled) {
    [rootViewController becomeFirstResponder];
  }
}

@end

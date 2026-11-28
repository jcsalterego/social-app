#import "ComposeKeyboardShortcut.h"

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

NSNotificationName const ComposePublishShortcutNotification = @"ComposePublishShortcutNotification";

static BOOL publishShortcutEnabled = NO;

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

@end

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ComposeKeyboardShortcut : NSObject

+ (void)installOnTextView;
+ (void)setPublishShortcutEnabled:(BOOL)enabled;
+ (void)setGlobalShortcutsEnabled:(BOOL)enabled;

@end

FOUNDATION_EXPORT NSNotificationName const ComposePublishShortcutNotification;

NS_ASSUME_NONNULL_END

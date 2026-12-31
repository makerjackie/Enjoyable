//
//  NJOutputKeyPress.m
//  Enjoy
//
//  Created by Sam McCall on 5/05/09.
//

#import "NJOutputKeyPress.h"

#import "NJKeyInputField.h"

// Arrow, function and keypad keys carry the "fn" and "numeric pad"
// flags. A new event inherits whatever flags the last posted key left
// behind, so a "4" sent after an arrow can be read as a keypad 4. Take
// those two flags from a source that never posts anything, and keep
// any other modifiers, such as a held Shift.
static void PostKey(CGKeyCode keyCode, bool down) {
    static CGEventSourceRef cleanSource;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        cleanSource = CGEventSourceCreate(kCGEventSourceStatePrivate);
    });

    const CGEventFlags keyFlags = kCGEventFlagMaskSecondaryFn
                                | kCGEventFlagMaskNumericPad;
    CGEventRef event = CGEventCreateKeyboardEvent(NULL, keyCode, down);
    CGEventRef clean = CGEventCreateKeyboardEvent(cleanSource, keyCode, down);
    CGEventSetFlags(event, (CGEventGetFlags(event) & ~keyFlags)
                           | (CGEventGetFlags(clean) & keyFlags));
    CGEventPost(kCGHIDEventTap, event);
    CFRelease(clean);
    CFRelease(event);
}

@implementation NJOutputKeyPress

+ (NSString *)serializationCode {
    return @"key press";
}

- (NSDictionary *)serialize {
    return _keyCode != NJKeyInputFieldEmpty
        ? @{ @"type": self.class.serializationCode, @"key": @(_keyCode) }
        : nil;
}

+ (NJOutput *)outputWithSerialization:(NSDictionary *)serialization {
    NJOutputKeyPress *output = [[NJOutputKeyPress alloc] init];
    output.keyCode = [serialization[@"key"] shortValue];
    return output;
}

- (void)trigger {
    if (_keyCode != NJKeyInputFieldEmpty) {
        PostKey(_keyCode, true);
    }
}

- (void)untrigger {
    if (_keyCode != NJKeyInputFieldEmpty) {
        PostKey(_keyCode, false);
    }
}

@end

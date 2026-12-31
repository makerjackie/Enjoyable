//
//  NJInputTrigger.m
//  Enjoyable
//

#import "NJInputTrigger.h"

static const float kDeadZone = 0.25f;

@implementation NJInputTrigger {
    CFIndex _min;
    CFIndex _max;
}

- (id)initWithElement:(IOHIDElementRef)element
                index:(int)index
               parent:(NJInputPathElement *)parent
{
    self = [super initWithName:NJINPUT_NAME(NSLocalizedString(@"trigger %d", @"trigger name"), index)
                           eid:NJINPUT_EID("Trigger", index)
                       element:element
                        parent:parent];
    if (self) {
        _min = IOHIDElementGetLogicalMin(element);
        _max = IOHIDElementGetLogicalMax(element);
    }
    return self;
}

// How far the trigger is pulled, from 0 (released) to 1.
- (float)pullForValue:(IOHIDValueRef)value {
    return (float)(IOHIDValueGetIntegerValue(value) - _min) / (float)(_max - _min);
}

- (id)findSubInputForValue:(IOHIDValueRef)value {
    return [self pullForValue:value] > kDeadZone ? self : nil;
}

- (void)notifyEvent:(IOHIDValueRef)value {
    float pull = [self pullForValue:value];
    self.active = pull > kDeadZone;
    self.magnitude = self.active ? pull : 0;
}

@end

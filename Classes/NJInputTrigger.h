//
//  NJInputTrigger.h
//  Enjoyable
//

#import "NJInput.h"

// A one-directional analog control, such as a gamepad trigger. It
// rests at its minimum value, unlike an axis, which rests in the middle.
@interface NJInputTrigger : NJInput

- (id)initWithElement:(IOHIDElementRef)element
                index:(int)index
               parent:(NJInputPathElement *)parent;

@end

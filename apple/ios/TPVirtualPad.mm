#import "TPVirtualPad.h"

#include <SDL3/SDL.h>

#include <algorithm>
#include <cmath>

@implementation TPVirtualPad {
    SDL_Joystick *_joystick;
}

+ (instancetype)sharedPad {
    static TPVirtualPad *shared = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        shared = [[TPVirtualPad alloc] init];
    });
    return shared;
}

- (void)attach {
    if (_joystick != nullptr)
        return;
    SDL_VirtualJoystickDesc desc;
    SDL_INIT_INTERFACE(&desc);
    desc.type = SDL_JOYSTICK_TYPE_GAMEPAD;
    desc.naxes = SDL_GAMEPAD_AXIS_COUNT;
    desc.nbuttons = SDL_GAMEPAD_BUTTON_COUNT;
    desc.name = "TheftPad Touch Controls";
    SDL_JoystickID identifier = SDL_AttachVirtualJoystick(&desc);
    _joystick = identifier ? SDL_OpenJoystick(identifier) : nullptr;
    if (_joystick == nullptr)
        SDL_Log("TheftPad: no virtual gamepad for the touch controls: %s", SDL_GetError());
    else
        SDL_Log("TheftPad: touch controls attached as gamepad %u", (unsigned)identifier);
}

- (void)setButton:(SDL_GamepadButton)button down:(BOOL)down {
    if (_joystick != nullptr)
        SDL_SetJoystickVirtualButton(_joystick, button, down);
}

- (void)setAxis:(SDL_GamepadAxis)axis value:(float)value {
    if (_joystick == nullptr)
        return;
    BOOL trigger = axis == SDL_GAMEPAD_AXIS_LEFT_TRIGGER || axis == SDL_GAMEPAD_AXIS_RIGHT_TRIGGER;
    float clamped = std::clamp(value, trigger ? 0.0f : -1.0f, 1.0f);
    SDL_SetJoystickVirtualAxis(_joystick, axis, (Sint16)std::lround(clamped * SDL_JOYSTICK_AXIS_MAX));
}

- (void)tapButton:(SDL_GamepadButton)button {
    [self setButton:button down:YES];
    // reG2 reads the pads once per logic step (30 a second): held for several steps.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        [self setButton:button down:NO];
    });
}

- (void)releaseAll {
    for (int button = 0; button < SDL_GAMEPAD_BUTTON_COUNT; button++)
        [self setButton:(SDL_GamepadButton)button down:NO];
    for (int axis = 0; axis < SDL_GAMEPAD_AXIS_COUNT; axis++)
        [self setAxis:(SDL_GamepadAxis)axis value:0.0f];
}

@end

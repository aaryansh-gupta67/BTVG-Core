// Illustrative BTVG:Core C/C++ sketch.
// API names become real when the SDK is implemented.
#include <btvg_core.h>
int main(void) {
    btvg_gpio_config(LED_BUILTIN, BTVG_GPIO_OUTPUT);
    for (;;) {
        btvg_gpio_toggle(LED_BUILTIN);
        btvg_delay_ms(500);
    }
}

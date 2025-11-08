/*
 * Multi-architecture example application
 */

#include "common.h"

extern void uart_init(void);
extern void uart_puts(const char* str);

int main(void) {
    system_init();
    uart_init();

#if defined(TARGET_CORTEX_M4)
    uart_puts("Running on ARM Cortex-M4\r\n");
#elif defined(TARGET_POWERPC)
    uart_puts("Running on PowerPC\r\n");
#elif defined(TARGET_ARM64)
    uart_puts("Running on ARM64\r\n");
#else
    uart_puts("Running on unknown platform\r\n");
#endif

    while (1) {
        delay_ms(1000);
        uart_puts("Heartbeat...\r\n");
    }

    return 0;
}

#if defined(TARGET_CORTEX_M4)
void Reset_Handler(void) {
    main();
    while (1);
}
#else
void _start(void) {
    main();
    while (1);
}
#endif

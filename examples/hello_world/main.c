/*
 * Simple Hello World example for embedded systems
 */

#include <stdint.h>

// External functions (typically provided by startup code or BSP)
extern void uart_init(void);
extern void uart_putchar(char c);

void uart_puts(const char* str) {
    while (*str) {
        uart_putchar(*str++);
    }
}

int main(void) {
    uart_init();
    uart_puts("Hello, World from Green Hills embedded system!\r\n");

    // Loop forever
    while (1) {
        __asm("nop");
    }

    return 0;
}

// Reset handler - entry point for the application
void Reset_Handler(void) {
    // Call main
    main();

    // Should never reach here
    while (1);
}

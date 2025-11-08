/*
 * Example using a library with Green Hills toolchain
 */

#include "math_utils.h"
#include <stdint.h>

// External UART functions
extern void uart_init(void);
extern void uart_print_uint32(uint32_t value);
extern void uart_puts(const char* str);

int main(void) {
    uart_init();

    uint32_t sensor_data[] = {100, 250, 175, 300, 150, 225};
    uint32_t count = sizeof(sensor_data) / sizeof(sensor_data[0]);

    uint32_t avg = calculate_average(sensor_data, count);
    uint32_t max = find_max(sensor_data, count);
    uint32_t min = find_min(sensor_data, count);

    uart_puts("Sensor Statistics:\r\n");
    uart_puts("Average: ");
    uart_print_uint32(avg);
    uart_puts("\r\nMax: ");
    uart_print_uint32(max);
    uart_puts("\r\nMin: ");
    uart_print_uint32(min);
    uart_puts("\r\n");

    while (1) {
        __asm("nop");
    }

    return 0;
}

void Reset_Handler(void) {
    main();
    while (1);
}

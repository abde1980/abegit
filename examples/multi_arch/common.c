/*
 * Common library implementation
 */

#include "common.h"

static volatile uint32_t system_ticks = 0;

void system_init(void) {
    // Initialize system tick counter
    system_ticks = 0;
}

uint32_t get_system_tick(void) {
    return system_ticks;
}

void delay_ms(uint32_t ms) {
    uint32_t start = system_ticks;
    while ((system_ticks - start) < ms) {
        __asm("nop");
    }
}

// SysTick handler (called every 1ms)
void SysTick_Handler(void) {
    system_ticks++;
}

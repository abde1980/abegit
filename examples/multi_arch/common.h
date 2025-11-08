/*
 * Common library header for multi-architecture support
 */

#ifndef COMMON_H
#define COMMON_H

#include <stdint.h>

/**
 * Initialize the system
 */
void system_init(void);

/**
 * Get the current system tick count
 */
uint32_t get_system_tick(void);

/**
 * Delay for specified milliseconds
 */
void delay_ms(uint32_t ms);

#endif // COMMON_H

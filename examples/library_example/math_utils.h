/*
 * Math utility library header
 */

#ifndef MATH_UTILS_H
#define MATH_UTILS_H

#include <stdint.h>

/**
 * Calculate the average of an array of integers
 */
uint32_t calculate_average(const uint32_t* data, uint32_t count);

/**
 * Find the maximum value in an array
 */
uint32_t find_max(const uint32_t* data, uint32_t count);

/**
 * Find the minimum value in an array
 */
uint32_t find_min(const uint32_t* data, uint32_t count);

#endif // MATH_UTILS_H

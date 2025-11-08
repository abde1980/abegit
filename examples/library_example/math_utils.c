/*
 * Math utility library implementation
 */

#include "math_utils.h"

uint32_t calculate_average(const uint32_t* data, uint32_t count) {
    if (count == 0) {
        return 0;
    }

    uint64_t sum = 0;
    for (uint32_t i = 0; i < count; i++) {
        sum += data[i];
    }

    return (uint32_t)(sum / count);
}

uint32_t find_max(const uint32_t* data, uint32_t count) {
    if (count == 0) {
        return 0;
    }

    uint32_t max = data[0];
    for (uint32_t i = 1; i < count; i++) {
        if (data[i] > max) {
            max = data[i];
        }
    }

    return max;
}

uint32_t find_min(const uint32_t* data, uint32_t count) {
    if (count == 0) {
        return 0;
    }

    uint32_t min = data[0];
    for (uint32_t i = 1; i < count; i++) {
        if (data[i] < min) {
            min = data[i];
        }
    }

    return min;
}

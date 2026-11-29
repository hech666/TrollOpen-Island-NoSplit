#pragma once
#include <math.h>

/* Original arm64e 0x14e68..0x14eb0, no fast-math assumptions.
 * Call only after the recognizer's state is Began or Changed.
 * Velocity.x is intentionally absent: the original never uses it.
 * >= is intentional: the fccmp/b.lt sequence rejects unordered NaN.
 */
static inline int TOREIslandPanPasses(double translationX,
                                    double translationY,
                                    double velocityY) {
    return (velocityY > 180.0 || translationY > 22.0)
        && fabs(translationY) >= fabs(translationX) * 1.15
        && (velocityY >= -80.0 || translationY > 30.0);
}

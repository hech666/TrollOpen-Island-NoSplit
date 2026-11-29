// Exact three-flag normal-return protocol from 0x2ebd4..0x2ed00 and 0x32800.
#ifndef TORE_ISLAND_BANNER_STATE_H
#define TORE_ISLAND_BANNER_STATE_H
#include <stdbool.h>
typedef struct { bool success, finished, originalCommitted; } TOREIslandBannerState;
static inline bool TOREIslandBannerCompletion(TOREIslandBannerState *s, bool success) {
    s->success = success;
    s->finished = true;
    return !success && s->originalCommitted;
}
static inline bool TOREIslandBannerOriginalDidReturn(TOREIslandBannerState *s) {
    s->originalCommitted = true;
    return !s->success && s->finished;
}
#endif

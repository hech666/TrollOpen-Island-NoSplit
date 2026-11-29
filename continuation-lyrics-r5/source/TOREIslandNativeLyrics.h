#pragma once
#import "TOJBRLyrics.h"

// Native-only integration. Compile the existing Label/Semantics sources with
// -DTOJBRLyricsLabel=DILyricsDoubleScrollLabel (all translation units).
// There is deliberately no runtime class alias or permissive resolver fallback.
FOUNDATION_EXPORT TOJBRLyricsAuthorization TORELyricsR5Authorization(void);
FOUNDATION_EXPORT BOOL TORELyricsR5Gate(NSString *action, NSString *context);
FOUNDATION_EXPORT void TORELyricsR5Install(void);

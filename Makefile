include ./TrollOpenIslandNoSplitBuild.mk
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = NotificationIsland
TORE_COMPONENT_DIRS = source/Notification source/Runtime source/Lyrics continuation-provider-r3/source continuation-element-r3/source continuation-presentation-r3/source continuation-cleanup-r3/source r3-integration/source continuation-element-r4/source continuation-cleanup-r4/source continuation-helpers-r4/source continuation-core-r4/source continuation-resolver-r4/source continuation-policy-r4/source continuation-support-r4/source continuation-hooks-r4/source r4-integration/source continuation-lyrics-r5/source
NotificationIsland_FILES = $(filter-out source/Lyrics/TOJBRLyricsAdapter.mm,$(foreach d,$(TORE_COMPONENT_DIRS),$(wildcard $(d)/*.m) $(wildcard $(d)/*.mm)))
NotificationIsland_LDFLAGS = -Wl,-undefined,error
NotificationIsland_CFLAGS = $(TORE_NOSPLIT_FLAGS) $(foreach d,$(TORE_COMPONENT_DIRS),-I$(TORE_NOSPLIT_ROOT)/$(d)) -DTOREIslandManagerState=NIIslandManager -DTORE_ELEMENT_LAYOUT_PROVIDER_HEADER=\"DIMiniLayoutProvider.h\" -DTOJBRLyricsLabel=NILyricsLabel
NotificationIsland_CCFLAGS = -std=c++17
NotificationIsland_FRAMEWORKS = UIKit Foundation CoreFoundation Security QuartzCore CoreGraphics
NotificationIsland_PRIVATE_FRAMEWORKS = SpringBoard
NotificationIsland_LIBRARIES = substrate roothide

include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += Prefs
include $(THEOS_MAKE_PATH)/aggregate.mk

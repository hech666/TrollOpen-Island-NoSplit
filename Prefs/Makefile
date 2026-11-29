include ../TrollOpenIslandNoSplitBuild.mk
include $(THEOS)/makefiles/common.mk
BUNDLE_NAME = TrollOpenIslandNoSplitPrefs
TrollOpenIslandNoSplitPrefs_FILES = $(wildcard ../source/Preferences/*.m)
TrollOpenIslandNoSplitPrefs_CFLAGS = $(TORE_NOSPLIT_FLAGS) -Wno-error=deprecated-declarations -I$(TORE_NOSPLIT_ROOT)/source/Preferences
TrollOpenIslandNoSplitPrefs_FRAMEWORKS = UIKit Foundation CoreFoundation
TrollOpenIslandNoSplitPrefs_PRIVATE_FRAMEWORKS = Preferences
TrollOpenIslandNoSplitPrefs_LDFLAGS = -Wl,-undefined,error
TrollOpenIslandNoSplitPrefs_LIBRARIES = roothide
TrollOpenIslandNoSplitPrefs_INSTALL_PATH = /Library/PreferenceBundles
TrollOpenIslandNoSplitPrefs_RESOURCE_DIRS = ../source/Preferences/Resources
include $(THEOS_MAKE_PATH)/bundle.mk

include ../TrollOpenIslandNoSplitBuild.mk
include $(THEOS)/makefiles/common.mk
BUNDLE_NAME = NotificationIslandPrefs
NotificationIslandPrefs_FILES = $(wildcard ../source/Preferences/*.m)
NotificationIslandPrefs_CFLAGS = $(TORE_NOSPLIT_FLAGS) -Wno-error=deprecated-declarations -I$(TORE_NOSPLIT_ROOT)/source/Preferences
NotificationIslandPrefs_FRAMEWORKS = UIKit Foundation CoreFoundation
NotificationIslandPrefs_PRIVATE_FRAMEWORKS = Preferences
NotificationIslandPrefs_LDFLAGS = -Wl,-undefined,error
NotificationIslandPrefs_LIBRARIES = roothide
NotificationIslandPrefs_INSTALL_PATH = /Library/PreferenceBundles
NotificationIslandPrefs_RESOURCE_DIRS = ../source/Preferences/Resources
NotificationIslandPrefs_RESOURCE_FILES = Info.plist
include $(THEOS_MAKE_PATH)/bundle.mk

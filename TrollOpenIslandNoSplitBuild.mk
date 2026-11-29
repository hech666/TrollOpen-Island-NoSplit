TORE_NOSPLIT_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
ARCHS := arm64e
TARGET := iphone:clang:16.5:16.0
DEBUG ?= 0
FINALPACKAGE ?= 1
TORE_NOSPLIT_FLAGS = -fobjc-arc -fblocks -fexceptions -fobjc-exceptions -fobjc-arc-exceptions -Wall -Wextra -Werror -Wno-unused-parameter

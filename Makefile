ARCHS = armv7 arm64
TARGET = iphone:clang:9.3:7.0
INSTALL_TARGET_PROCESSES = Spotify

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SpofiPadSpoof

SpofiPadSpoof_FILES = src/Tweak.m
SpofiPadSpoof_CFLAGS = -fobjc-arc -Wall -fno-autolink
SpofiPadSpoof_LDFLAGS = -Wl,-undefined,dynamic_lookup
SpofiPadSpoof_FRAMEWORKS = Foundation UIKit CoreFoundation

include $(THEOS_MAKE_PATH)/tweak.mk

# Build iOS jailbreak (Theos) :  make package FINALPACKAGE=1
# Schéma rootless (Dopamine…) :  make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
TARGET := iphone:clang:latest:16.0
ARCHS ?= arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

TWEAK_NAME = OneScriptX

OneScriptX_FILES = \
	Sources/OneScriptXDashboard.swift \
	Sources/OneScriptXLoader.swift \
	Sources/OneScriptXInit.m
OneScriptX_CFLAGS = -fobjc-arc
OneScriptX_SWIFTFLAGS = -swift-version 5
OneScriptX_FRAMEWORKS = SwiftUI UIKit Foundation

include $(THEOS)/makefiles/common.mk
include $(THEOS)/tweak.mk

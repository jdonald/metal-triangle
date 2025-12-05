APP_NAME := MetalTriangleApp
BUILD_DIR := build
APP_BUNDLE := $(BUILD_DIR)/$(APP_NAME).app
APP_BIN := $(APP_BUNDLE)/Contents/MacOS/$(APP_NAME)
SRC := src/MetalTriangleApp.mm
PLIST := src/Info.plist

CXX := clang++
CXXFLAGS := -std=c++17 -fobjc-arc -ObjC++ -Wall -Wextra -Wpedantic
LDFLAGS := -framework Cocoa -framework Metal -framework MetalKit -framework QuartzCore

.PHONY: app bundle run clean

app: $(APP_BIN)

bundle: $(APP_BIN)

$(APP_BIN): $(SRC) $(PLIST)
	@mkdir -p $(APP_BUNDLE)/Contents/MacOS
	@mkdir -p $(APP_BUNDLE)/Contents/Resources
	$(CXX) $(CXXFLAGS) -o $(BUILD_DIR)/$(APP_NAME) $(SRC) $(LDFLAGS)
	@cp $(BUILD_DIR)/$(APP_NAME) $(APP_BIN)
	@cp $(PLIST) $(APP_BUNDLE)/Contents/Info.plist

run: bundle
	open $(APP_BUNDLE)

clean:
	rm -rf $(BUILD_DIR)

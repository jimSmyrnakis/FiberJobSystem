CC      := gcc
AR      := ar
ASM     := nasm

SRC_DIR := src
INC_DIR := inc

# headers from src (recursively) that should be available in inc
INC_SRC_HEADERS := $(shell find $(SRC_DIR) -name '*.h')
INC_HEADERS := $(patsubst $(SRC_DIR)/%,$(INC_DIR)/%,$(INC_SRC_HEADERS))

#----------------------------------------------------------
# Architecture detection
#----------------------------------------------------------
UNAME_M := $(shell uname -m)

ifeq ($(UNAME_M),x86_64)
    ARCH := x64
    AFLAGS := -f elf64

else ifeq ($(UNAME_M),i386)
    ARCH := x86
    AFLAGS := -f elf32

else ifeq ($(UNAME_M),i686)
    ARCH := x86
    AFLAGS := -f elf32

else ifeq ($(UNAME_M),aarch64)
    ARCH := arm64
    AFLAGS := -f elf64   # adjust if needed

else
    $(error Unsupported architecture: $(UNAME_M))
endif

#----------------------------------------------------------
# Source discovery
#----------------------------------------------------------
C_SRCS := $(shell find $(SRC_DIR) -name '*.c')

# architecture-specific ASM selection
# prefer assembly placed under Linux/$(ARCH) directories, but also accept
# files named *_$(ARCH).asm anywhere under src
ASM_SRCS := $(shell find $(SRC_DIR) -path '*/Linux/$(ARCH)/*.asm' -o -name '*_$(ARCH).asm')

#----------------------------------------------------------
# Build configurations
#----------------------------------------------------------
DEBUG_OBJ_DIR := obj/LinuxX64/Debug
DEBUG_LIB_DIR := lib/LinuxX64/Debug
DEBUG_LIB     := $(DEBUG_LIB_DIR)/libjob_system.a

RELEASE_OBJ_DIR := obj/LinuxX64/Release
RELEASE_LIB_DIR := lib/LinuxX64/Release
RELEASE_LIB     := $(RELEASE_LIB_DIR)/libjob_system.a

DEBUG_CFLAGS   := -Wall -Wextra -g -O0 -DDebug -I./inc
RELEASE_CFLAGS := -Wall -Wextra -O2 -DNDEBUG -I./inc

#----------------------------------------------------------
# Object lists
#----------------------------------------------------------
DEBUG_C_OBJS := $(patsubst $(SRC_DIR)/%.c,$(DEBUG_OBJ_DIR)/%.o,$(C_SRCS))
DEBUG_ASM_OBJS := $(patsubst $(SRC_DIR)/%.asm,$(DEBUG_OBJ_DIR)/%.o,$(ASM_SRCS))
DEBUG_OBJS := $(DEBUG_C_OBJS) $(DEBUG_ASM_OBJS)

RELEASE_C_OBJS := $(patsubst $(SRC_DIR)/%.c,$(RELEASE_OBJ_DIR)/%.o,$(C_SRCS))
RELEASE_ASM_OBJS := $(patsubst $(SRC_DIR)/%.asm,$(RELEASE_OBJ_DIR)/%.o,$(ASM_SRCS))
RELEASE_OBJS := $(RELEASE_C_OBJS) $(RELEASE_ASM_OBJS)

#----------------------------------------------------------
# Targets
#----------------------------------------------------------
.PHONY: all debug release clean

all: debug release

debug: inc $(DEBUG_LIB)
release: inc $(RELEASE_LIB)

#----------------------------------------------------------
# Generate include folder and headers
#----------------------------------------------------------
.PHONY: inc
inc: $(INC_HEADERS) $(INC_DIR)/job_system.h

$(INC_DIR)/%.h: $(SRC_DIR)/%.h
	@mkdir -p $(dir $@)
	cp $< $@

$(INC_DIR)/job_system.h: $(INC_HEADERS)
	@mkdir -p $(dir $@)
	@printf "" > $@
	@for h in $(INC_HEADERS); do \
		rel=$${h#$(INC_DIR)/}; \
		printf '#include "%s"\n' "$$rel" >> $@; \
	done

#----------------------------------------------------------
# Libraries
#----------------------------------------------------------
$(DEBUG_LIB): $(DEBUG_OBJS)
	@mkdir -p $(dir $@)
	$(AR) rcs $@ $^

$(RELEASE_LIB): $(RELEASE_OBJS)
	@mkdir -p $(dir $@)
	$(AR) rcs $@ $^

#----------------------------------------------------------
# C compilation
#----------------------------------------------------------
$(DEBUG_OBJ_DIR)/%.o: $(SRC_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(DEBUG_CFLAGS) -MMD -MP -c $< -o $@

$(RELEASE_OBJ_DIR)/%.o: $(SRC_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(RELEASE_CFLAGS) -MMD -MP -c $< -o $@

#----------------------------------------------------------
# Assembly (architecture-selected)
#----------------------------------------------------------
$(DEBUG_OBJ_DIR)/%.o: $(SRC_DIR)/%.asm
	@mkdir -p $(dir $@)
	$(ASM) $(AFLAGS) $< -o $@

$(RELEASE_OBJ_DIR)/%.o: $(SRC_DIR)/%.asm
	@mkdir -p $(dir $@)
	$(ASM) $(AFLAGS) $< -o $@

#----------------------------------------------------------
# Cleanup
#----------------------------------------------------------
clean:
	rm -rf ./obj ./lib ./inc

#----------------------------------------------------------
# Dependencies
#----------------------------------------------------------
-include $(DEBUG_OBJS:.o=.d)
-include $(RELEASE_OBJS:.o=.d)
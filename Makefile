# The TOS/x86 SDK: builds mintlib (the C library) and gemlib (AES and VDI) for
# both kinds of TOS/x86, and gathers their headers:
#   build/include/                         headers
#   build/i386/  crt0.o libc.a libgem.a    for the 32-bit system
#   build/x32/   the same for the 64-bit one (x32: 32-bit pointers)
# Then use bin/i386-tos-gcc and bin/x32-tos-gcc like any gcc.
#
# Needs clang, lld, llvm-ar, Python 3 and GNU make. MINTLIB and GEMLIB are
# checkouts of those libraries on their x86 branches.

CC      := clang
AR      := llvm-ar
MINTLIB ?= $(CURDIR)/mintlib
GEMLIB  ?= $(CURDIR)/gemlib

ifeq ($(wildcard $(MINTLIB)/x86/crt0.S),)
$(error no mintlib with TOS/x86 support in $(MINTLIB): see README.md)
endif
ifeq ($(wildcard $(GEMLIB)/SRCFILES),)
$(error no gemlib in $(GEMLIB): see README.md)
endif

CLANG_INC  := $(shell $(CC) -print-resource-dir)/include
TARGET_i386 := --target=i686-elf -march=i386
TARGET_x32  := --target=x86_64-unknown-linux-gnux32
CFLAGS_COMMON := -nostdinc -isystem $(MINTLIB)/include -isystem $(GEMLIB) -isystem $(CLANG_INC) -D__MINT__ \
	-fgnu89-inline -fno-pic -fno-stack-protector -O2 -w \
	-ffile-prefix-map=$(MINTLIB)=mintlib -ffile-prefix-map=$(GEMLIB)=gemlib

MINTLIB_SRC := $(shell python3 tools/mintlib-srcs.py $(MINTLIB)) x86/x86sys.c x86/itoa.c
GEMLIB_SRC  := $(shell python3 tools/makevar.py $(GEMLIB)/SRCFILES COBJS)
GENERATED   := $(MINTLIB)/include/features.h $(MINTLIB)/include/linker.h $(GEMLIB)/mt_gem.h

all: i386 x32 headers

# one after the other: a parallel make must not run the two at once
$(MINTLIB)/include/linker.h: $(MINTLIB)/include/linker.h.in $(MINTLIB)/include/features.h
	$(MAKE) -s -C $(MINTLIB)/include linker.h
$(MINTLIB)/include/features.h: $(MINTLIB)/include/features.h.in
	$(MAKE) -s -C $(MINTLIB)/include features.h
$(GEMLIB)/mt_gem.h: $(GEMLIB)/mt_gem.h.in $(GEMLIB)/VERSION
	$(MAKE) -s -C $(GEMLIB) mt_gem.h

headers: $(GENERATED)
	@mkdir -p build/include
	cd $(MINTLIB)/include && find . -name '*.h' | cpio -pdmu --quiet $(CURDIR)/build/include
	cp $(GEMLIB)/gem.h $(GEMLIB)/gemx.h $(GEMLIB)/mt_gem.h $(GEMLIB)/mt_gemx.h build/include/

# $(1) i386 or x32
define RULES
build/$(1)/mintlib/%.o: $(MINTLIB)/%.c $(GENERATED)
	@mkdir -p $$(@D)
	$$(CC) $(TARGET_$(1)) $(CFLAGS_COMMON) -I$$(<D) -I$(MINTLIB) -I$(MINTLIB)/mintlib -I$(MINTLIB)/stdlib \
	  -DHAVE_CONFIG_H -D_LIBC -D_REENTRANT -DVERSION='"0.60.1"' \
	  $$(if $$(filter string/% x86/% stdlib/calloc.c,$$*.c),-ffreestanding -fno-builtin) -c $$< -o $$@
build/$(1)/mintlib/%.o: $(MINTLIB)/%.S
	@mkdir -p $$(@D)
	$$(CC) $(TARGET_$(1)) -c $$< -o $$@
build/$(1)/gemlib/%.o: $(GEMLIB)/%.c $(GENERATED)
	@mkdir -p $$(@D)
	$$(CC) $(TARGET_$(1)) $(CFLAGS_COMMON) -I$(GEMLIB) -c $$< -o $$@
build/$(1)/crt0.o: $(MINTLIB)/x86/crt0.S
	@mkdir -p $$(@D)
	$$(CC) $(TARGET_$(1)) -c $$< -o $$@
build/$(1)/libc.a: $(MINTLIB_SRC:%.c=build/$(1)/mintlib/%.o) build/$(1)/mintlib/x86/trap.o build/$(1)/mintlib/x86/setjmp.o
	$(AR) rcs $$@ $$^
build/$(1)/libgem.a: $(GEMLIB_SRC:%.c=build/$(1)/gemlib/%.o)
	$(AR) rcs $$@ $$^
$(1): build/$(1)/crt0.o build/$(1)/libc.a build/$(1)/libgem.a
endef
$(eval $(call RULES,i386))
$(eval $(call RULES,x32))

examples: all
	bin/i386-tos-gcc -O2 -Wall -o build/HELLO.TOS examples/hello.c
	bin/i386-tos-gcc -O2 -Wall -o build/WINDOW.PRG examples/window.c -lgem
	bin/x32-tos-gcc -O2 -Wall -o build/HELLO64.TOS examples/hello.c
	bin/x32-tos-gcc -O2 -Wall -o build/WINDOW64.PRG examples/window.c -lgem

.PHONY: all headers i386 x32 examples

# TOS/x86 SDK

Build programs for TOS/x86, Atari's TOS running on a PC. It has the C library
([mintlib](https://github.com/freemint/mintlib)) and the GEM bindings
([gemlib](https://github.com/freemint/gemlib)) that Atari programs use, behind a
command that works like gcc. A clean C program for the Atari often builds as it is.

This is only the SDK. TOS/x86 itself is not here.

## Setting up

You need clang, lld, llvm-ar, Python 3, GNU make and cpio.

    git clone -b x86 https://github.com/slaapliedje/mintlib
    git clone -b x86 https://github.com/slaapliedje/gemlib
    make examples

(both inside this directory; `make MINTLIB=... GEMLIB=...` uses copies elsewhere)

## Using it

    bin/i386-tos-gcc -O2 -o HELLO.TOS  examples/hello.c           # 32-bit TOS/x86
    bin/i386-tos-gcc -O2 -o WINDOW.PRG examples/window.c -lgem
    bin/x32-tos-gcc  -O2 -o HELLO.TOS  examples/hello.c           # 64-bit TOS/x86

A program for one kind of TOS/x86 does not run on the other. 68000 options such as
`-m68000` are ignored, so a Makefile for `m68k-atari-mint-gcc` may need only another
prefix. [Fbench](https://github.com/FrankBRetro/fbench) with its TOS/x86 changes, for one:

    PATH=/path/to/tosx86-sdk/bin:$PATH make CROSS=i386-tos-

## What is different from the Atari

- **`int` is 32 bits**, as with `m68k-atari-mint-gcc`. There is no `-mshort`. Pointers and
  `long` are 32 bits on both kinds.
- **Little-endian.** Files, resources and packed structures are where this shows. The AES
  converts `.RSC` files itself.
- **Low memory can't be read**, in supervisor mode either. Ask for a system variable by its
  Atari address: `Ssystem(S_GETLVAL, 0x4BAL, 0L)`.
- **No Line-A and no Atari hardware registers.** GEMDOS, BIOS, XBIOS, VDI and AES calls work.
- **The screen is packed pixels** at 8, 16 or 32 bits, never bit planes.
- **No separate `libm`.** `-lm` is accepted, but functions such as `sin` are not there.

`__TOS_X86__` is defined for the preprocessor, and `__MINT__` as on the Atari.

## Licences

- What is in this repository: MIT, see `LICENSE`.
- gemlib: public domain, by its own package description.
- mintlib: a mix by file, mainly the LGPL, the MiNTLib licence (`COPYMINT` there), BSD terms and
  public domain. The MiNTLib licence asks you to say in your documentation that your program
  uses the MiNTLib. `obstack` is GPL and is left out of this build.

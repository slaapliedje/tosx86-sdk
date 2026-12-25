/* TOS/x86 programs: linked at 0 with --emit-relocs; bin/elf2prg turns
 * the relocations into the PRG fixup list. _start must be the first byte. */
ENTRY(_start)
SECTIONS
{
	. = 0;
	.text   : { *(.text.start) *(.text .text.*) *(.rodata .rodata.*) }
	PROVIDE(etext = .);             /* the Unix names mintlib uses (crtinit.c) */
	.data   : { *(.data .data.*) }
	PROVIDE(edata = .);
	.bss    : { *(.bss .bss.*) *(COMMON) }
	PROVIDE(end = .);
	/DISCARD/ : { *(.comment) *(.note*) *(.eh_frame*) }
}

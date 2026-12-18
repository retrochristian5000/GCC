/* Driver specs for 32-bit x86 bare-metal ELF.
   Copyright The GNU Toolchain Authors.

This file is part of GCC.

GCC is free software; you can redistribute it and/or modify it under
the terms of the GNU General Public License as published by the Free
Software Foundation; either version 3, or (at your option) any later
version.

GCC is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or
FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
for more details.

You should have received a copy of the GNU General Public License
along with GCC; see the file COPYING3.  If not see
<http://www.gnu.org/licenses/>.  */

/* Select ELF32 even if an explicitly configured multilib assembler or
   linker defaults to x86-64.  -m16 changes the instruction encoding,
   not the object format.  Keep the instruction-set baseline separate.  */
#undef ASM_SPEC
#define ASM_SPEC "--32"

#undef LINK_SPEC
#define LINK_SPEC "-m elf_i386"

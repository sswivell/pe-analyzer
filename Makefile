ASM     ?= nasm
LD      ?= ld
TARGET   = pe-analyzer
OBJS     = main.o parse.o sections.o imports.o exports.o relocs.o util.o output.o data.o
all: $(TARGET)
$(TARGET): $(OBJS)
	$(LD) -o $@ $(OBJS)
%.o: %.asm
	$(ASM) -f elf64 -o $@ $<
clean:
	rm -f $(OBJS) $(TARGET)
.PHONY: all clean

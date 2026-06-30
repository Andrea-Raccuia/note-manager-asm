# Makefile per Blocco Note - Assembly x86-64

ASM = nasm
ASMFLAGS = -f elf64
LD = ld
TARGET = blocco_note
SRC = blocco_note.asm
OBJ = $(SRC:.asm=.o)

.PHONY: all clean run

all: $(TARGET)

$(TARGET): $(OBJ)
	$(LD) -o $(TARGET) $(OBJ)

$(OBJ): $(SRC)
	$(ASM) $(ASMFLAGS) $(SRC) -o $(OBJ)

clean:
	rm -f $(OBJ) $(TARGET)

run: $(TARGET)
	./$(TARGET)

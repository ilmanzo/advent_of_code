NIMC ?= nim

# Base flags for performance
NIMFLAGS_BASE ?= -d:release --opt:speed -x:off -a:off

# Flags for standard LTO (Non-PGO)
NIMFLAGS_NOPGO ?= $(NIMFLAGS_BASE) --passC:"-flto" --passL:"-flto"

# Flags for PGO Generation
NIMFLAGS_GEN ?= $(NIMFLAGS_BASE) --passC:"-fprofile-generate" --passL:"-fprofile-generate"

# Flags for PGO Usage + LTO
NIMFLAGS_USE ?= $(NIMFLAGS_BASE) --passC:"-fprofile-use -flto" --passL:"-fprofile-use -flto"

.PHONY: all clean compare

all: day06_pgo day06_nopgo

# Non-PGO Build
day06_nopgo: day06.nim
	@echo "--- Compiling NON-PGO version ---"
	$(NIMC) c $(NIMFLAGS_NOPGO) -o:$@ $<

# PGO Build
day06_pgo: day06.nim
	@echo "--- Compiling PGO version (Step 1/3: Generate) ---"
	$(NIMC) c $(NIMFLAGS_GEN) -o:day06_gen $<
	@echo "--- Compiling PGO version (Step 2/3: Profile Run) ---"
	./day06_gen > /dev/null
	@echo "--- Compiling PGO version (Step 3/3: Use) ---"
	$(NIMC) c $(NIMFLAGS_USE) -o:$@ $<
	@rm -f day06_gen *.gcda

compare: day06_nopgo day06_pgo
	@echo ""
	@echo "=== Running NON-PGO ==="
	@./day06_nopgo
	@echo ""
	@echo "=== Running PGO ==="
	@./day06_pgo

clean:
	rm -f day06_pgo day06_nopgo day06_gen day06 day06.d *.gcda

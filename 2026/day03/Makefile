DC      ?= gdc-16
DFLAGS  ?= -O3 -march=native -frelease -fno-bounds-check -flto=auto -static-libphobos
RUSTFLAGS ?= -C opt-level=3 -C target-cpu=native -C lto=fat -C codegen-units=1 -C panic=abort

all: day03 day03_rs

day03: day03.d
	$(DC) $(DFLAGS) -o $@ $<

day03_rs: day03.rs
	rustc $(RUSTFLAGS) -o $@ $<

run: all
	./day03
	./day03_rs

bench: all
	hyperfine -N -w 5 -r 100 ./day03 ./day03_rs

clean:
	rm -f day03 day03_rs

.PHONY: all run bench clean

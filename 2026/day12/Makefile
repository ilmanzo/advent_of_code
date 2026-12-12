DC      ?= gdc-16
DFLAGS  ?= -O3 -march=native -frelease -fno-bounds-check -flto=auto -static-libphobos

all: day12

day12: day12.d
	$(DC) $(DFLAGS) -o $@ $<

run: all
	./day12

bench: all
	hyperfine -N -w 5 -r 100 ./day12

clean:
	rm -f day12

.PHONY: all run bench clean

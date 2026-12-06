DC      ?= gdc-16
DFLAGS  ?= -O3 -march=native -frelease -fno-bounds-check -flto=auto -static-libphobos

all: day03 

day03: day03.d
	$(DC) $(DFLAGS) -o $@ $<

run: all
	./day03

bench: all
	hyperfine -N -w 5 -r 100 ./day03 

clean:
	rm -f day03 

.PHONY: all run bench clean

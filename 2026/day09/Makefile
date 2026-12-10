DC      ?= gdc-16
DFLAGS  ?= -O3 -march=native -frelease -fno-bounds-check -flto=auto -static-libphobos

all: day09 

day09: day09.d
	$(DC) $(DFLAGS) -o $@ $<

run: all
	./day09

bench: all
	hyperfine -N -w 5 -r 100 ./day09 

clean:
	rm -f day09 

.PHONY: all run bench clean

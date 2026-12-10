DC      ?= gdc-16
DFLAGS  ?= -O3 -march=native -frelease -fno-bounds-check -flto=auto -static-libphobos

all: d10 

d10: d10.d
	$(DC) $(DFLAGS) -o $@ $<

run: all
	./d10

bench: all
	hyperfine -N -w 5 -r 100 ./d10 

clean:
	rm -f d10 

.PHONY: all run bench clean

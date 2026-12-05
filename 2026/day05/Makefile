NIM      = nim
NIMFLAGS = -d:danger --opt:speed --hints:off -f --passC:-march=native
# PGO: both builds must share the nimcache so .gcda files match the objects
PGOCACHE = .pgo
TRAIN    = input.txt

d05: d05.nim $(TRAIN)
	rm -rf $(PGOCACHE)
	$(NIM) c $(NIMFLAGS) --nimcache:$(PGOCACHE) --passC:-fprofile-generate --passL:-fprofile-generate -o:d05-gen $<
	./d05-gen $(TRAIN) > /dev/null
	$(NIM) c $(NIMFLAGS) --nimcache:$(PGOCACHE) --passC:-fprofile-use --passC:-fprofile-correction --passL:-fprofile-use -o:$@ $<
	rm -f d05-gen

run: d05
	./d05 input.txt
	./d05 sample.txt

clean:
	rm -rf d05 d05-gen $(PGOCACHE)

.PHONY: run clean

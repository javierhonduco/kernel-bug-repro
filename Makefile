# CVE-2023-52447 reproducer
#
# Build requirements: clang, bpftool, libbpf, libelf, zlib
# Runtime requirements: root (or CAP_BPF + CAP_PERFMON), BTF-enabled kernel

CLANG	?= clang
CC	?= clang
BPFTOOL	?= bpftool

UNAME_M := $(shell uname -m)
ifeq ($(UNAME_M),x86_64)
  ARCH := x86
else ifeq ($(UNAME_M),aarch64)
  ARCH := arm64
else
  ARCH := $(UNAME_M)
endif

LIBBPF_CFLAGS	:= $(shell pkg-config --cflags libbpf 2>/dev/null)
LIBBPF_LDFLAGS	:= $(shell pkg-config --libs libbpf 2>/dev/null)
ifeq ($(LIBBPF_LDFLAGS),)
  LIBBPF_LDFLAGS := -lbpf -lelf -lz
endif

BPF_INCLUDE := $(shell pkg-config --cflags-only-I libbpf 2>/dev/null)
BPF_CFLAGS  := -g -O2 -target bpf -D__TARGET_ARCH_$(ARCH) $(BPF_INCLUDE)

# Debian/Ubuntu: arch-specific headers live in a subdirectory
ifneq ($(wildcard /usr/include/$(UNAME_M)-linux-gnu/.),)
  BPF_CFLAGS += -I/usr/include/$(UNAME_M)-linux-gnu
endif

.PHONY: all clean

all: repro

vmlinux.h:
	$(BPFTOOL) btf dump file /sys/kernel/btf/vmlinux format c > $@

repro.bpf.o: repro.bpf.c vmlinux.h
	$(CLANG) $(BPF_CFLAGS) -c $< -o $@

repro.skel.h: repro.bpf.o
	$(BPFTOOL) gen skeleton $< > $@

repro: repro.c repro.skel.h
	$(CLANG) -g -O2 -Wall $(LIBBPF_CFLAGS) $< $(LIBBPF_LDFLAGS) -o $@

clean:
	rm -f repro repro.bpf.o repro.skel.h vmlinux.h

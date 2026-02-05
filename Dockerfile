FROM fedora:42 AS builder

RUN dnf install -y \
    clang \
    llvm \
    libbpf-devel \
    elfutils-libelf-devel \
    zlib-devel \
    bpftool \
    pkgconf-pkg-config \
    make \
    && dnf clean all

WORKDIR /build
COPY Makefile repro.c repro.bpf.c vmlinux.h ./

RUN make

FROM fedora:42

RUN dnf install -y --setopt=install_weak_deps=False \
    libbpf \
    elfutils-libelf \
    && dnf clean all

COPY --from=builder /build/repro /usr/local/bin/repro

ENTRYPOINT ["repro"]

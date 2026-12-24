# http
NAME     := http
HAS      := ssl crypto crypt
COPY     := ssl crypto crypt
APT      := libssl-dev libssl3 libcrypt-dev libcrypt1
DNF      := openssl-devel openssl libxcrypt-devel libxcrypt
PACMAN   := openssl libxcrypt
ZYPPER   := libopenssl-devel libopenssl3 libxcrypt-devel libxcrypt
APK      := openssl openssl-dev libressl-dev
BREW     := openssl
CHOCO    := openssl
WINGET   := ShiningLight.OpenSSL
SCOOP    := openssl
INSTALL  := pkg
OPTIONAL := 0
LLAMA    ?= /tmp/llama.cpp
OSNOTE   := linux macos windows, every arch

# Native C libraries for this ura package.
#   make / make native   install the C library if it is missing
#   make check           report os, arch, and whether the library is present
#   make clean           drop ./native copies

.PHONY: all native check clean help

all: native

help:
	@echo "make         install OpenSSL and libcrypt if they are missing ($(OSNOTE))"
	@echo "make check   report os, arch, and whether the library is present"
	@echo "make clean   remove ./native copies"

native:
	@HAS="$(HAS)" APT="$(APT)" DNF="$(DNF)" PACMAN="$(PACMAN)" ZYPPER="$(ZYPPER)" \
	 APK="$(APK)" BREW="$(BREW)" CHOCO="$(CHOCO)" WINGET="$(WINGET)" SCOOP="$(SCOOP)" \
	 COPY="$(COPY)" NAME="$(NAME)" INSTALL="$(INSTALL)" OPTIONAL="$(OPTIONAL)" \
	 LLAMA="$(LLAMA)" LIBDIRS="$(LIBDIRS)" sh "$(CURDIR)/native.sh"

check:
	@HAS="$(HAS)" CHECK=1 NAME="$(NAME)" LLAMA="$(LLAMA)" LIBDIRS="$(LIBDIRS)" sh "$(CURDIR)/native.sh"

clean:
	rm -rf native/*.so native/*.so.* native/*.dylib native/*.dll native/*.a native/*.lib

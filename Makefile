# poster-embed — install / check / test
#
#   make install                       # → /usr/local  (needs root)
#   make install PREFIX=~/.local       # → your home directory
#   make uninstall [PREFIX=...]
#   make check                         # syntax check + shellcheck
#   make test                          # test suite (no network needed)
#
# Packagers: DESTDIR is honoured, e.g. make DESTDIR="$pkgdir" PREFIX=/usr install

NAME    := poster-embed
VERSION := $(shell sed -n 's/^VERSION="\(.*\)"$$/\1/p' $(NAME))

PREFIX      ?= /usr/local
BINDIR      ?= $(PREFIX)/bin
DATADIR     ?= $(PREFIX)/share
MANDIR      ?= $(DATADIR)/man
DOCDIR      ?= $(DATADIR)/doc/$(NAME)
BASHCOMPDIR ?= $(DATADIR)/bash-completion/completions
ZSHCOMPDIR  ?= $(DATADIR)/zsh/site-functions
FISHCOMPDIR ?= $(DATADIR)/fish/vendor_completions.d

INSTALL ?= install
SHELLCHECK ?= shellcheck

.PHONY: all install uninstall check test version help

all: help

help:
	@sed -n '3,9p' Makefile | sed 's/^# \{0,1\}//'

version:
	@echo $(VERSION)

install:
	$(INSTALL) -Dm755 $(NAME)                      "$(DESTDIR)$(BINDIR)/$(NAME)"
	$(INSTALL) -Dm644 man/$(NAME).1                "$(DESTDIR)$(MANDIR)/man1/$(NAME).1"
	$(INSTALL) -Dm644 completions/$(NAME).bash     "$(DESTDIR)$(BASHCOMPDIR)/$(NAME)"
	$(INSTALL) -Dm644 completions/_$(NAME)         "$(DESTDIR)$(ZSHCOMPDIR)/_$(NAME)"
	$(INSTALL) -Dm644 completions/$(NAME).fish     "$(DESTDIR)$(FISHCOMPDIR)/$(NAME).fish"
	$(INSTALL) -Dm644 README.md                    "$(DESTDIR)$(DOCDIR)/README.md"
	$(INSTALL) -Dm644 CHANGELOG.md                 "$(DESTDIR)$(DOCDIR)/CHANGELOG.md"
	$(INSTALL) -Dm644 LICENSE                      "$(DESTDIR)$(DOCDIR)/LICENSE"

uninstall:
	rm -f  "$(DESTDIR)$(BINDIR)/$(NAME)"
	rm -f  "$(DESTDIR)$(MANDIR)/man1/$(NAME).1"
	rm -f  "$(DESTDIR)$(BASHCOMPDIR)/$(NAME)"
	rm -f  "$(DESTDIR)$(ZSHCOMPDIR)/_$(NAME)"
	rm -f  "$(DESTDIR)$(FISHCOMPDIR)/$(NAME).fish"
	rm -rf "$(DESTDIR)$(DOCDIR)"

check:
	bash -n $(NAME)
	bash -n completions/$(NAME).bash
	bash -n tests/run.sh
	$(SHELLCHECK) $(NAME) tests/run.sh
	$(SHELLCHECK) -s bash completions/$(NAME).bash

test:
	bash tests/run.sh ./$(NAME)

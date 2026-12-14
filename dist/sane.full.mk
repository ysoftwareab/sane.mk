# sane.mk
# Copyright (c) Andrei Neculau
# https://github.com/ysoftwareab/sane.mk
#
# Licensed under the MIT License. See LICENSE.
# version: 0.1.5

ifndef SANE_MK_INCLUDED

ifndef SANE_MK_ROOT
SANE_MK_ROOT := $(shell dirname $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST)))))
endif
SANE_MK_TPL ?= full


# BEGIN # template/sane.extra.mk
ifndef SANE_MK_INCLUDED

ifndef SANE_MK_ROOT
SANE_MK_ROOT := $(shell dirname $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST)))))
endif
SANE_MK_TPL ?= extra


# BEGIN # template/sane.std.mk
ifndef SANE_MK_INCLUDED

ifndef SANE_MK_ROOT
SANE_MK_ROOT := $(shell dirname $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST)))))
endif
SANE_MK_TPL ?= std


# BEGIN # sane.mk
ifndef SANE_MK_INCLUDED

ifndef SANE_MK_ROOT
SANE_MK_ROOT = $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST))))
endif

# NOTE GNU Make sets $SHELL to /bin/sh rather than the env ${SHELL}
# SHELL_BAK := $(SHELL)
SHELL_BAK := $(shell echo $${SHELL:-$${BASH:-env bash}})
SHELL := env MAKEFLAGS= MFLAGS= bash
# .SHELLFLAGS := -euo pipefail -o errtrace -o functrace -O globstar -c # BASH v4
.SHELLFLAGS := -euo pipefail -o errtrace -o functrace -c
# NOTE make 3.81 (macOS default) predates .SHELLFLAGS (added in 3.82) and
# ignores it, so pass the same flags through SHELL instead
ifeq (3.81,$(MAKE_VERSION))
SHELL := $(SHELL) $(filter-out -c,$(.SHELLFLAGS))
endif
.DEFAULT_GOAL := all
.DELETE_ON_ERROR:
.SECONDARY:
.SUFFIXES:
.NOTPARALLEL:

MAKEFLAGS += --warn-undefined-variables
MAKEFLAGS += --no-builtin-rules

CI ?=

ifeq (1,$(CI))
CI := true
endif

VERBOSE ?=
V ?= $(VERBOSE)
VERBOSE := $(V)

ifeq (1,$(VERBOSE))
VERBOSE := true
endif

# $(\n)
define \n


endef

ifeq (2,$(VERBOSE))
VERBOSE := true
# see https://www.runscripts.com/support/guides/scripting/bash/debugging-bash/verbose-tracing
# NOTE can't use $(DATE)
export PS4:=+ $$(date +"%Y-%m-%d %H:%M:%S") +$${SECONDS}s $${BASH_SOURCE[0]:-}:$${LINENO} +$(\n)
endif

# NOTE can't use $(ECHO)
CI_TF := $(shell [[ "$(CI)" = "true" ]] && echo true || echo false)
VERBOSE_TF := $(shell [[ "$(VERBOSE)" = "true" ]] && echo true || echo false)

MAKEFLAG_MAYBE_PRINT_DIRECTORY := --print-directory
ifneq (,$(findstring --no-print-directory,$(MAKEFLAGS)))
	MAKEFLAG_MAYBE_PRINT_DIRECTORY :=
endif

MAKEFLAG_MAYBE_NO_PRINT_DIRECTORY := --no-print-directory
ifneq (,$(findstring -w,$(MAKEFLAGS))$(findstring --print-directory,$(MAKEFLAGS)))
	MAKEFLAG_MAYBE_NO_PRINT_DIRECTORY :=
endif

ifeq (false-true,$(VERBOSE_TF)-$(CI_TF))
MAKEFLAGS += -s $(MAKEFLAG_MAYBE_NO_PRINT_DIRECTORY)
else ifeq (false-false,$(VERBOSE_TF)-$(CI_TF))
MAKEFLAGS += -s $(MAKEFLAG_MAYBE_PRINT_DIRECTORY)
else ifeq (true,$(VERBOSE_TF))
.SHELLFLAGS := -x $(.SHELLFLAGS)
MAKEFLAGS += $(MAKEFLAG_MAYBE_PRINT_DIRECTORY)
endif

ifeq (--print-directory,$(MAKEFLAG_MAYBE_PRINT_DIRECTORY))
$(info make: Running goals      '$(MAKECMDGOALS)')
endif

ifneq (,$(filter undefine,$(.FEATURES)))
undefine CI_TF
undefine MAKEFLAGS_HAS_NO_PRINT_DIRECTORY_TF
undefine VERBOSE_TF
endif

# ------------------------------------------------------------------------------

.VARIABLES_LAZY += \

# Turn variable into a lazy variable, evaluated only once per Makefile or on-demand per make call
# ref http://blog.jgc.org/2016/07/lazy-gnu-make-variables.html
# NOTE: requires make >3.81 (default on macos) due to https://savannah.gnu.org/patch/?7534 and similar
# NOTE: 3.81 might throw an "*** unterminated variable reference.  Stop." error
# * 'make-lazy' will bulk evaluate once and forever by generating a 'Makefile.lazy' file,
#   and skip evaluation until Makefile.lazy is removed
# * 'make-lazy-once' will evaluate once per make session
make-lazy-major-version-problematic := 3.81 3.82
make-lazy-major-version-problematic := $(filter $(MAKE_VERSION),$(make-lazy-major-version-problematic))
ifeq (,$(make-lazy-major-version-problematic))
make-lazy = $(eval $1 = $$(eval $1 := $(value $(1)))$$($1))$(eval .VARIABLES_LAZY += $1)
PRINTVARS_VARIABLES_IGNORE += make-lazy
make-lazy-once = $(eval $1 = $$(eval $1 := $(value $(1)))$$($1))
PRINTVARS_VARIABLES_IGNORE += make-lazy-once
else
$(warning The 'make-lazy' function cannot run on GNU Make $(MAKE_VERSION). Disabling.)
make-lazy =
$(warning The 'make-lazy-once' function cannot run on GNU Make $(MAKE_VERSION). Disabling.)
make-lazy-once =
endif

# Complex ifdef
# From http://stackoverflow.com/questions/5584872/complex-conditions-check-in-makefile
ifndef_any_of = $(filter undefined,$(foreach v,$(1),$(origin $(v))))
PRINTVARS_VARIABLES_IGNORE += ifndef_any_of
ifdef_any_of = $(filter-out undefined,$(foreach v,$(1),$(origin $(v))))
PRINTVARS_VARIABLES_IGNORE += ifdef_any_of
# ifdef VAR1 || VAR2 -> ifneq ($(call ifdef_any_of,VAR1 VAR2),)
# ifdef VAR1 && VAR2 -> ifeq ($(call ifndef_any_of,VAR1 VAR2),)

# Export if defined
define exportifdef
ifdef $(1)
export $(1)
endif
endef
PRINTVARS_VARIABLES_IGNORE += exportifdef

# ------------------------------------------------------------------------------

# use MAKEFLAGS_SHORT for finding short flags: $(findstring "s",$(MAKEFLAGS_SHORT))
MAKEFLAGS_SHORT = $(firstword -$(MAKEFLAGS))

# NOTE can't use $(DATE)
MAKE_DATE := $(shell date +'%y%m%d')
MAKE_TIME := $(shell date +'%H%M%S')

MAKE_FILENAME = $(notdir $(firstword $(MAKEFILE_LIST)))
MAKE_PATH = $(patsubst %/,%,$(dir $(abspath $(firstword $(MAKEFILE_LIST)))))
MAKE_PATH_BASENAME = $(shell basename "$(MAKE_PATH)")
MAKE_REALPATH = $(patsubst %/,%,$(dir $(realpath "$(MAKE_PATH)/$(MAKE_FILENAME)")))
MAKE_DASH_F = $(MAKE) -f $(firstword $(MAKEFILE_LIST))

MAKE_SELF_FILENAME = $(notdir $(lastword $(MAKEFILE_LIST)))
MAKE_SELF_PATH = $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
MAKE_SELF_PATH_BASENAME = $(shell basename "$(MAKE_SELF_PATH)")
MAKE_SELF_REALPATH = $(patsubst %/,%,$(dir $(realpath "$(MAKE_SELF_PATH)/$(MAKE_SELF_FILENAME)")))

# NOTE can't use $(PYTHON)
SANE_MK_ROOT_REL = $(shell \
	python3 -c "import os.path; print('%s' % os.path.relpath('$(SANE_MK_ROOT)', '$(MAKE_PATH)'))")

# NOTE can't use $(GIT) and $(ECHO)
TOP ?= $(shell git rev-parse --show-toplevel 2>/dev/null || echo $(MAKE_PATH))
TOP_BASENAME = $(shell basename "$(TOP)")
# NOTE can't use $(PYTHON)
TOP_REL = $(shell python3 -c "import os.path; print('%s' % os.path.relpath('$(TOP)', '$(MAKE_PATH)'))")
$(foreach VAR,TOP TOP_REL,$(call make-lazy-once,$(VAR)))

# ------------------------------------------------------------------------------

# NOTE can't use $(CAT), $(JQ) and $(YQ)
ifneq (,$(wildcard package.json))
PKG_NAME = $(shell cat package.json | jq -r ".name")
PKG_VSN = $(shell cat package.json | jq -r ".version")
PKG_PACKAGE_MANAGER = $(shell cat package.json | jq -r ".packageManager // empty")
else ifneq (,$(wildcard pyproject.toml))
PKG_NAME = $(shell cat pyproject.toml | yq -p toml -r ".project.name")
PKG_VSN = $(shell cat pyproject.toml | yq -p toml -r ".project.version")
PKG_PACKAGE_MANAGER = uv
else
PKG_NAME =
PKG_VSN =
PKG_PACKAGE_MANAGER =
endif
$(call make-lazy-once,PKG_PACKAGE_MANAGER)

# ------------------------------------------------------------------------------

IS_DECRYPTED ?= false
export TMPDIR ?= /tmp
export USER ?= $(shell id -un)

# disable telemetry
export DO_NOT_TRACK ?= 1
export DISABLE_TELEMETRY ?=1
export HOMEBREW_NO_ANALYTICS ?= 1

# disable updates
export CLOUDSDK_COMPONENT_MANAGER_DISABLE_UPDATE_CHECK ?= 1
export GH_NO_UPDATE_NOTIFIER ?= 1
export HOMEBREW_NO_AUTO_UPDATE ?= 1
export HOMEBREW_NO_INSTALL_UPGRADE ?= 1

endif
# END # sane.mk


# BEGIN # exe.which.inc.mk
# WHICH_Q is kept for backward compatibility
WHICH_Q := 2>/dev/null which
COMMAND_Q := 2>/dev/null command -v

# NOTE can't use $(ECHO)
define global-which
$(shell \
	hash -r; \
	export RESULT="$$(for CMD in $(2); do $(COMMAND_Q) $${CMD} && break || continue; done)"; \
	echo "$${RESULT:-$(1)_NOT_FOUND}")
endef
PRINTVARS_VARIABLES_IGNORE += global-which

# $(3) is an optional fallback, instead of $(1)_NOT_FOUND
# NOTE can't use $(ECHO)
define which
$(or $(filter-out $(1)_NOT_FOUND,$(shell \
	export PATH="$(PATH)"; \
	hash -r; \
	export RESULT="$$(for CMD in $(2); do $(COMMAND_Q) $${CMD} && break || continue; done)"; \
	echo "$${RESULT:-$(1)_NOT_FOUND}")),$(strip $(value 3)),$(1)_NOT_FOUND)
endef
PRINTVARS_VARIABLES_IGNORE += which
# END # exe.which.inc.mk

# BEGIN # exe.echo.inc.mk
# ECHO2 can be used for e.g. pointing to
# an executable that outputs teamcity messages

ECHO2 ?= $(ECHO) $$($(DATE) "+%H:%M:%S")
ECHO_DO = $(ECHO2) -- "[DO  ]"
ECHO_DONE = $(ECHO2) -- "[DONE]"
ECHO_INDENT = $(ECHO) -n "$$($(DATE) "+%H:%M:%S") -- [XXXX] " | $(SED) "s/./ /g" && $(ECHO)
ECHO_NEXT = $(ECHO2) -- "[NEXT]"
ECHO_Q = $(ECHO2) -- "[Q   ]"
ECHO_SKIP = $(ECHO2) -- "[SKIP]"

ECHO_ERR = $(ECHO2) -- "[ERR ]"
ECHO_INFO = $(ECHO2) -- "[INFO]"
ECHO_WARN = $(ECHO2) -- "[WARN]"
# END # exe.echo.inc.mk

# BEGIN # exe.gnu.inc.mk
# the g-prefixed commands are supposed to cater for MacOS (i.e. homebrew, etc)

# coreutils: generated by
# ls $(brew --prefix coreutils)/libexec/gnubin | grep -v -e '^\[$' -e '^logname$' -e '^pwd$' | while read -r VAR; do VAR_UPPER="$(echo "$VAR" | tr "[:lower:]" "[:upper:]")"; echo "$VAR_UPPER = \$(call which,${VAR_UPPER},g$VAR $VAR)"; done # editorconfig-checker-disable-line
# ignoring [
# ignore logname - creates a LOGNAME var, sometimes exported, which should be =$USER (username), not a path
# ignore pwd - creates a PWD var, sometimes exported, which should be working dir not a path

B2SUM = $(call which,B2SUM,gb2sum b2sum)
BASE32 = $(call which,BASE32,gbase32 base32)
BASE64 = $(call which,BASE64,gbase64 base64)
BASENAME = $(call which,BASENAME,gbasename basename)
BASENC = $(call which,BASENC,gbasenc basenc)
CAT = $(call which,CAT,gcat cat)
CHGRP = $(call which,CHGRP,gchgrp chgrp)
CHMOD = $(call which,CHMOD,gchmod chmod)
CHOWN = $(call which,CHOWN,gchown chown)
CHROOT = $(call which,CHROOT,gchroot chroot)
CKSUM = $(call which,CKSUM,gcksum cksum)
COMM = $(call which,COMM,gcomm comm)
CP = $(call which,CP,gcp cp)
CSPLIT = $(call which,CSPLIT,gcsplit csplit)
CUT = $(call which,CUT,gcut cut)
DATE = $(call which,DATE,gdate date)
DD = $(call which,DD,gdd dd)
DF = $(call which,DF,gdf df)
DIR = $(call which,DIR,gdir dir)
DIRCOLORS = $(call which,DIRCOLORS,gdircolors dircolors)
DIRNAME = $(call which,DIRNAME,gdirname dirname)
DU = $(call which,DU,gdu du)
ECHO = $(call which,ECHO,gecho echo)
ENV = $(call which,ENV,genv env)
EXPAND = $(call which,EXPAND,gexpand expand)
EXPR = $(call which,EXPR,gexpr expr)
FACTOR = $(call which,FACTOR,gfactor factor)
FALSE = $(call which,FALSE,gfalse false)
FMT = $(call which,FMT,gfmt fmt)
FOLD = $(call which,FOLD,gfold fold)
GROUPS = $(call which,GROUPS,ggroups groups)
HEAD = $(call which,HEAD,ghead head)
HOSTID = $(call which,HOSTID,ghostid hostid)
ID = $(call which,ID,gid id)
INSTALL = $(call which,INSTALL,ginstall install)
JOIN = $(call which,JOIN,gjoin join)
LINK = $(call which,LINK,glink link)
LN = $(call which,LN,gln ln)
LS = $(call which,LS,gls ls)
MAN = $(call which,MAN,gman man)
MD5SUM = $(call which,MD5SUM,gmd5sum md5sum)
MKDIR = $(call which,MKDIR,gmkdir mkdir)
MKFIFO = $(call which,MKFIFO,gmkfifo mkfifo)
MKNOD = $(call which,MKNOD,gmknod mknod)
MKTEMP = $(call which,MKTEMP,gmktemp mktemp)
MV = $(call which,MV,gmv mv)
NICE = $(call which,NICE,gnice nice)
NL = $(call which,NL,gnl nl)
NOHUP = $(call which,NOHUP,gnohup nohup)
NPROC = $(call which,NPROC,gnproc nproc)
NUMFMT = $(call which,NUMFMT,gnumfmt numfmt)
OD = $(call which,OD,god od)
PASTE = $(call which,PASTE,gpaste paste)
PATHCHK = $(call which,PATHCHK,gpathchk pathchk)
PINKY = $(call which,PINKY,gpinky pinky)
PR = $(call which,PR,gpr pr)
PRINTENV = $(call which,PRINTENV,gprintenv printenv)
PRINTF = $(call which,PRINTF,gprintf printf)
PTX = $(call which,PTX,gptx ptx)
READLINK = $(call which,READLINK,greadlink readlink)
REALPATH = $(call which,REALPATH,grealpath realpath)
RM = $(call which,RM,grm rm)
RMDIR = $(call which,RMDIR,grmdir rmdir)
SEQ = $(call which,SEQ,gseq seq)
SHA1SUM = $(call which,SHA1SUM,gsha1sum sha1sum)
SHA224SUM = $(call which,SHA224SUM,gsha224sum sha224sum)
SHA256SUM = $(call which,SHA256SUM,gsha256sum sha256sum)
SHA384SUM = $(call which,SHA384SUM,gsha384sum sha384sum)
SHA512SUM = $(call which,SHA512SUM,gsha512sum sha512sum)
SHRED = $(call which,SHRED,gshred shred)
SHUF = $(call which,SHUF,gshuf shuf)
SLEEP = $(call which,SLEEP,gsleep sleep)
SORT = $(call which,SORT,gsort sort)
SPLIT = $(call which,SPLIT,gsplit split)
STAT = $(call which,STAT,gstat stat)
STDBUF = $(call which,STDBUF,gstdbuf stdbuf)
STTY = $(call which,STTY,gstty stty)
SUM = $(call which,SUM,gsum sum)
SYNC = $(call which,SYNC,gsync sync)
TAC = $(call which,TAC,gtac tac)
TAIL = $(call which,TAIL,gtail tail)
TEE = $(call which,TEE,gtee tee)
TEST = $(call which,TEST,gtest test)
TIMEOUT = $(call which,TIMEOUT,gtimeout timeout)
TOUCH = $(call which,TOUCH,gtouch touch)
TR = $(call which,TR,gtr tr)
TRUE = $(call which,TRUE,gtrue true)
TRUNCATE = $(call which,TRUNCATE,gtruncate truncate)
TSORT = $(call which,TSORT,gtsort tsort)
TTY = $(call which,TTY,gtty tty)
UNAME = $(call which,UNAME,guname uname)
UNEXPAND = $(call which,UNEXPAND,gunexpand unexpand)
UNIQ = $(call which,UNIQ,guniq uniq)
UNLINK = $(call which,UNLINK,gunlink unlink)
USERS = $(call which,USERS,gusers users)
VDIR = $(call which,VDIR,gvdir vdir)
WC = $(call which,WC,gwc wc)
WHO = $(call which,WHO,gwho who)
WHOAMI = $(call which,WHOAMI,gwhoami whoami)
YES = $(call which,YES,gyes yes)

# coreutils: custom
CP = $(call which,CP,gcp cp) -v -Rp
LN = $(call which,LN,gln ln) -v -fn
MKDIR = $(call which,MKDIR,gmkdir mkdir) -v -p
MV = $(call which,MV,gmv mv) -v -f
PARALLEL = $(call which,PARALLEL,gparallel parallel) --will-cite
RM = $(call which,RM,grm rm) -v -rf
RMDIR = $(call which,RM,grm rm) -v
XARGS = $(call which,XARGS,gxargs xargs) --no-run-if-empty

# coreutils: make lazy. generated by
# echo "\$(foreach VAR,$(ls $(brew --prefix coreutils)/libexec/gnubin | grep -v -e '^\[$' -e '^logname$' -e '^pwd$' | tr '[:lower:]' '[:upper:]' | tr '\n' ' '),\$(call make-lazy,\$(VAR)))" | sed "s/$/ # editorconfig-checker-disable-line" # editorconfig-checker-disable-line
# ignoring [
# ignore logname - creates a LOGNAME var, sometimes exported, which should be =$USER (username), not a path
# ignore pwd - creates a PWD var, sometimes exported, which should be working dir not a path

$(foreach VAR,B2SUM BASE32 BASE64 BASENAME BASENC CAT CHGRP CHMOD CHOWN CHROOT CKSUM COMM CP CSPLIT CUT DATE DD DF DIR DIRCOLORS DIRNAME DU ECHO ENV EXPAND EXPR FACTOR FALSE FMT FOLD GROUPS HEAD HOSTID ID INSTALL JOIN LINK LN LS MAN MD5SUM MKDIR MKFIFO MKNOD MKTEMP MV NICE NL NOHUP NPROC NUMFMT OD PASTE PATHCHK PINKY PR PRINTENV PRINTF PTX READLINK REALPATH RM RMDIR SEQ SHA1SUM SHA224SUM SHA256SUM SHA384SUM SHA512SUM SHRED SHUF SLEEP SORT SPLIT STAT STDBUF STTY SUM SYNC TAC TAIL TEE TEST TIMEOUT TOUCH TR TRUE TRUNCATE TSORT TTY UNAME UNEXPAND UNIQ UNLINK USERS VDIR WC WHO WHOAMI YES ,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# ------------------------------------------------------------------------------

GNU_LOGNAME = $(call which,LOGNAME,glogname logname)
GNU_PWD = $(call which,LOGNAME,gpwd pwd)

$(foreach VAR,GNU_LOGNAME GNU_PWD,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# ------------------------------------------------------------------------------

# bash
BASH = $(call which,BASH,bash)
$(foreach VAR,BASH,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# ------------------------------------------------------------------------------

# diffutils
CMP = $(call which,CMP,gcmp cmp)
DIFF = $(call which,DIFF,gdiff diff)
DIFF3 = $(call which,DIFF3,gdiff3 diff3)
SDIFF = $(call which,SDIFF,gsdiff sdiff)
$(foreach VAR,CMP DIFF DIFF3 SDIFF,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# findutils
FIND = $(call which,FIND,gfind find)
LOCATE = $(call which,LOCATE,glocate locate)
UPDATEDB = $(call which,UPDATEDB,gupdatedb updatedb)
XARGS = $(call which,XARGS,gxargs xargs)
$(foreach VAR,FIND LOCATE UPDATEDB XARGS,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# gawk
AWK = $(call which,AWK,gawk awk)
$(foreach VAR,AWK,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# gettext
ENVSUBST = $(call which,ENVSUBST,envsubst)
$(foreach VAR,ENVSUBST,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# grep
EGREP = $(call which,EGREP,gegrep egrep)
FGREP = $(call which,FGREP,gfgrep fgrep)
GREP = $(call which,GREP,ggrep grep)
$(foreach VAR,EGREP FGREP GREP,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# gnu-sed
SED = $(call which,SED,gsed sed)
$(foreach VAR,SED,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# In-place edit: GNU sed takes `-i`, BSD sed needs a suffix, so `-i ''`.
SED_GNU = $(shell $(SED) --version 2>/dev/null | $(GREP) -q GNU && echo 1)
$(call make-lazy-once,SED_GNU)
SED_I = $(SED) -i $(if $(SED_GNU),,'')

# gnu-tar
TAR = $(call which,TAR,gtar tar)
$(foreach VAR,TAR,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# patch
PATCH = $(call which,PATCH,gpatch patch)
$(foreach VAR,PATCH,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# watch
WATCH = $(call which,WATCH,gwatch watch)
$(foreach VAR,WATCH,$(call make-lazy,$(VAR))) # editorconfig-checker-disable-line

# ------------------------------------------------------------------------------

SANE_CHECK += check/gnu-compat

.PHONY: check/gnu-compat
check/gnu-compat: # Check sed, grep and awk behave as sane.mk expects; warn on old make and bash.
	@FILE="$$($(MKTEMP))"; \
	warn() { $(ECHO_WARN) "$${1}, see 'make system'" >&2; }; \
	[[ "$$(echo aab | $(SED) 's/a\+x\?b/X/' 2>/dev/null)" == "X" ]] \
		|| warn "$(SED) does not support \+ and \? in basic regexes"; \
	[[ "$$(echo x | $(SED) 's/x/echo hi/e' 2>/dev/null)" == "hi" ]] \
		|| warn "$(SED) does not support the s///e flag"; \
	echo a > "$${FILE}"; \
	$(SED) -i 's/a/b/' "$${FILE}" 2>/dev/null || true; \
	[[ "$$($(CAT) "$${FILE}")" == "b" ]] \
		|| warn "$(SED) -i requires a backup suffix"; \
	$(RM) "$${FILE}" >/dev/null; \
	[[ "$$(echo abc | $(GREP) --only-matching b 2>/dev/null)" == "b" ]] \
		|| warn "$(GREP) does not support --only-matching"; \
	[[ "$$(printf 'a\tb\n' | $(AWK) -F '\t' '{print $$2}' 2>/dev/null)" == "b" ]] \
		&& [[ "$$($(AWK) 'BEGIN { print index("abc", "c") }' 2>/dev/null)" == "3" ]] \
		|| warn "$(AWK) cannot run a basic POSIX awk program"; \
	case "$(MAKE_VERSION)" in \
		3.*) $(ECHO_WARN) "make $(MAKE_VERSION) is older than 4, see 'make system'" >&2 ;; \
	esac; \
	$(BASH) -c '[[ $${BASH_VERSINFO[0]} -ge 4 ]]' || { \
		$(ECHO_WARN) "bash ($(BASH)) is older than 4, see 'make system'" >&2; \
	}
# END # exe.gnu.inc.mk

# BEGIN # exe.misc.inc.mk
EDITOR ?= $(call which,VI,vi)
VISUAL ?= $(EDITOR)
$(foreach VAR,EDITOR VISUAL,$(call make-lazy,$(VAR)))

CP_NOSYM = $(CP) -L
DIFF_SS = $(DIFF) -y -W $(COLUMNS)
FIND_Q = 2>/dev/null $(FIND)
FIND_Q_NOSYM = $(FIND_Q) -L
GREP_FILENAME = $(GREP) -rl
LS_ALL = $(LS) -A
NOSYM = $(XARGS) -I{} sh -c 'test -L "{}" || echo "{}"'
PATCH_STDOUT = $(PATCH) -o -
$(foreach VAR,CP_NOSYM FIND_Q FIND_Q_NOSYM GREP_FILENAME LS_ALL NOSYM PATCH_STDOUT,$(call make-lazy,$(VAR)))
$(foreach VAR,DIFF_SS,$(call make-lazy-once,$(VAR)))

CPBAK = $(CP) --backup=numbered
MVBAK = $(MV) --backup=numbered
$(foreach VAR,CPBAK MVBAK,$(call make-lazy,$(VAR)))

COLUMN = $(call which,COLUMN,column)
CURL = $(call which,CURL,curl) -qfsSL
HEXDUMP = $(call which,HEXDUMP,hexdump)
JD = $(call which,JD,jd)
JQ = $(call which,JQ,jq)
YQ = $(call which,YQ,yq)
$(foreach VAR,COLUMN CURL HEXDUMP JD JQ YQ,$(call make-lazy,$(VAR)))

# git
GIT = $(call which,GIT,git)
GIT_LS = $(GIT) ls-files
GIT_LS_NEW = $(GIT_LS) --others --directory --no-empty-directory
GIT_LS_SUB = $(CAT) .gitmodules | $(GREP) "path =" | $(SED) "s/.\{0,\}path = //"
$(foreach VAR,GIT GIT_LS GIT_LS_NEW GIT_LS_SUB,$(call make-lazy,$(VAR)))
# tracked files minus symlinks, one git call per make run (mode 120000 is a symlink)
GIT_LS_ONCE = $(shell $(GIT) ls-files -s | $(AWK) '$$1 != 120000 { sub(/^[^\t]*\t/, ""); print }')
$(call make-lazy-once,GIT_LS_ONCE)

# golang
export GOTELEMETRY ?= off
GOBIN ?=
GOPATH ?=
GO = $(call which,GO,go)
$(call make-lazy,GO)

# node
export N_PREFIX = $(TMPDIR)
N = $(call which,N,n)
NODE = $(call which,NODE,node)
NPM = $(call which,NPM,npm)
NPX = $(call which,NPX,npx)
$(foreach VAR,N NODE NPM NPX,$(call make-lazy,$(VAR)))

# node corepack
COREPACK ?= $(call which,COREPACK,corepack,$(NPX) --yes corepack)
$(call make-lazy,COREPACK)
ifneq (,$(PKG_PACKAGE_MANAGER))
ifneq ($(PKG_PACKAGE_MANAGER),$(patsubst npm@%,%,$(PKG_PACKAGE_MANAGER)))
NPM = $(COREPACK) npm
endif
ifneq ($(PKG_PACKAGE_MANAGER),$(patsubst pnpm@%,%,$(PKG_PACKAGE_MANAGER)))
PNPM = $(COREPACK) pnpm
endif
endif

# python
export PYTHONUNBUFFERED ?= 1
PYTHON = $(call which,PYTHON,python)
PYTHON3 = $(call which,PYTHON3,python3)
$(foreach VAR,PYTHON PYTHON3,$(call make-lazy,$(VAR)))

# zip
UNZIP = $(call which,UNZIP,unzip) -oq
UNZIP_Z1 = $(call which,UNZIP,unzip) -Z1
ZIP_NOSYM = $(call which,ZIP_NOSYM,zip) -r
ZIP = $(ZIP_NOSYM) -y
ZIPINFO = $(call which,ZIPINFO,zipinfo)
$(foreach VAR,UNZIP UNZIP_Z1 ZIP_NOSYM ZIP ZIPINFO,$(call make-lazy,$(VAR)))

# zz
AQUA = $(call which,AQUA,aqua)
AWS = $(call which,AWS,aws)
BREW = $(call which,BREW,brew)
GCLOUD = $(call which,GCLOUD,gcloud)
GH = $(call which,GH,gh)
GLAB = $(call which,GLAB,glab)
OPENSSL3 = $(shell $(BREW) --prefix openssl@3)/bin/openssl
STRIP_ANSI = $(SED) "s/$(shell $(PRINTF) '\033')\[[0-9;?]*[a-zA-Z]//g"
STRIP_JSON_COMMENTS = $(NPX) --yes strip-json-comments-cli@v3.0.0
$(foreach VAR,AQUA AWS BREW GCLOUD GH GLAB,$(call make-lazy,$(VAR)))
# END # exe.misc.inc.mk


# BEGIN # misc.chars.inc.mk
# see https://blog.jgc.org/2007/06/escaping-comma-and-space-in-gnu-make.html
# $(,)
, := ,

# $( )
# NOT WORKING AFTER GNUMake 4.3
# space :=
# space +=
# $(space) :=
# $(space) +=
empty :=
space := $(empty) $(empty)
$(space) := $(empty) $(empty)

# $(=)
equals := =
$(equals) := =

# $(#)
hash := \#
$(hash) := \#

# $(:)
colon := :
$(colon) := :

# $($$)
dollar := $$
$(dollar) := $$

# $(;)
; := ;

# $(%)
% := %

# $(\n)
define \n


endef
# END # misc.chars.inc.mk

# BEGIN # misc.git.inc.mk
# sync with  sh/git.inc.sh

GIT_DIR = $(shell $(GIT) rev-parse --path-format=absolute --git-dir 2>/dev/null)
GIT_DIR_REL = $(shell $(GIT) rev-parse --path-format=relative --git-dir 2>/dev/null)

GIT_COMMON_DIR = $(shell $(GIT) rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
GIT_COMMON_DIR_REL = $(shell $(GIT) rev-parse --path-format=relative --git-common-dir 2>/dev/null)
$(foreach VAR,GIT_COMMON_DIR GIT_COMMON_DIR_REL,$(call make-lazy-once,$(VAR)))

GIT_BRANCH = $(shell $(GIT) rev-parse --abbrev-ref HEAD 2>/dev/null)
GIT_BRANCH_SHORT = $(notdir $(GIT_BRANCH))
GIT_BRANCH_DEFAULT = $(shell $(GIT) ls-remote --symref $(GIT_REMOTE_OR_ORIGIN) HEAD | $(HEAD) -n1 | $(CUT) -f1 | $(SED) "s|^ref: refs/heads/||") # editorconfig-checker-disable-line
ifdef SEMAPHORE_GIT_BRANCH
GIT_BRANCH = $(SEMAPHORE_GIT_BRANCH)
endif
ifdef TRAVIS_BRANCH
GIT_BRANCH = $(TRAVIS_BRANCH)
endif

GIT_DESCRIBE = $(shell $(GIT) describe --tags --first-parent --always --dirty 2>/dev/null)
GIT_DESCRIBE_MAJOR = $(word 1,$(subst ., ,$(GIT_DESCRIBE)))
GIT_DESCRIBE_MAJOR_MINOR = $(word 1,$(subst ., ,$(GIT_DESCRIBE))).$(word 2,$(subst ., ,$(GIT_DESCRIBE)))

GIT_COMMIT_MSG = $(shell $(GIT) log -1 --format="%B" 2>/dev/null)
GIT_HASH = $(shell $(GIT) rev-parse HEAD 2>/dev/null)
GIT_HASH_SHORT = $(shell $(GIT) rev-parse --short HEAD 2>/dev/null)
GIT_TAGS = $(shell $(GIT) tag --points-at HEAD 2>/dev/null)
GIT_TAG = $(shell $(GIT) tag --points-at HEAD | $(HEAD) -n1 2>/dev/null)

GIT_REMOTE = $(shell $(GIT) config branch.$(GIT_BRANCH).remote 2>/dev/null)
GIT_REMOTE_ORIGIN = origin
GIT_REMOTE_OR_ORIGIN = $(shell GIT_REMOTE=$(GIT_REMOTE); $(ECHO) $${GIT_REMOTE:-$(GIT_REMOTE_ORIGIN)})
GIT_ROOT = $(shell $(GIT) rev-parse --show-toplevel 2>/dev/null)
GIT_ROOT_REL = $(shell python3 -c "import os.path; print('%s' % os.path.relpath('$(GIT_ROOT)', '$(MAKE_PATH)'))")
$(foreach VAR,GIT_REMOTE GIT_REMOTE_OR_ORIGIN GIT_ROOT GIT_ROOT_REL,$(call make-lazy-once,$(VAR)))

# editorconfig-checker-disable max_line_length
# NOTE cannot use # editorconfig-checker-disable-line because it might add faux whitespace
GIT_REMOTE_URL = $(shell $(GIT) config remote.$(GIT_REMOTE).url 2>/dev/null)
GIT_REMOTE_SLUG = $(shell test -n $(GIT_REMOTE_URL); GIT_REMOTE_URL=$(GIT_REMOTE_URL); basename $$(dirname "$${GIT_REMOTE_URL//://}"))/$(shell basename "$(GIT_REMOTE_URL)" .git)

GIT_REMOTE_ORIGIN_URL ?= $(shell $(GIT) config remote.$(GIT_REMOTE_ORIGIN).url 2>/dev/null)
GIT_REMOTE_ORIGIN_SLUG ?= $(shell test -n $(GIT_REMOTE_ORIGIN_URL); GIT_REMOTE_ORIGIN_URL=$(GIT_REMOTE_ORIGIN_URL); basename $$(dirname "$${GIT_REMOTE_ORIGIN_URL//://}"))/$(shell basename "$(GIT_REMOTE_ORIGIN_URL)" .git)
$(foreach VAR,GIT_REMOTE_ORIGIN_URL GIT_REMOTE_ORIGIN_SLUG,$(call make-lazy-once,$(VAR)))

GIT_REMOTE_OR_ORIGIN_URL = $(shell $(GIT) config remote.$(GIT_REMOTE_OR_ORIGIN).url 2>/dev/null)
GIT_REMOTE_OR_ORIGIN_SLUG = $(shell test -n $(GIT_REMOTE_OR_ORIGIN_URL); GIT_REMOTE_OR_ORIGIN_URL=$(GIT_REMOTE_OR_ORIGIN_URL); basename $$(dirname "$${GIT_REMOTE_OR_ORIGIN_URL//://}"))/$(shell basename "$(GIT_REMOTE_OR_ORIGIN_URL)" .git)
# editorconfig-checker-enable max_line_length

GIT_REPO_HAS_CHANGED_FILES = $(shell $(GIT) status --porcelain | $(GREP) -q -v -e "^$$" && \
	$(ECHO) true || $(ECHO) false)
GIT_REPO_HAS_STAGED_FILES = $(shell $(GIT) status --porcelain | $(GREP) -q -e "^[^ U\?]" && \
	$(ECHO) true || $(ECHO) false)
GIT_REPO_HAS_UNSTAGED_FILES = $(shell $(GIT) status --porcelain | $(GREP) -q -e "^ [^ ]" && \
	$(ECHO) true || $(ECHO) false)
GIT_REPO_HAS_UNTRACKED_FILES = $(shell $(GIT) status --porcelain | $(GREP) -q -e "^?\?" && \
	$(ECHO) true || $(ECHO) false)
GIT_REPO_HAS_CONFLICTS = $(shell $(GIT) status --porcelain | $(GREP) -q -e "^\(DD\|AU\|UD\|UA\|DU\|AA\|UU\)" && \
	$(ECHO) true || $(ECHO) false)

GIT_CHECK_IGNORE = $(shell $(GIT) check-ignore $(MAKE_PATH) >/dev/null 2>&1 && $(ECHO) true || $(ECHO) false)
GIT_INSIDE_WORK_TREE = $(shell $(GIT) rev-parse --is-inside-work-tree >/dev/null 2>&1 && $(ECHO) true || $(ECHO) false)
$(foreach VAR,GIT_CHECK_IGNORE GIT_INSIDE_WORK_TREE,$(call make-lazy-once,$(VAR)))
GIT_TRACKED := false
ifeq (truefalse,$(GIT_INSIDE_WORK_TREE)$(GIT_CHECK_IGNORE))
GIT_TRACKED := true
endif

# editorconfig-checker-disable max_line_length
# NOTE cannot use # editorconfig-checker-disable-line because it might add faux whitespace
# Convert common git remote forms to git@host:org/repo.git.
git_url_to_ssh = $(if $(strip $(1)),$(call git_url_to_ssh/_from,$(strip $(1))),:)
git_url_to_ssh/_from = $(if $(findstring ://,$(1)),$(call git_url_to_ssh/_scheme,$(1)),$(call git_url_to_ssh/_scp,$(1)))
git_url_to_ssh/_scheme = $(call git_url_to_ssh/_build,$(call git_url_to_ssh/_host,$(call git_url_to_ssh/_scheme_rest,$(1))),$(call git_url_to_ssh/_path,$(call git_url_to_ssh/_scheme_rest,$(1))))
git_url_to_ssh/_scp = $(call git_url_to_ssh/_build,$(call git_url_to_ssh/_host,$(subst :,/,$(1))),$(call git_url_to_ssh/_path,$(subst :,/,$(1))))
git_url_to_ssh/_scheme_rest = $(patsubst https://%,%,$(patsubst http://%,%,$(patsubst ssh://%,%,$(patsubst git://%,%,$(1)))))
git_url_to_ssh/_host = $(lastword $(subst @, ,$(firstword $(subst /, ,$(1)))))
git_url_to_ssh/_path = $(patsubst %.git,%,$(patsubst %/,%,$(patsubst $(firstword $(subst /, ,$(1)))/%,%,$(1))))
git_url_to_ssh/_build = git@$(1):$(2).git
# editorconfig-checker-enable max_line_length

# ------------------------------------------------------------------------------

.PHONY: debug/git
debug/git: debug/env/git
debug/git:
	:
# END # misc.git.inc.mk

# BEGIN # misc.github.inc.mk
GITHUB_ACTIONS ?=
GITHUB_EVENT_NAME ?=
GITHUB_SERVER_URL ?= https://github.com
ifneq (,$(GITHUB_ACTIONS))
GITHUB_USERNAME = $(shell \
	$(GH) auth status 2>&1 | $(GREP) -o "Logged in to $(GH_HOST) \(as\|account\) [^ ]\+" | $(GREP) -o "[^ ]\+$$")
endif
export GH_HOST ?= $(shell basename "$(GITHUB_SERVER_URL)")
$(call make-lazy-once,GH_HOST)

# ------------------------------------------------------------------------------

# Opt-in: SANE_RELEASE += release/github
.PHONY: release/github
release/github:
	$(GH) release create --verify-tag --generate-notes $(GIT_TAG)
# END # misc.github.inc.mk

# BEGIN # misc.gitlab.inc.mk
GITLAB_CI ?=
CI_SERVER_URL ?= https://gitlab.com
ifneq (,$(GITLAB_CI))
GITLAB_USERNAME = $(shell \
	$(GLAB) auth status 2>&1 | $(GREP) -o "Logged in to $(notdir $(GITLAB_HOST)) as [^ ]\+" | $(GREP) -o "[^ ]\+$$")
endif
# Only in CI: elsewhere glab keeps using its own default host.
ifneq (,$(GITLAB_CI))
export GITLAB_HOST ?= $(shell basename "$(CI_SERVER_URL)")
$(call make-lazy-once,GITLAB_HOST)
endif

# ------------------------------------------------------------------------------

# Opt-in: SANE_RELEASE += release/gitlab
.PHONY: release/gitlab
release/gitlab:
	$(GLAB) release create $(GIT_TAG) --notes "Release $(GIT_TAG)"
# END # misc.gitlab.inc.mk

# BEGIN # misc.os.inc.mk
ARCH = $(shell $(UNAME) -m)
# https://github.com/containerd/containerd/blob/f2c3122e9c6470c052318497899b290a5afc74a5/platforms/platforms.go#L88-L94
# https://github.com/BretFisher/multi-platform-docker-build
ARCH_NORMALIZED = $(shell $(ECHO) $(ARCH) | $(SED) \
	-e "s|^aarch64$$|arm64|" \
	-e "s|^arm64/v8$$|arm64|" \
	-e "s|^armhf$$|arm|" \
	-e "s|^arm64/v7$$|arm|" \
	-e "s|^armel$$|arm/v6|" \
	-e "s|^i386$$|386|" \
	-e "s|^i686$$|386|" \
	-e "s|^x86_64$$|amd64|" \
	-e "s|^x86-64$$|amd64|" \
)
ARCH_SHORT = $(shell $(ECHO) $(ARCH) | $(GREP) -q "64" && $(ECHO) "x64" || $(ECHO) "x86")
ARCH_BIT = $(shell $(ECHO) $(ARCH) | $(GREP) -q "64" && $(ECHO) "64" || $(ECHO) "32")
$(foreach VAR,ARCH ARCH_NORMALIZED ARCH_SHORT ARCH_BIT,$(call make-lazy,$(VAR)))

OS = $(shell $(UNAME) | $(TR) "[:upper:]" "[:lower:]")
OS_SHORT = $(shell $(ECHO) $(OS) | $(SED) "s/^\([[:alpha:]]\{1,\}\).*\$$/\1/g")
$(foreach VAR,OS OS_SHORT,$(call make-lazy,$(VAR)))

HOST ?= $(shell hostname)
HOST_SHORT = $(shell hostname -s)

# XDG base directories: XDG spec defaults when unset or empty
XDG_CONFIG_HOME ?= $(HOME)/.config
XDG_DATA_HOME ?= $(HOME)/.local/share

SANE_DEBUG_OS = \
	debug/os \
	debug/os/$(OS_SHORT) \

# ------------------------------------------------------------------------------

.PHONY: debug/os
debug/os:
	$(ECHO)
	$(ECHO_DO) "Debug variables (OS)..."
	$(ECHO) "ARCH=$(ARCH)"
	$(ECHO) "ARCH_BIT=$(ARCH_BIT)"
	$(ECHO) "ARCH_NORMALIZED=$(ARCH_NORMALIZED)"
	$(ECHO) "ARCH_SHORT=$(ARCH_SHORT)"
	$(ECHO) "HOST=$(HOST)"
	$(ECHO) "HOST_SHORT=$(HOST_SHORT)"
	$(ECHO) "OS=$(OS)"
	$(ECHO) "OS_SHORT=$(OS_SHORT)"
	$(ECHO_DONE)


.PHONY: debug/os/darwin
debug/os/darwin:
	$(ECHO)
	$(ECHO_DO) "Debug OS (Darwin)..."
	set -x && /usr/bin/sw_vers || true
	set -x && /usr/bin/xcodebuild -version || true
	set -x && /usr/bin/xcode-select --print-path || true
	set -x && /usr/bin/xcrun --version || true
#	set -x && /usr/sbin/system_profiler || true # too slow, so output only some data types
	set -x && /usr/sbin/system_profiler SPSoftwareDataType || true
	set -x && /usr/sbin/system_profiler SPDeveloperToolsDataType || true
	set -x && /usr/sbin/system_profiler SPHardwareDataType || true
	set -x && /usr/sbin/system_profiler SPMemoryDataType || true
	set -x && /usr/sbin/system_profiler SPStorageDataType || true
	$(ECHO_DONE)


.PHONY: debug/os/linux
debug/os/linux:
	$(ECHO)
	$(ECHO_DO) "Debug OS (Linux)..."
	set -x && /usr/bin/lsb_release -a || true
	set -x && cat /etc/os-release || true
	set -x && uname -a || true
	set -x && df -h || true
	set -x && free -h || true
	$(ECHO_DONE)
# END # misc.os.inc.mk

# BEGIN # misc.source-const.inc.mk
# CONST*.inc{,.secret} files are "env" file i.e. "KEY=VALUE" lines intended for both GNU Make and Bash
# Empty or # commented lines are ignored.

ifneq (,$(wildcard $(GIT_ROOT)/CONST*.inc))
include $(wildcard $(GIT_ROOT)/CONST*.inc)
export $(shell \
	$(CAT) $(wildcard $(GIT_ROOT)/CONST*.inc) \
	| $(GREP) --only-matching "^[^ =]\+=" \
	| $(SED) "s/=$$//g")
endif

ifneq (,$(wildcard $(MAKE_PATH)/CONST*.inc))
include $(wildcard $(MAKE_PATH)/CONST*.inc)
export $(shell \
	$(CAT) $(wildcard $(MAKE_PATH)/CONST*.inc) \
	| $(GREP) --only-matching "^[^ =]\+=" \
	| $(SED) "s/=$$//g")
endif

ifeq (true,$(IS_DECRYPTED))

ifneq (,$(wildcard $(GIT_ROOT)/CONST*.inc.secret))
include $(wildcard $(GIT_ROOT)/CONST*.inc.secret)
export $(shell \
	$(CAT) $(wildcard $(GIT_ROOT)/CONST*.inc.secret) \
	| $(GREP) --only-matching "^[^ =]\+=" \
	| $(SED) "s/=$$//g")
endif

ifneq (,$(wildcard $(MAKE_PATH)/CONST*.inc.secret))
include $(wildcard $(MAKE_PATH)/CONST*.inc.secret)
export $(shell \
	$(CAT) $(wildcard $(MAKE_PATH)/CONST*.inc.secret) \
	| $(GREP) --only-matching "^[^ =]\+=" \
	| $(SED) "s/=$$//g")
endif

endif
# END # misc.source-const.inc.mk
# only the top-most template loads misc.path here; extra loads it after its deps modules
ifeq (std,$(SANE_MK_TPL))
endif


# BEGIN # target.env.inc.mk
.PHONY: guard-env-%
guard-env-%: # Guard on environment variable.
	@if [ "$($*)" = "" ] && [ "$${$*:-}" = "" ]; then \
		$(ECHO) >&2 "ERROR: Environment variable $* is not defined!"; \
		exit 1; \
	fi


.PHONY: guard-env-has-%
guard-env-has-%: # Guard on environment executable.
	@command -v "${*}" >/dev/null 2>&1 || { \
		$(ECHO) >&2 "ERROR: Please install ${*}!"; \
		exit 1; \
	}
# END # target.env.inc.mk

# BEGIN # target.help.inc.mk
# editorconfig-checker-disable max-line-length

# Target groups, e.g. docker for docker/*: `make help` shows only help/docker,
# `make help/docker` shows the docker targets. A module declares its group with
#   HELP_GROUPS += docker
#   help/docker: HELP_GROUP = docker
#   help/docker: help/group
#   help/docker: ## Show the docker targets.
HELP_GROUPS ?=

# Hidden targets, e.g. version in HELP_HIDE += version: `make help` skips them,
# `make help/all` still lists them. Works for targets without a group.
HELP_HIDE ?=

# Lines like "  target##text" for every `target: ## text`. Needs RANDOM_MARKER.
HELP_TARGETS = \
	$(CAT) $(MAKEFILE_LIST) | \
		$(SED) "s|^\([^$(hash).\$$\t][^=]\{1,\}\):[^=]\{0,\}[[:space:]]$(hash)$(hash)[[:space:]]\{1,\}\(.\{1,\}\)\$$|$(RANDOM_MARKER)  \1$(hash)$(hash)\2|g" | \
		{ $(GREP) "^$(RANDOM_MARKER)" || true; } | \
		$(SED) "s|^$(RANDOM_MARKER)||g" | \
		$(SORT) -u

.PHONY: help
help: help/main
help: ## Show this help message.
	:


.PHONY: help/main
help/main:
	$(eval RANDOM_MARKER := $(shell $(HEXDUMP) -n 16 -e '4/4 "%08X" 1 "\n"' /dev/random))
	@$(ECHO)
	@$(ECHO) "usage: $(MAKE:$(firstword $(MAKE))=$$(basename $(firstword $(MAKE)))) [targets]"
#	print any manual instructions
	@$(ECHO)
	@$(CAT) $(MAKEFILE_LIST) | \
		$(SED) -e "s|^##[[:space:]]\{1,\}\(.\{1,\}\)\$$|$(RANDOM_MARKER)  \1|g" -e "s|^##\$$|$(RANDOM_MARKER)|g" | \
		{ $(GREP) "^$(RANDOM_MARKER)" || true; } | \
		$(SED) "s|^$(RANDOM_MARKER)||g" | \
		$(COLUMN) -t -s "##"
#	print main targets
	@$(ECHO)
	@$(ECHO) "Main targets:"
	@$(HELP_TARGETS) | \
		$(GREP) -v -e "^$$" $(foreach GROUP,$(HELP_GROUPS),-e "^  $(GROUP)/") $(foreach TARGET,$(HELP_HIDE) $(HELP_SANE_MEMBERS),-e "^  $(TARGET)##") | \
		$(COLUMN) -t -s "##"
	@$(ECHO)


.PHONY: help/group
help/group:
	$(eval RANDOM_MARKER := $(shell $(HEXDUMP) -n 16 -e '4/4 "%08X" 1 "\n"' /dev/random))
	@$(ECHO)
	@$(ECHO) "$(HELP_GROUP) targets:"
	@$(HELP_TARGETS) | \
		{ $(GREP) -e "^  $(HELP_GROUP)/" -e "^  $(HELP_GROUP)##" || true; } | \
		$(COLUMN) -t -s "##"
	@$(ECHO)


.PHONY: help/all
help/all: ## Show this help message, including all targets and source Makefiles.
	$(eval RANDOM_MARKER := $(shell $(HEXDUMP) -n 16 -e '4/4 "%08X" 1 "\n"' /dev/random))
	@$(ECHO)
	@$(ECHO) "usage: $(MAKE:$(firstword $(MAKE))=$$(basename $(firstword $(MAKE)))) [targets]"
#	print any manual instructions
	@$(ECHO)
	@$(CAT) $(MAKEFILE_LIST) | \
		$(SED) -e "s|^##[[:space:]]\{1,\}\(.\{1,\}\)\$$|$(RANDOM_MARKER)  \1|g" -e "s|^##\$$|$(RANDOM_MARKER)|g" | \
		{ $(GREP) "^$(RANDOM_MARKER)" || true; } | \
		$(SED) "s|^$(RANDOM_MARKER)||g" | \
		$(COLUMN) -t -s "##"
#	print all targets
	@$(ECHO)
	@$(ECHO) "Available targets:"
	@for Makefile in $(filter-out %Makefile.lazy,$(MAKEFILE_LIST)); do \
		$(CAT) $${Makefile} | \
		$(SED) "s|^\([^#.\$$\t][^=]\{1,\}\):[^#]\{0,\}\$$|$(RANDOM_MARKER)  \1##$${Makefile#$(MAKE_PATH)/}##|g" | \
		$(SED) "s|^\([^#.\$$\t][^=]\{1,\}\):[^#]\{0,\}\([[:space:]]##[[:space:]]\{1,\}\(.\{1,\}\)\)\?\$$|$(RANDOM_MARKER)  \1##$${Makefile#$(MAKE_PATH)/}##\3|g"; \
	done | \
		{ $(GREP) "^$(RANDOM_MARKER)" || true; } | \
		$(SED) "s|^$(RANDOM_MARKER)||g" | \
		$(SORT) -u | \
		$(COLUMN) -t -s "##"
	@$(ECHO)

.PHONY: help/vars
help/vars: ## Show the variables defined in the Makefiles. Use printvars for values.
	@for Makefile in $(filter-out %Makefile.lazy,$(MAKEFILE_LIST)); do \
		$(CAT) $${Makefile} | \
		$(SED) -n "s|^\([A-Za-z_][A-Za-z0-9_]*\)[[:space:]]*[?:+]*=.*\$$|\1##$${Makefile#$(MAKE_PATH)/}|p"; \
	done | \
		$(SORT) -u | \
		$(COLUMN) -t -s "##"

# editorconfig-checker-enable max-line-length
# END # target.help.inc.mk

# BEGIN # target.lazy.inc.mk
Makefile.lazy:
	@$(foreach V, $(sort $(.VARIABLES_LAZY)), \
		$(if $(filter $(V)_NOT_FOUND,$($V)),, \
			$(ECHO) "$V:=$(subst ",\",$($V))" >> $@;))
# END # target.lazy.inc.mk

# BEGIN # target.noop.inc.mk
# noop TARGET
# Usage:
# my-target: my-optional-target | noop
.PHONY: noop
noop:
	@:

# noop/% TARGET
# Usage:
# my-target: noop/my-optional-target
.PHONY: noop/%
noop/%:
	@$(ECHO_INFO) "Skipping $*..."
	@:

# skip/% TARGET, alias to noop/%
# Usage:
# my-target: skip/my-optional-target
.PHONY: skip/%
skip/%:
	@$(ECHO_INFO) "Skipping $*..."
	@:
# END # target.noop.inc.mk

# BEGIN # target.printvar.inc.mk
# see https://blog.melski.net/2010/11/30/makefile-hacks-print-the-value-of-any-variable/

# see https://www.gnu.org/software/make/manual/html_node/Origin-Function.html
MAKEFILE_ORIGINS := \
	default \
	environment \
	environment\ override \
	file \
	command\ line \
	override \
	automatic \
	\%

PRINTVARS_VARIABLES_IGNORE += \
	exportifdef \
	global-which \
	ifdef_any_of \
	ifndef_any_of \
	which \

PRINTVARS_MAKEFILE_ORIGINS_TARGETS += \
	$(patsubst %,printvars/%,$(MAKEFILE_ORIGINS)) \

# ------------------------------------------------------------------------------

.PHONY: printvars
printvars: printvars/file
printvars: ## Print all Makefile variables (file origin). Use printvar/<var> for only one.
	:


.PHONY: $(PRINTVARS_MAKEFILE_ORIGINS_TARGETS)
$(PRINTVARS_MAKEFILE_ORIGINS_TARGETS):
	@$(foreach V, $(sort $(filter-out $(PRINTVARS_VARIABLES_IGNORE),$(.VARIABLES))), \
		$(if $(filter $(@:printvars/%=%), $(origin $V)), \
			$(info $V=$($V)$(\n)$(space) origin = $(origin $V)$(\n)$(space) flavor = $(flavor $V)$(\n)$(space) value = $(value  $V)))) # editorconfig-checker-disable-line
			,:) # editorconfig-checker-disable-line
	@$(foreach V, $(sort $(filter $(PRINTVARS_VARIABLES_IGNORE),$(.VARIABLES))), \
		$(if $(filter $(@:printvars/%=%), $(origin $V)), \
			$(info $V was skipped based on PRINTVARS_VARIABLES_IGNORE.), \
			:))


.PHONY: printvars/lazy
printvars/lazy:
	@$(foreach V, $(sort $(.VARIABLES_LAZY)), \
		$(info $V=$($V)))


.PHONY: printvar/%
printvar/%:
	$(info $*=$($*)$(\n)$(space) origin = $(origin $*)$(\n)$(space) flavor = $(flavor $*)$(\n)$(space) value = $(value  $*)) # editorconfig-checker-disable-line


.PHONY: printenv
printenv: ## Print all Makefile variables (printenv style). Use printenv/<var> for only one.
	@$(foreach V, $(sort $(filter-out $(PRINTVARS_VARIABLES_IGNORE),$(.VARIABLES))), \
		$(if $(filter file, $(origin $V)), \
			$(info $V=$($V)), \
			:))


.PHONY: printenv/%
printenv/%:
	$(info $*=$($*))
# END # target.printvar.inc.mk

# BEGIN # target.shell.inc.mk
SHELL_ENV ?=
SHELL_NOTICE ?=

# ------------------------------------------------------------------------------

.PHONY: bash
bash: ## Start a bash shell with make's environment.
	$(ECHO_INFO) "Starting a bash shell with make's environment..."
	$(SHELL_BASH_NOTICE)
	$(ENV) $(SHELL_ENV) bash


.PHONY: bash/%
bash/%:
	$(ENV) $(SHELL_ENV) bash -c "$*"


.PHONY: shell
shell: ## Start a shell with make's environment.
	$(ECHO_INFO) "Starting a shell with make's environment..."
	$(SHELL_NOTICE)
	$(ENV) $(SHELL_ENV) $(SHELL_BAK)


.PHONY: shell/%
shell/%:
	$(ENV) $(SHELL_ENV) $(SHELL_BAK) -c "$*"
# END # target.shell.inc.mk

# BEGIN # target.std.inc.mk
SANE_BUILD ?= noop
SANE_CHECK ?= noop
SANE_CLEAN ?= noop
SANE_DEBUG ?= noop
SANE_DEPS_FILES ?= noop
SANE_DEPS_FOLDERS ?= noop
SANE_DEPS_GITIGNORE ?= noop
SANE_DEPS_UPGRADE ?= noop
SANE_DIST ?= noop
SANE_SYSTEM ?= noop
SANE_TEST ?= noop

SANE_ALL_DEFAULT := deps check build
SANE_ALL ?= noop $(SANE_ALL_DEFAULT)

SANE_CI_DEFAULT := all test
SANE_CI ?= noop $(SANE_CI_DEFAULT)

SANE_DEPS_DEFAULT := deps/folders deps/files
ifeq ($(MAKE_PATH),$(GIT_ROOT))
SANE_DEPS_DEFAULT += deps/gitignore
endif
SANE_DEPS ?= noop $(SANE_DEPS_DEFAULT)

# NOTE SANE_<NAME>_FILTER_OUT drops targets from SANE_<NAME> when running it,
# e.g. SANE_CHECK_FILTER_OUT=check/yamllint make check
sane-filter-out = $(filter-out $(value $(1)_FILTER_OUT),$($(1)))

HELP_SANE_MEMBERS = $(filter-out noop \
	system all deps deps/files deps/folders deps/gitignore deps/upgrade \
	check build test dist ci clean debug, \
	$(SANE_SYSTEM) $(SANE_ALL) $(SANE_DEPS) $(SANE_DEPS_FILES) \
	$(SANE_DEPS_FOLDERS) $(SANE_DEPS_GITIGNORE) $(SANE_DEPS_UPGRADE) \
	$(SANE_CHECK) $(SANE_BUILD) $(SANE_TEST) $(SANE_DIST) $(SANE_CI) \
	$(SANE_CLEAN) $(SANE_DEBUG))

define help-sane-group
.PHONY: help/$(1)
help/$(1):
	$$(eval RANDOM_MARKER := $$(shell $$(HEXDUMP) -n 16 -e '4/4 "%08X" 1 "\n"' /dev/random))
	@$$(ECHO)
	@$$(ECHO) "$(1) targets:"
	@{ $$(foreach TARGET,$$(filter-out noop,$$($(2))),$$(ECHO) "  $$(TARGET)##";) \
		$$(HELP_TARGETS) | $$(GREP) -e "^  $(1)##" -e "^  $(1)/" || true; } | \
		$$(SED) "s|^  ||" | $$(SORT) -s -u -t'#' -k1,1 | $$(COLUMN) -t -s "##"
	@$$(ECHO)


endef
$(eval $(call help-sane-group,system,SANE_SYSTEM))
$(eval $(call help-sane-group,deps,SANE_DEPS))
$(eval $(call help-sane-group,check,SANE_CHECK))
$(eval $(call help-sane-group,build,SANE_BUILD))
$(eval $(call help-sane-group,test,SANE_TEST))
$(eval $(call help-sane-group,dist,SANE_DIST))
$(eval $(call help-sane-group,clean,SANE_CLEAN))

# NOTE use *.generated.* to mark generated files
GENERATED_FILES_FILTER_OUT = \
	$(wildcard *.generated.*) \
	$(wildcard */*.generated.*) \
	$(wildcard */*/*.generated.*) \
	$(wildcard */*/*/*.generated.*) \
	$(wildcard */*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*/*/*/*/*.generated.*) \

# NOTE variable for filtering out files from checks
DEFAULT_FILES_FILTER_OUT += \
	LICENSE $(GIT_ROOT_REL)/LICENSE \
	NOTICE $(GIT_ROOT_REL)/NOTICE \
	UNLICENSE $(GIT_ROOT_REL)/UNLICENSE \
	$(GENERATED_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: prehook/% posthook/%
prehook/%:
	:

posthook/%:
	:

# ------------------------------------------------------------------------------

.PHONY: system
system: prehook/system
system: ## Install system dependencies.
	$(RM) Makefile.lazy
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_SYSTEM)
	$(MAKE_DASH_F) check/gnu-compat
	$(MAKE_DASH_F) posthook/$@


.PHONY: all
all: prehook/all
all:
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_ALL)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps
deps: prehook/deps
deps: ## Install local dependencies.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/files
deps/files: prehook/deps/files
deps/files:
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS_FILES)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/folders
deps/folders: prehook/deps/folders
deps/folders:
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS_FOLDERS)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/gitignore
deps/gitignore: prehook/deps/gitignore
deps/gitignore:
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS_GITIGNORE)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/upgrade
deps/upgrade: prehook/deps/upgrade
deps/upgrade: ## Upgrade local dependencies.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS_UPGRADE)
	$(MAKE_DASH_F) posthook/$@


.PHONY: check
check: prehook/check
check: ## Check.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_CHECK)
	$(MAKE_DASH_F) posthook/$@


.PHONY: build
build: prehook/build
build: ## Build.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_BUILD)
	$(MAKE_DASH_F) posthook/$@


.PHONY: test
test: prehook/test
test: ## Test.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_TEST)
	$(MAKE_DASH_F) posthook/$@


.PHONY: dist
dist: prehook/dist
dist: ## Build distribution files.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DIST)
	$(MAKE_DASH_F) posthook/$@

# ------------------------------------------------------------------------------

.PHONY: ci
ci: prehook/ci
ci: ## CI.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_CI)
	$(MAKE_DASH_F) posthook/$@


.PHONY: clean
clean: prehook/clean
clean: ## Clean.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_CLEAN)
	$(MAKE_DASH_F) posthook/$@


# NOTE SANE_DEBUG maps deps/*, check/* and test/* to debug/*; not every one has a debug target.
debug/%:
	:


.PHONY: debug
debug: prehook/debug
debug: ## Debug environment and software versions.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEBUG)
	$(MAKE_DASH_F) posthook/$@
# END # target.std.inc.mk

# BEGIN # target.verbose.inc.mk
.PHONY: verbose/%
verbose/%: ## Run a target with verbosity on (VERBOSE=1 or V=1).
	@$(MAKE_DASH_F) V=1 $*
# END # target.verbose.inc.mk


# BEGIN # debug.env.inc.mk
SANE_DEBUG_ENV = \
	debug/env \
	debug/env/git \
	debug/env/gh \
	debug/env/node \

# ------------------------------------------------------------------------------

.PHONY: debug/env
debug/env:
	$(ECHO)
	$(ECHO_DO) "Debug env..."
	$(ECHO) "BASH=$(BASH)"
	$(ECHO) "CI=$(CI)"
	$(ECHO) "HOST=$(HOST)"
	$(ECHO) "LANG=$(LANG)"
	$(ECHO) "LC_ALL=$(LC_ALL)"
	$(ECHO) "MAKE=$(MAKE)"
	$(ECHO) "SHELL=$(SHELL)"
	$(ECHO) "TZ=$(TZ)"
	$(ECHO) "USER=$(USER)"
	$(ECHO) "V=$(V)"
	$(ECHO) "VERBOSE=$(VERBOSE)"
	$(ECHO_DONE)
	$(ECHO)
	$(ECHO_DO) "Debug env (paths)..."
	$(ECHO) "GIT_ROOT=$(GIT_ROOT)"
	$(ECHO) "HOME=$(HOME)"
	$(ECHO) "MAKE_PATH=$(MAKE_PATH)"
	$(ECHO) "PATH=$(PATH)"
	$(ECHO) "PWD=$(PWD)"
	$(ECHO) "SANE_MK_ROOT=$(SANE_MK_ROOT)"
	$(ECHO_DONE)



.PHONY: debug/env/git
debug/env/git:
	$(ECHO)
	$(ECHO_DO) "Debug env (Git)..."
	$(ECHO) "GIT=$(GIT)"
	$(ECHO) "GIT_BRANCH=$(GIT_BRANCH)"
	$(ECHO) "GIT_DESCRIBE=$(GIT_DESCRIBE)"
	$(ECHO) "GIT_HASH=$(GIT_HASH)"
	$(ECHO) "GIT_REMOTE_OR_ORIGIN_URL=$(GIT_REMOTE_OR_ORIGIN_URL)"
	set -x && $(GIT) --version || true
	$(ECHO_DONE)


.PHONY: debug/env/gh
debug/env/gh:
	$(ECHO)
	$(ECHO_DO) "Debug env (GitHub)..."
	$(ECHO) "GH=$(GH)"
	$(ECHO) "GH_HOST=$(GH_HOST)"
	set -x && $(GH) --version || true
	set -x && $(GH) auth status || true
	set -x && $(GH) api /user || true
	$(ECHO_DONE)



.PHONY: debug/env/node
debug/env/node:
	$(ECHO)
	$(ECHO_DO) "Debug env (NodeJS)..."
	$(ECHO) "N=$(N)"
	$(ECHO) "NODE=$(NODE)"
	set -x && $(N) --version || true
	set -x && $(NODE) --version || true
	$(ECHO)
# END # debug.env.inc.mk

SANE_DEBUG += \
	$(SANE_DEBUG_ENV) \


# BEGIN # misc.release.inc.mk
# Releases on a forge. Independent of misc.version: it works on the tag at HEAD, however it got there.
# Opt-in: SANE_RELEASE += release/github (or release/gitlab)
SANE_RELEASE ?= noop


# ------------------------------------------------------------------------------

.PHONY: release
release: ## Create a forge release for the tag at HEAD. Opt-in with SANE_RELEASE.
	$(MAKE_DASH_F) $(SANE_RELEASE)
# END # misc.release.inc.mk

# BEGIN # misc.version.inc.mk
# ------------------------------------------------------------------------------

# Git only: the branch, the tag and the moving branches (latest, vX, vX.Y) in one atomic push.
.PHONY: version/push
version/push:
	{ \
		$(GIT) push --atomic --no-follow-tags $(GIT_REMOTE_OR_ORIGIN) \
			HEAD:refs/heads/$(GIT_BRANCH) \
			refs/tags/$(GIT_TAG):refs/tags/$(GIT_TAG) \
			HEAD:refs/heads/latest \
			HEAD:refs/heads/$$($(ECHO) $(GIT_TAG) | $(CUT) -d. -f1-2) \
			HEAD:refs/heads/$$($(ECHO) $(GIT_TAG) | $(CUT) -d. -f1); \
	} || { \
		$(ECHO_ERR) "Failed to push. Reverting..."; \
		V= $(MAKE_DASH_F) version/revert; \
		exit 1; \
	}


.PHONY: version/revert
version/revert:
	$(GIT) status
	[[ -z "$(GIT_TAG)" ]] || { \
		$(GIT) tag --delete $(GIT_TAG); \
		$(GIT) reset --hard HEAD~1; \
	}


.PHONY: version/patch version/minor version/major
version/patch version/minor version/major:
	$(eval VSN_LEVEL := $(@:version/%=%))
	$(MAKE_DASH_F)
	$(NPM) version $(VSN_LEVEL) || { \
		$(ECHO_ERR) "Failed to bump version. Reverting..."; \
		V= $(MAKE_DASH_F) version/revert; \
		exit 1; \
	}
	$(MAKE_DASH_F) version/push


.PHONY: version
version: version/patch
version: ## Publish bugfixes. Use 'make version/minor' for features, 'make version/major' for breaking changes.
	:
# END # misc.version.inc.mk

-include Makefile.lazy

# only the top-most template loads misc.lazy, after all other modules
ifeq (std,$(SANE_MK_TPL))
endif
SANE_MK_INCLUDED := 1

endif
# END # template/sane.std.mk

# BEGIN # extra



# BEGIN # tpl.extra/debug.env.extra.inc.mk
SANE_DEBUG_ENV += \
	debug/env/homebrew \
	debug/env/python \

# ------------------------------------------------------------------------------


.PHONY: debug/env/homebrew
debug/env/homebrew:
	$(ECHO)
	$(ECHO_DO) "Debug env (Homebrew)..."
	$(ECHO) "BREW=$(BREW)"
	$(ECHO) "HOMEBREW_PREFIX=$(HOMEBREW_PREFIX)"
	set -x && $(BREW) --version || true
	set -x && $(BREW) doctor || true
	$(ECHO_DONE)

.PHONY: debug/env/python
debug/env/python:
	$(ECHO)
	$(ECHO_DO) "Debug env (Python)..."
	$(ECHO) "PYTHON=$(PYTHON)"
	$(ECHO) "PYTHON3=$(PYTHON3)"
	set -x && $(PYTHON) --version || true
	set -x && $(PYTHON3) --version || true
	$(ECHO_DONE)
# END # tpl.extra/debug.env.extra.inc.mk

# BEGIN # tpl.extra/misc.python.inc.mk
PYTHON_FILES_EXT = $(filter %.py,$(GIT_LS_ONCE))
PYTHON_FILES_SHEBANG = \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | \
		while read -r FILE; do \
		[[ ! -L "$${FILE}" ]] || continue; \
		[[ -f "$${FILE}" ]] || continue; \
		[[ -x "$${FILE}" ]] || continue; \
		$(HEAD) -n1 "$${FILE}" | $(GREP) "^$(hash)!/" | $(GREP) -q -e "\b\(python\|python2\|python3\|uv\)\b" || continue; \
		$(ECHO) "$${FILE}"; \
	done)
$(foreach VAR,PYTHON_FILES_EXT PYTHON_FILES_SHEBANG,$(call make-lazy-once,$(VAR)))
# END # tpl.extra/misc.python.inc.mk


# BEGIN # tpl.extra/target.brew.inc.mk
# ------------------------------------------------------------------------------

HELP_GROUPS += brew

.PHONY: help/brew
help/brew: HELP_GROUP = brew
help/brew: help/group
help/brew: ## Show the brew targets.
	:


.PHONY: brew/list
brew/list: ## List Homebrew packages installed on request.
	$(BREW) list --install-on-request


.PHONY: brew/list/all
brew/list/all: ## List all Homebrew packages, including dependencies.
	$(BREW) list


.PHONY: brew/list/pinned
brew/list/pinned: ## List pinned Homebrew packages.
	$(BREW) list --pinned


.PHONY: brew/upgrade
brew/upgrade: ## Upgrade all Homebrew packages.
	$(BREW) update
	$(BREW) upgrade
	$(BREW) cleanup --prune=all
# END # tpl.extra/target.brew.inc.mk

# BEGIN # tpl.extra/system.brewfile.inc.mk
# Use Homebrew to install dependencies on macOS/Linux.
# For extensibility, the Brewfile is processed with
# envsubst-like variable substitution and support for # source directives.

export HOMEBREW_DISPLAY_INSTALL_TIMES ?= 1
export HOMEBREW_FAIL_LOG_LINES ?= 100
export HOMEBREW_NO_ENV_HINTS ?= 1
export HOMEBREW_NO_INSTALL_CLEANUP ?= 1
export HOMEBREW_VERBOSE_USING_DOTS ?= 1

ifeq (,$(HOMEBREW_PREFIX))
HOMEBREW_PREFIX := $(shell brew --prefix 2>/dev/null)
ifeq (,$(HOMEBREW_PREFIX))
ifneq (,$(wildcard /opt/homebrew/bin/brew))
HOMEBREW_PREFIX := /opt/homebrew
else ifneq (,$(wildcard /usr/local/bin/brew))
HOMEBREW_PREFIX := /usr/local
else ifneq (,$(wildcard /home/linuxbrew/.linuxbrew/bin/brew))
HOMEBREW_PREFIX := /home/linuxbrew/.linuxbrew
endif
endif
export HOMEBREW_PREFIX
endif

PATH_BREW_DIRS = \
	opt/zip/bin \
	opt/unzip/bin \
	opt/tfenv/bin \
	opt/openssl@3/bin \
	opt/gnu-getopt/bin \
	opt/curl/bin \
	opt/make/libexec/gnubin \
	opt/gzip/libexec/gnubin \
	opt/grep/libexec/gnubin \
	opt/gpatch/libexec/gnubin \
	opt/gnu-which/libexec/gnubin \
	opt/gnu-time/libexec/gnubin \
	opt/gnu-tar/libexec/gnubin \
	opt/gnu-sed/libexec/gnubin \
	opt/gawk/libexec/gnubin \
	opt/findutils/libexec/gnubin \
	opt/coreutils/libexec/gnubin \
	sbin \
	bin \

PATH_BREW ?=
ifneq (,$(HOMEBREW_PREFIX))
PATH_BREW += $(addprefix $(HOMEBREW_PREFIX)/,$(PATH_BREW_DIRS))
endif

BREWFILE = Brewfile
BREWFILE_SH = Brewfile.sh
BREWFILE_TEST = Brewfile.test

BREW_BUNDLE_FLAGS += \

ifeq (true,$(VERBOSE))
BREW_BUNDLE_FLAGS += --verbose
endif

BREWFILE_ENV = \
	ARCH=$(ARCH) \
	ARCH_BIT=$(ARCH_BIT) \
	ARCH_NORMALIZED=$(ARCH_NORMALIZED) \
	ARCH_SHORT=$(ARCH_SHORT) \
	HOST=$(HOST) \
	HOST_SHORT=$(HOST_SHORT) \
	OS=$(OS) \
	OS_SHORT=$(OS_SHORT) \

CAT_BREWFILE = \
	$(CAT) $(BREWFILE) \
		| $(SED) "s/\$${\?ARCH}\?/$(ARCH)/g" \
		| $(SED) "s/\$${\?ARCH_BIT}\?/$(ARCH_BIT)/g" \
		| $(SED) "s/\$${\?ARCH_NORMALIZED}\?/$(ARCH_NORMALIZED)/g" \
		| $(SED) "s/\$${\?ARCH_SHORT}\?/$(ARCH_SHORT)/g" \
		| $(SED) "s/\$${\?HOST}\?/$(HOST)/g" \
		| $(SED) "s/\$${\?HOST_SHORT}\?/$(HOST_SHORT)/g" \
		| $(SED) "s/\$${\?OS}\?/$(OS)/g" \
		| $(SED) "s/\$${\?OS_SHORT}\?/$(OS_SHORT)/g" \
		| $(SED) "s/^$(hash) source \\(.\\+\\)$$/cat \1/e" \
		| $(SED) "s/^$(hash) source \\(.\\+\\)$$/cat \1/e" \
		| $(SED) "s/^$(hash) source \\(.\\+\\)$$/cat \1/e"

# ------------------------------------------------------------------------------

.PHONY: debug/brewfile/cat
debug/brewfile/cat:
	$(CAT_BREWFILE)


.PHONY: system/brewfile
system/brewfile:
ifneq (,$(wildcard $(BREWFILE)))
	unset GITHUB_ACTIONS; \
	$(CAT_BREWFILE) | brew bundle install $(BREW_BUNDLE_FLAGS) --file=-
ifneq (,$(wildcard $(BREWFILE_SH)))
	$(BREWFILE_ENV) ./$(BREWFILE_SH)
endif
else
	:
endif


.PHONY: test/system/brewfile
test/system/brewfile:
ifneq (,$(wildcard $(BREWFILE)))
	unset GITHUB_ACTIONS; \
	$(CAT_BREWFILE) | brew bundle check --verbose $(BREW_BUNDLE_FLAGS) --file=-
ifneq (,$(wildcard $(BREWFILE_TEST)))
	$(BREWFILE_ENV) ./$(BREWFILE_TEST)
endif
else
	:
endif
# END # tpl.extra/system.brewfile.inc.mk



# BEGIN # tpl.extra/deps.aqua.inc.mk
# NOTE same default as `aqua root-dir`, computed without spawning a shell
AQUA_ROOT_DIR ?= $(XDG_DATA_HOME)/aquaproj-aqua
AQUA_BIN = $(AQUA_ROOT_DIR)/bin

PATH_AQUA ?=
ifneq (,$(wildcard aqua.yaml))
PATH_AQUA += $(AQUA_BIN)
endif

DEFAULT_FILES_FILTER_OUT += \
	$(filter %aqua-checksums.json,$(GIT_LS_ONCE)) \

# ------------------------------------------------------------------------------

.PHONY: debug/aqua
debug/aqua:
	$(ECHO)
	$(ECHO_DO) "Debug aqua..."
	$(ECHO) "AQUA=$(AQUA)"
	$(ECHO) "AQUA_BIN=$(AQUA_BIN)"
	set -x && $(AQUA) --version || true
	$(ECHO_DONE)


.PHONY: deps/gitignore/aqua
deps/gitignore/aqua:
	:


.PHONY: deps/aqua
deps/aqua:
ifneq (,$(wildcard aqua.yaml))
	$(AQUA) install
else
	:
endif


.PHONY: deps/upgrade/aqua
deps/upgrade/aqua:
ifneq (,$(wildcard aqua.yaml))
	$(AQUA) update
	$(AQUA) install
ifneq (,$(wildcard aqua-checksums.json))
	$(AQUA) update-checksum --prune
endif
else
	:
endif
# END # tpl.extra/deps.aqua.inc.mk

# BEGIN # tpl.extra/deps.corepack.inc.mk
export NPM_CONFIG_UPDATE_NOTIFIER = false

COREPACK_ENABLED = $(wildcard package.json)

PATH_COREPACK ?=
ifneq (,$(wildcard $(MAKE_PATH)/node_modules/.bin))
PATH_COREPACK += $(MAKE_PATH)/node_modules/.bin
endif

DEFAULT_FILES_FILTER_OUT += \
	$(filter %package-lock.json,$(GIT_LS_ONCE)) \
	$(filter %pnpm-lock.yaml,$(GIT_LS_ONCE)) \

# ------------------------------------------------------------------------------

.PHONY: debug/corepack
debug/corepack:
	$(ECHO)
	$(ECHO_DO) "Debug Corepack..."
	$(ECHO) "COREPACK=$(COREPACK)"
	set -x && $(COREPACK) --version || true
	set -x && which -a node && node --version || true
	$(ECHO_DONE)


.PHONY: deps/gitignore/corepack
deps/gitignore/corepack:
	:


.PHONY: deps/corepack/npm
deps/corepack/npm:
ifeq (,$(PKG_PACKAGE_MANAGER))
	$(ECHO) "$$($(JQ) '. += {"packageManager": "npm@11"}' package.json)" > package.json
	$(COREPACK) use pnpm@latest-11
endif
	$(COREPACK) npm ci


.PHONY: deps/corepack/npm-init
deps/corepack/npm-init:
ifeq (,$(PKG_PACKAGE_MANAGER))
	$(ECHO) "$$($(JQ) '. += {"packageManager": "npm@11"}' package.json)" > package.json
	$(COREPACK) use pnpm@latest-11
endif
	$(COREPACK) npm install


.PHONY: deps/corepack/pnpm
deps/corepack/pnpm:
ifeq (,$(PKG_PACKAGE_MANAGER))
	$(ECHO) "$$($(JQ) '. += {"packageManager": "pnpm@11"}' package.json)" > package.json
	$(COREPACK) use pnpm@latest-11
endif
	$(COREPACK) pnpm i --frozen-lockfile


.PHONY: deps/corepack/pnpm-init
deps/corepack/pnpm-init:
ifeq (,$(PKG_PACKAGE_MANAGER))
	$(ECHO) "$$($(JQ) '. += {"packageManager": "pnpm@11"}' package.json)" > package.json
	$(COREPACK) use pnpm@latest-11
endif
	$(COREPACK) pnpm i


.PHONY: deps/corepack
deps/corepack:
ifneq (,$(COREPACK_ENABLED))
	if [[ -e package-lock.json ]]; then \
		$(MAKE_DASH_F) deps/corepack/npm; \
	elif [[ "$(PKG_PACKAGE_MANAGER)" = npm* ]]; then \
		$(MAKE_DASH_F) deps/corepack/npm-init; \
	elif [[ -e pnpm-lock.yaml ]]; then \
		$(MAKE_DASH_F) deps/corepack/pnpm; \
	else \
		$(MAKE_DASH_F) deps/corepack/pnpm-init; \
	fi
else
	:
endif


.PHONY: deps/upgrade/corepack
deps/upgrade/corepack:
ifneq (,$(COREPACK_ENABLED))
	$(COREPACK) up
	if [[ -e package-lock.json ]]; then \
		$(COREPACK) npm update; \
	else \
		$(COREPACK) pnpm upgrade; \
	fi
else
	:
endif
# END # tpl.extra/deps.corepack.inc.mk

# BEGIN # tpl.extra/deps.git.inc.mk
export NBSTRIPOUT_VSN ?= >=0.9.0,<0.10

# Recursive, so a SANE_MK_ROOT set after this file still applies.
GIT_ATTRIBUTES_GLOBAL_FILE ?= $(SANE_MK_ROOT)/gitconfig/dot.gitattributes_global
GIT_IGNORE_GLOBAL_FILE ?= $(SANE_MK_ROOT)/gitconfig/dot.gitignore_global

# ------------------------------------------------------------------------------

$(GIT_COMMON_DIR)/info/attributes:
	$(MKDIR) $(dir $@)
	$(LN) -s $(GIT_ATTRIBUTES_GLOBAL_FILE) $@


$(GIT_COMMON_DIR)/info/exclude:
	$(MKDIR) $(dir $@)
	$(LN) -s $(GIT_IGNORE_GLOBAL_FILE) $@


.PHONY: deps/git
deps/git: $(GIT_COMMON_DIR)/info/attributes
deps/git: $(GIT_COMMON_DIR)/info/exclude
deps/git:
	:
# FIXME needs more work
# 	$(GIT) config filter.nbstripout.clean "uvx 'nbstripout$(NBSTRIPOUT_VSN)'"
# 	$(GIT) config filter.nbstripout.smudge "cat"
# 	$(GIT) config filter.nbstripout.required "true"
# 	$(GIT) config diff.ipynb.textconv "uvx 'nbstripout$(NBSTRIPOUT_VSN)' -t"
# END # tpl.extra/deps.git.inc.mk

# BEGIN # tpl.extra/deps.go.inc.mk
# Go: `go.mod` is the source of truth (module graph, `go` and `toolchain` lines).
# Targets do nothing without a go.mod, like deps/uv without uv.lock.

GO_ENABLED = $(wildcard go.mod)
GO_PACKAGES ?= ./...

# NOTE same defaults as `go env GOBIN GOPATH`, computed without spawning a shell
GO_BIN ?= $(or $(GOBIN),$(firstword $(subst :, ,$(or $(GOPATH),$(HOME)/go)))/bin)

# Where `go install` puts tools (applied by misc.path.inc.mk)
PATH_GO ?=
ifneq (,$(GO_ENABLED))
PATH_GO += $(GO_BIN)
endif

# ------------------------------------------------------------------------------

.PHONY: debug/go
debug/go:
	$(ECHO)
	$(ECHO_DO) "Debug Go..."
	$(ECHO) "GO=$(GO)"
	$(ECHO) "GO_BIN=$(GO_BIN)"
	$(ECHO) "GO_PACKAGES=$(GO_PACKAGES)"
	set -x && $(GO) version || true
	set -x && $(GO) env GOTOOLCHAIN GOFLAGS GOPROXY GOPRIVATE GOMODCACHE GOCACHE || true
	$(ECHO_DONE)


.PHONY: deps/go
deps/go:
ifneq (,$(GO_ENABLED))
	$(GO) mod download
endif


.PHONY: deps/upgrade/go
deps/upgrade/go:
ifneq (,$(GO_ENABLED))
	$(GO) get -u $(GO_PACKAGES)
	$(GO) mod tidy
endif
# END # tpl.extra/deps.go.inc.mk

# BEGIN # tpl.extra/deps.mise.inc.mk
# No trust prompt, no interactive questions, tools must match the lock.
# Set before any mise call below, so every mise run from make inherits them.
export MISE_TRUSTED_CONFIG_PATHS := $(CURDIR)
export MISE_YES := 1
export MISE_LOCKED := 1

MISE ?= $(call which,MISE,mise)
$(call make-lazy,MISE)
MISE_ENABLED = $(wildcard mise.toml .mise.toml .tool-versions)

# Bin dirs of the installed tools (applied by misc.path.inc.mk).
# Runs the mise binary, so it must only be expanded at its own step in
# misc.path.inc.mk, after Homebrew and aqua, which may install mise. No
# `ifneq ... $(MISE)` here: that would look mise up before PATH is built.
# Expanded once per make call, `mise bin-paths` is not free (~35ms).
PATH_MISE ?=
ifneq (,$(MISE_ENABLED))
PATH_MISE += $(if $(filter-out MISE_NOT_FOUND,$(MISE)),$(shell $(MISE) bin-paths 2>/dev/null))
endif
$(call make-lazy-once,PATH_MISE)

DEFAULT_FILES_FILTER_OUT += \
	$(filter %mise.lock,$(GIT_LS_ONCE)) \

# ------------------------------------------------------------------------------

.PHONY: debug/mise
debug/mise:
	$(ECHO)
	$(ECHO_DO) "Debug mise..."
	$(ECHO) "MISE=$(MISE)"
	$(ECHO) "PATH_MISE=$(PATH_MISE)"
	set -x && $(MISE) --version || true
	$(ECHO_DONE)


.PHONY: deps/gitignore/mise
deps/gitignore/mise:
	:


.PHONY: deps/mise
deps/mise:
ifneq (,$(MISE_ENABLED))
	$(MISE) install
else
	:
endif


.PHONY: deps/upgrade/mise
deps/upgrade/mise:
ifneq (,$(MISE_ENABLED))
	$(MISE) upgrade
else
	:
endif
# END # tpl.extra/deps.mise.inc.mk

# BEGIN # tpl.extra/deps.uv.inc.mk
UV ?= $(call which,UV,uv)
UVX ?= $(call which,UVX,uvx)
$(foreach VAR,UV UVX,$(call make-lazy,$(VAR)))

DEFAULT_FILES_FILTER_OUT += \
	$(filter %uv.lock,$(GIT_LS_ONCE)) \

# ------------------------------------------------------------------------------

.PHONY: debug/uv
debug/uv:
	$(ECHO)
	$(ECHO_DO) "Debug uv..."
	$(ECHO) "UV=$(UV)"
	set -x && $(UV) --version || true
	$(ECHO_DONE)


.PHONY: deps/gitignore/uv
deps/gitignore/uv:
	:


.PHONY: deps/uv
deps/uv:
ifneq (,$(wildcard uv.lock))
	$(UV) sync --all-packages
else
	:
endif


.PHONY: deps/upgrade/uv
deps/upgrade/uv:
ifneq (,$(wildcard uv.lock))
	$(UV) lock --upgrade
	$(UV) sync --all-packages
else
	:
endif
# END # tpl.extra/deps.uv.inc.mk

# BEGIN # tpl.extra/deps.venv.inc.mk
unexport VIRTUAL_ENV # ignore vscode

# Project venv first, so it wins over the git root venv (applied by misc.path.inc.mk)
PATH_VENV ?=
ifneq (,$(wildcard $(MAKE_PATH)/.venv))
export VIRTUAL_ENV := $(MAKE_PATH)/.venv
PATH_VENV += $(VIRTUAL_ENV)/bin
endif
ifneq (,$(wildcard $(GIT_ROOT)/.venv))
PATH_VENV += $(GIT_ROOT)/.venv/bin
endif
# END # tpl.extra/deps.venv.inc.mk


# BEGIN # misc.path.inc.mk
PATH_AQUA ?=
PATH_BREW ?=
PATH_COREPACK ?=
PATH_GO ?=
PATH_MISE ?=
PATH_VENV ?=

# Highest priority first
PATH_LOCAL = \
	$(PATH_COREPACK) \
	$(PATH_VENV) \
	$(PATH_GO) \

# Keep the first occurrence of each word, in order
define path-dedupe
$(if $(1),$(firstword $(1)) $(call path-dedupe,$(filter-out $(firstword $(1)),$(1))))
endef

# Move the words of $(1) to the front of PATH
path-prepend = $(subst $(space),:,$(strip $(call path-dedupe,$(1)) $(filter-out $(1),$(subst :, ,$(PATH)))))

# Built in steps, lowest priority first, exporting after each one: a step can
# run what the earlier ones provide (brew may install aqua, aqua may install
# mise, mise may install the language tools).
export PATH := $(subst $(space),:,$(strip $(call path-dedupe,$(subst :, ,$(PATH)))))
export PATH := $(call path-prepend,$(PATH_BREW))
export PATH := $(call path-prepend,$(PATH_AQUA))
export PATH := $(call path-prepend,$(PATH_MISE))
export PATH := $(call path-prepend,$(PATH_LOCAL))

# Untrusted mise config: tool paths come out empty, so warn once.
MISE_TRUST_CHECKED ?=
ifdef MISE
ifneq (MISE_NOT_FOUND,$(MISE))
ifneq (,$(MISE_ENABLED))
ifeq (,$(MISE_TRUST_CHECKED))
export MISE_TRUST_CHECKED := 1 # make parses this file again in sub-makes
ifeq (,$(shell $(MISE) trust --show 2>/dev/null | grep ': trusted$$'))
$(warning mise config is not trusted: run `mise trust` once in this clone)
endif
endif
endif
endif
endif
# END # misc.path.inc.mk


# BEGIN # tpl.extra/deps.vscode.inc.mk
CODE ?= $(call which,CODE,code)
$(call make-lazy,CODE)

ifeq (CODE_NOT_FOUND,$(CODE))
# ignore if no vscode installed
VSCODE_EXTENSIONS_JSON =
else
VSCODE_EXTENSIONS_JSON = $(wildcard $(GIT_ROOT)/.vscode/extensions.json)
endif

VSCODE_EXTENSIONS_INSTALL = $(shell \
	$(COMM) -23 \
	<($(CAT) "$(VSCODE_EXTENSIONS_JSON)" \
		| $(STRIP_JSON_COMMENTS) \
		| $(JQ) -r -e ".recommendations[]" \
		| $(TR) "[:upper:]" "[:lower:]" \
		| $(SORT) -u) \
	<("$(CODE)" --list-extensions \
		| $(TR) "[:upper:]" "[:lower:]" \
		| $(SORT) -u))

# ------------------------------------------------------------------------------

.PHONY: debug/vscode
debug/vscode:
	$(ECHO)
	$(ECHO_DO) "Debug Visual Studio Code..."
	$(ECHO) "CODE=$(CODE)"
	set -x && "$(CODE)" --version || true
	set -x && "$(CODE)" --list-extensions --show-versions || true
	$(ECHO_DONE)


.PHONY: deps/gitignore/vscode
deps/gitignore/vscode:
	:


.PHONY: deps/vscode
deps/vscode:
ifneq (,$(VSCODE_EXTENSIONS_JSON))
ifeq (,$(CI))
	for EXTENSION in $(VSCODE_EXTENSIONS_INSTALL); do \
		$(ECHO_INFO) "Installing vscode extension $${EXTENSION} ..."; \
		"$(CODE)" --install-extension $${EXTENSION} >/dev/null; \
	done
	"$(CODE)" --update-extensions
else
	for EXTENSION in $(VSCODE_EXTENSIONS_INSTALL); do \
		$(ECHO_SKIP) "Installing vscode extension $${EXTENSION} ..."; \
	done
endif
else
	:
endif
# END # tpl.extra/deps.vscode.inc.mk


# BEGIN # tpl.extra/build.go.inc.mk
# Builds every main package under ./cmd (or the root package) into bin/.
GO_BUILD_PACKAGES ?= $(if $(wildcard cmd),./cmd/...,.)
GO_BUILD_OUT ?= bin/

GO_BUILD_FLAGS += \
	-trimpath \

# Static binaries by default. Tests keep cgo on: -race needs it.
GO_BUILD_CGO ?= 0

# ------------------------------------------------------------------------------

.PHONY: debug/go/build
debug/go/build:
	$(ECHO)
	$(ECHO_DO) "Debug go build..."
	$(ECHO) "GO_BUILD_CGO=$(GO_BUILD_CGO)"
	$(ECHO) "GO_BUILD_FLAGS=$(GO_BUILD_FLAGS)"
	$(ECHO) "GO_BUILD_OUT=$(GO_BUILD_OUT)"
	$(ECHO) "GO_BUILD_PACKAGES=$(GO_BUILD_PACKAGES)"
	$(ECHO_DONE)


.PHONY: build/go
build/go:
ifneq (,$(GO_ENABLED))
	$(MKDIR) $(GO_BUILD_OUT)
	CGO_ENABLED=$(GO_BUILD_CGO) $(GO) build $(GO_BUILD_FLAGS) -o $(GO_BUILD_OUT) $(GO_BUILD_PACKAGES)
endif
# END # tpl.extra/build.go.inc.mk


# BEGIN # tpl.extra/check.actionlint.inc.mk
ACTIONLINT ?= $(call which,ACTIONLINT,actionlint)
$(call make-lazy,ACTIONLINT)

# https://github.com/rhysd/actionlint/blob/main/docs/usage.md#ignore-some-errors
# Allow constant expressions
ACTIONLINT_FLAGS += \
	-ignore 'constant expression ".*" in condition\. remove the if: section' \

ACTIONLINT_FILES += \
	$(ACTIONLINT_FILES_EXT) \

ACTIONLINT_FILES_EXT = $(filter .github/workflows/%.yml,$(GIT_LS_ONCE))

ACTIONLINT_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: debug/actionlint
debug/actionlint:
	$(ECHO)
	$(ECHO_DO) "Debug Actionlint..."
	$(ECHO) "ACTIONLINT=$(ACTIONLINT)"
	$(ECHO) "ACTIONLINT_FILES=$(ACTIONLINT_FILES)"
	$(ECHO) "ACTIONLINT_FILES_EXT=$(ACTIONLINT_FILES_EXT)"
	$(ECHO) "ACTIONLINT_FILES_FILTER_OUT=$(ACTIONLINT_FILES_FILTER_OUT)"
	$(ECHO) "ACTIONLINT_FLAGS=$(ACTIONLINT_FLAGS)"
	set -x && $(ACTIONLINT) --version || true
	$(ECHO_DONE)


.PHONY: check/actionlint
check/actionlint:
	ACTIONLINT_FILES_TMP=($(sort $(filter-out $(ACTIONLINT_FILES_FILTER_OUT), $(ACTIONLINT_FILES)))); \
	[[ "$${#ACTIONLINT_FILES_TMP[@]}" = "0" ]] || { \
		[[ "$(MAKE_PATH)" != "$(GIT_ROOT)" ]] || { \
			[[ -e .github/actionlint.yaml ]] || $(MAKE_DASH_F) .github/actionlint.yaml; \
			[[ -e .shellcheckrc ]] || $(MAKE_DASH_F) .shellcheckrc; \
		}; \
		$(ACTIONLINT) $(ACTIONLINT_FLAGS) $${ACTIONLINT_FILES_TMP[@]}; \
	}


.PHONY: check/actionlint/%
check/actionlint/%:
	[[ "$(MAKE_PATH)" != "$(GIT_ROOT)" ]] || { \
		[[ -e .github/actionlint.yaml ]] || $(MAKE_DASH_F) .github/actionlint.yaml; \
		[[ -e .shellcheckrc ]] || $(MAKE_DASH_F) .shellcheckrc; \
	}; \
	$(ACTIONLINT) $(ACTIONLINT_FLAGS) $*
# END # tpl.extra/check.actionlint.inc.mk

# BEGIN # tpl.extra/check.editorconfig-checker.inc.mk
# NOTE the PyPI package ships the same binary, as `ec`. It can lag behind brew.
EDITORCONFIG_CHECKER_VSN ?= >=3,<5
EDITORCONFIG_CHECKER ?= $(call which,EDITORCONFIG_CHECKER,editorconfig-checker,\
	$(UVX) --from "editorconfig-checker$(EDITORCONFIG_CHECKER_VSN)" ec)
$(call make-lazy-once,EDITORCONFIG_CHECKER)

# NOTE add more patterns with |
EDITORCONFIG_CHECKER_EXCLUDE ?= ^$$

EDITORCONFIG_CHECKER_FLAGS += \
	-no-color \

EDITORCONFIG_CHECKER_FILES += \
	$(EDITORCONFIG_CHECKER_FILES_EXT) \

EDITORCONFIG_CHECKER_FILES_EXT = $(GIT_LS_ONCE)

EDITORCONFIG_CHECKER_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: debug/editorconfig-checker
debug/editorconfig-checker:
	$(ECHO)
	$(ECHO_DO) "Debug EditorConfig Checker..."
	$(ECHO) "EDITORCONFIG_CHECKER=$(EDITORCONFIG_CHECKER)"
	$(ECHO) "EDITORCONFIG_CHECKER_EXCLUDE=$(EDITORCONFIG_CHECKER_EXCLUDE)"
	$(ECHO) "EDITORCONFIG_CHECKER_FILES=$(EDITORCONFIG_CHECKER_FILES)"
	$(ECHO) "EDITORCONFIG_CHECKER_FILES_EXT=$(EDITORCONFIG_CHECKER_FILES_EXT)"
	$(ECHO) "EDITORCONFIG_CHECKER_FILES_FILTER_OUT=$(EDITORCONFIG_CHECKER_FILES_FILTER_OUT)"
	$(ECHO) "EDITORCONFIG_CHECKER_FLAGS=$(EDITORCONFIG_CHECKER_FLAGS)"
	set -x && $(EDITORCONFIG_CHECKER) --version || true
	$(ECHO_DONE)


.PHONY: check/editorconfig-checker
check/editorconfig-checker:
	EDITORCONFIG_CHECKER_FILES_TMP=( \
		$(sort $(filter-out $(EDITORCONFIG_CHECKER_FILES_FILTER_OUT), $(EDITORCONFIG_CHECKER_FILES)))); \
	[[ "$${#EDITORCONFIG_CHECKER_FILES_TMP[@]}" = "0" ]] || { \
		$(EDITORCONFIG_CHECKER) -exclude "$(EDITORCONFIG_CHECKER_EXCLUDE)" $(EDITORCONFIG_CHECKER_FLAGS) \
			$${EDITORCONFIG_CHECKER_FILES_TMP[@]} 2>&1 \
				| { $(GREP) -v -e "^0 errors found" || true; }; \
	}


.PHONY: check/editorconfig-checker/%
check/editorconfig-checker/%:
	$(EDITORCONFIG_CHECKER) -exclude "$(EDITORCONFIG_CHECKER_EXCLUDE)" $(EDITORCONFIG_CHECKER_FLAGS) \
		$* 2>&1 \
		| { $(GREP) -v -e "^0 errors found" || true; }
# END # tpl.extra/check.editorconfig-checker.inc.mk

# BEGIN # tpl.extra/check.go.inc.mk
# Checks that only need the `go` command. Linting is in check.golangci-lint,
# vulnerabilities in check.govulncheck.

# Paths whose generated output must be committed and up to date.
GO_GENERATE_PATHS ?= .

# ------------------------------------------------------------------------------

.PHONY: check/go/vet
check/go/vet:
ifneq (,$(GO_ENABLED))
	$(GO) vet $(GO_PACKAGES)
endif


.PHONY: check/go/tidy
check/go/tidy:
ifneq (,$(GO_ENABLED))
	$(GO) mod tidy -diff
endif


# Fails when `go generate` changes the tracked or untracked files under
# GO_GENERATE_PATHS. It compares before and after, so a dirty tree is fine.
.PHONY: check/go/generate
check/go/generate:
ifneq (,$(GO_ENABLED))
	$(GIT) grep -q "^//go:generate" -- "*.go" || exit 0; \
	STATE() { $(GIT) status --porcelain=v2 -- $(GO_GENERATE_PATHS); $(GIT) diff -- $(GO_GENERATE_PATHS); }; \
	BEFORE="$$(STATE)"; \
	$(GO) generate $(GO_PACKAGES); \
	AFTER="$$(STATE)"; \
	[[ "$${BEFORE}" = "$${AFTER}" ]] || { \
		$(ECHO_ERR) "go generate changed $(GO_GENERATE_PATHS). Commit the result."; \
		exit 1; \
	}
endif
# END # tpl.extra/check.go.inc.mk

# BEGIN # tpl.extra/check.golangci-lint.inc.mk
GOLANGCI_LINT_VSN ?= v2.15.0
GOLANGCI_LINT ?= $(call which,GOLANGCI_LINT,golangci-lint,\
	$(GO) run github.com/golangci/golangci-lint/v2/cmd/golangci-lint@$(GOLANGCI_LINT_VSN))
$(call make-lazy-once,GOLANGCI_LINT)

GOLANGCI_LINT_FLAGS += \

ifeq ($(MAKE_PATH),$(GIT_ROOT))
ifneq (,$(GO_ENABLED))
ifeq (,$(wildcard .golangci.yml .golangci.yaml .golangci.toml .golangci.json))
SANE_DEPS_FILES += .golangci.yml
endif
endif
endif

# ------------------------------------------------------------------------------

.PHONY: debug/golangci-lint
debug/golangci-lint:
	$(ECHO)
	$(ECHO_DO) "Debug golangci-lint..."
	$(ECHO) "GOLANGCI_LINT=$(GOLANGCI_LINT)"
	$(ECHO) "GOLANGCI_LINT_FLAGS=$(GOLANGCI_LINT_FLAGS)"
	set -x && $(GOLANGCI_LINT) --version || true
	$(ECHO_DONE)


# Formatters (gofmt, goimports) run here too, when `formatters:` is set in .golangci.yml.
.PHONY: check/golangci-lint
check/golangci-lint:
ifneq (,$(GO_ENABLED))
	$(GOLANGCI_LINT) run $(GOLANGCI_LINT_FLAGS) $(GO_PACKAGES)
endif
# END # tpl.extra/check.golangci-lint.inc.mk

# BEGIN # tpl.extra/check.govulncheck.inc.mk
GOVULNCHECK_VSN ?= v1.10.0
GOVULNCHECK ?= $(call which,GOVULNCHECK,govulncheck,$(GO) run golang.org/x/vuln/cmd/govulncheck@$(GOVULNCHECK_VSN))
$(call make-lazy-once,GOVULNCHECK)

GOVULNCHECK_FLAGS += \

# ------------------------------------------------------------------------------

.PHONY: debug/govulncheck
debug/govulncheck:
	$(ECHO)
	$(ECHO_DO) "Debug govulncheck..."
	$(ECHO) "GOVULNCHECK=$(GOVULNCHECK)"
	$(ECHO) "GOVULNCHECK_FLAGS=$(GOVULNCHECK_FLAGS)"
	set -x && $(GOVULNCHECK) -version || true
	$(ECHO_DONE)


# Known vulnerabilities in the code this module calls.
.PHONY: check/govulncheck
check/govulncheck:
ifneq (,$(GO_ENABLED))
	$(GOVULNCHECK) $(GOVULNCHECK_FLAGS) $(GO_PACKAGES)
endif
# END # tpl.extra/check.govulncheck.inc.mk

# BEGIN # tpl.extra/check.markdownlint.inc.mk
MARKDOWNLINT ?= $(call which,MARKDOWNLINT,markdownlint)
$(call make-lazy,MARKDOWNLINT)

MARKDOWNLINT_FLAGS_IGNORE = \
	--ignore node_modules \

MARKDOWNLINT_FLAGS += \

MARKDOWNLINT_FILES += \
	$(MARKDOWNLINT_FILES_EXT) \
	$(MARKDOWNLINT_FILES_SHEBANG) \

MARKDOWNLINT_FILES_EXT = $(filter %.md,$(GIT_LS_ONCE))

MARKDOWNLINT_ENABLED = $(filter-out $(MARKDOWNLINT_FILES_FILTER_OUT), $(MARKDOWNLINT_FILES_EXT))

MARKDOWNLINT_FILES_SHEBANG = \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | \
		while read -r FILE; do \
		[[ ! -L "$${FILE}" ]] || continue; \
		[[ -f "$${FILE}" ]] || continue; \
		$(HEAD) -n1 "$${FILE}" | $(GREP) -q -e "^<!-- -\\*- mode: markdown -\\*- -->$$" || continue; \
		$(ECHO) "$${FILE}"; \
	done)

MARKDOWNLINT_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

ifeq ($(MAKE_PATH),$(GIT_ROOT))
ifneq (,$(MARKDOWNLINT_ENABLED))
ifeq (,$(wildcard .markdownlint.json .markdownlint.jsonc .markdownlint.yaml .markdownlint.yml .markdownlintrc))
SANE_DEPS_FILES += .markdownlint.jsonc
endif
endif
endif

MARKDOWNLINT_WARN_HINT = \
	$(ECHO_INFO) "markdownlint: warning-level violations do not fail this check."; \
	$(ECHO_INDENT) "Fix easy warnings when you can; ignore complicated ones (no markdownlint-disable)."

# ------------------------------------------------------------------------------

.PHONY: debug/markdownlint
debug/markdownlint:
	$(ECHO)
	$(ECHO_DO) "Debug Markdownlint..."
	$(ECHO) "MARKDOWNLINT=$(MARKDOWNLINT)"
	$(ECHO) "MARKDOWNLINT_FILES=$(MARKDOWNLINT_FILES)"
	$(ECHO) "MARKDOWNLINT_FILES_EXT=$(MARKDOWNLINT_FILES_EXT)"
	$(ECHO) "MARKDOWNLINT_FILES_FILTER_OUT=$(MARKDOWNLINT_FILES_FILTER_OUT)"
	$(ECHO) "MARKDOWNLINT_FILES_SHEBANG=$(MARKDOWNLINT_FILES_SHEBANG)"
	$(ECHO) "MARKDOWNLINT_FLAGS=$(MARKDOWNLINT_FLAGS)"
	$(ECHO) "MARKDOWNLINT_FLAGS_IGNORE=$(MARKDOWNLINT_FLAGS_IGNORE)"
	set -x && $(MARKDOWNLINT) --version || true
	$(ECHO_DONE)


.PHONY: check/markdownlint
check/markdownlint:
	MARKDOWNLINT_FILES_TMP=($(sort $(filter-out $(MARKDOWNLINT_FILES_FILTER_OUT), $(MARKDOWNLINT_FILES)))); \
	[[ "$${#MARKDOWNLINT_FILES_TMP[@]}" = "0" ]] || { \
		[[ "$(MAKE_PATH)" != "$(GIT_ROOT)" ]] || { \
			[[ -e .markdownlint.json ]] \
				|| [[ -e .markdownlint.jsonc ]] \
				|| [[ -e .markdownlint.yaml ]] \
				|| [[ -e .markdownlint.yml ]] \
				|| [[ -e .markdownlintrc ]] \
				|| $(MAKE_DASH_F) .markdownlint.jsonc; \
		}; \
		$(MARKDOWNLINT_WARN_HINT); \
		$(MARKDOWNLINT) $(MARKDOWNLINT_FLAGS_IGNORE) $(MARKDOWNLINT_FLAGS) $${MARKDOWNLINT_FILES_TMP[@]} || { \
			$(MARKDOWNLINT) $(MARKDOWNLINT_FLAGS_IGNORE) $(MARKDOWNLINT_FLAGS) --fix $${MARKDOWNLINT_FILES_TMP[@]}; \
			exit 1; \
		}; \
	}


.PHONY: check/markdownlint/%
check/markdownlint/%:
	[[ "$(MAKE_PATH)" != "$(GIT_ROOT)" ]] || { \
		[[ -e .markdownlint.json ]] \
			|| [[ -e .markdownlint.jsonc ]] \
			|| [[ -e .markdownlint.yaml ]] \
			|| [[ -e .markdownlint.yml ]] \
			|| [[ -e .markdownlintrc ]] \
			|| $(MAKE_DASH_F) .markdownlint.jsonc; \
	}; \
	$(MARKDOWNLINT_WARN_HINT); \
	$(MARKDOWNLINT) $(MARKDOWNLINT_FLAGS_IGNORE) $(MARKDOWNLINT_FLAGS) $* || { \
		$(MARKDOWNLINT) $(MARKDOWNLINT_FLAGS_IGNORE) $(MARKDOWNLINT_FLAGS) --fix $*; \
		exit 1; \
	}
# END # tpl.extra/check.markdownlint.inc.mk

# BEGIN # tpl.extra/check.ruff.inc.mk
RUFF_VSN ?= >=0.15.0,<0.16
RUFF ?= $(call which,RUFF,ruff,$(UVX) "ruff$(RUFF_VSN)")
$(call make-lazy-once,RUFF)

RUFF_FLAGS += \

RUFF_FLAGS_WITH_OUTPUT_FORMAT = $(RUFF_FLAGS)
ifneq (,$(CI))
RUFF_FLAGS_WITH_OUTPUT_FORMAT += --output-format github
endif

RUFF_FILES += \
	$(RUFF_FILES_EXT) \
	$(RUFF_FILES_SHEBANG) \

RUFF_FILES_EXT = $(PYTHON_FILES_EXT)

RUFF_ENABLED = $(filter-out $(RUFF_FILES_FILTER_OUT), $(RUFF_FILES_EXT))


RUFF_FILES_SHEBANG = $(PYTHON_FILES_SHEBANG)

RUFF_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

ifeq ($(MAKE_PATH),$(GIT_ROOT))
ifneq (,$(RUFF_ENABLED))
ifeq (,$(wildcard .ruff.toml ruff.toml))
SANE_DEPS_FILES += .ruff.toml
endif
endif
endif

# ------------------------------------------------------------------------------

.PHONY: debug/ruff
debug/ruff:
	$(ECHO)
	$(ECHO_DO) "Debug Ruff..."
	$(ECHO) "RUFF=$(RUFF)"
	$(ECHO) "RUFF_FILES=$(RUFF_FILES)"
	$(ECHO) "RUFF_FILES_EXT=$(RUFF_FILES_EXT)"
	$(ECHO) "RUFF_FILES_FILTER_OUT=$(RUFF_FILES_FILTER_OUT)"
	$(ECHO) "RUFF_FILES_SHEBANG=$(RUFF_FILES_SHEBANG)"
	$(ECHO) "RUFF_FLAGS=$(RUFF_FLAGS)"
	set -x && $(RUFF) --version || true
	$(ECHO_DONE)


.PHONY: check/ruff
check/ruff:
	RUFF_FILES_TMP=($(sort $(filter-out $(RUFF_FILES_FILTER_OUT), $(RUFF_FILES)))); \
	[[ "$${#RUFF_FILES_TMP[@]}" = "0" ]] || { \
		$(RUFF) check --diff $(RUFF_FLAGS) $${RUFF_FILES_TMP[@]} || { \
			[[ -z "$${GITHUB_ACTIONS:-}" ]] || \
				$(RUFF) check $(RUFF_FLAGS_WITH_OUTPUT_FORMAT) $${RUFF_FILES_TMP[@]} || true; \
			$(RUFF) check --fix-only $(RUFF_FLAGS) $${RUFF_FILES_TMP[@]} 2>/dev/null; \
			exit 1; \
		}; \
		$(RUFF) format --diff $(RUFF_FLAGS) $${RUFF_FILES_TMP[@]} || { \
			$(RUFF) format $(RUFF_FLAGS_WITH_OUTPUT_FORMAT) $${RUFF_FILES_TMP[@]} 2>/dev/null; \
			exit 1; \
		}; \
	}


.PHONY: check/ruff/%
check/ruff/%:
	$(RUFF) check --diff $(RUFF_FLAGS) $* || { \
		[[ -z "$${GITHUB_ACTIONS:-}" ]] || \
			$(RUFF) check $(RUFF_FLAGS_WITH_OUTPUT_FORMAT) $* || true; \
		$(RUFF) check --fix-only $(RUFF_FLAGS) $* 2>/dev/null; \
		exit 1; \
	}; \
	$(RUFF) format --diff $(RUFF_FLAGS) $* || { \
		$(RUFF) format $(RUFF_FLAGS_WITH_OUTPUT_FORMAT) $* 2>/dev/null; \
		exit 1; \
	}
# END # tpl.extra/check.ruff.inc.mk

# BEGIN # tpl.extra/check.shellcheck.inc.mk
SHELLCHECK ?= $(call which,SHELLCHECK,shellcheck)
$(call make-lazy,SHELLCHECK)

SHELLCHECK_FLAGS += \

SHELLCHECK_FILES += \
	$(SHELLCHECK_FILES_EXT) \
	$(SHELLCHECK_FILES_SHEBANG) \

SHELLCHECK_FILES_EXT = $(filter %.sh,$(GIT_LS_ONCE))

SHELLCHECK_ENABLED = $(filter-out $(SHELLCHECK_FILES_FILTER_OUT), $(SHELLCHECK_FILES_EXT))

SHELLCHECK_FILES_SHEBANG = \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | \
		while read -r FILE; do \
		[[ ! -L "$${FILE}" ]] || continue; \
		[[ -f "$${FILE}" ]] || continue; \
		[[ -x "$${FILE}" ]] || continue; \
		$(HEAD) -n1 "$${FILE}" | $(GREP) "^$(hash)!/" | $(GREP) -q -e "\b\(bash\|sh\)\b" || continue; \
		$(ECHO) "$${FILE}"; \
	done)

SHELLCHECK_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

ifeq ($(MAKE_PATH),$(GIT_ROOT))
ifneq (,$(SHELLCHECK_ENABLED))
ifeq (,$(wildcard .shellcheckrc shellcheckrc))
SANE_DEPS_FILES += .shellcheckrc
endif
endif
endif

# ------------------------------------------------------------------------------

.PHONY: debug/shellcheck
debug/shellcheck:
	$(ECHO)
	$(ECHO_DO) "Debug ShellCheck..."
	$(ECHO) "SHELLCHECK=$(SHELLCHECK)"
	$(ECHO) "SHELLCHECK_FILES=$(SHELLCHECK_FILES)"
	$(ECHO) "SHELLCHECK_FILES_EXT=$(SHELLCHECK_FILES_EXT)"
	$(ECHO) "SHELLCHECK_FILES_FILTER_OUT=$(SHELLCHECK_FILES_FILTER_OUT)"
	$(ECHO) "SHELLCHECK_FILES_SHEBANG=$(SHELLCHECK_FILES_SHEBANG)"
	$(ECHO) "SHELLCHECK_FLAGS=$(SHELLCHECK_FLAGS)"
	set -x && $(SHELLCHECK) --version || true
	$(ECHO_DONE)


.PHONY: check/shellcheck
check/shellcheck:
	SHELLCHECK_FILES_TMP=($(sort $(filter-out $(SHELLCHECK_FILES_FILTER_OUT), $(SHELLCHECK_FILES)))); \
	[[ "$${#SHELLCHECK_FILES_TMP[@]}" = "0" ]] || { \
		[[ "$(MAKE_PATH)" != "$(GIT_ROOT)" ]] || { \
			[[ -e .shellcheckrc ]] \
				|| [[ -e shellcheckrc ]] \
				|| $(MAKE_DASH_F) .shellcheckrc; \
		}; \
		$(SHELLCHECK) $(SHELLCHECK_FLAGS) $${SHELLCHECK_FILES_TMP[@]}; \
	}


.PHONY: check/shellcheck/%
check/shellcheck/%:
	[[ "$(MAKE_PATH)" != "$(GIT_ROOT)" ]] || { \
		[[ -e .shellcheckrc ]] \
			|| [[ -e shellcheckrc ]] \
			|| $(MAKE_DASH_F) .shellcheckrc; \
	}; \
	$(SHELLCHECK) $(SHELLCHECK_FLAGS) $*
# END # tpl.extra/check.shellcheck.inc.mk

# BEGIN # tpl.extra/check.shfmt.inc.mk
SHFMT ?= $(call which,SHFMT,shfmt)
$(call make-lazy,SHFMT)

SHFMT_FLAGS += \
	--indent 4 \
	--binary-next-line \
	--case-indent \

SHFMT_FILES += \
	$(SHFMT_FILES_EXT) \
	$(SHFMT_FILES_SHEBANG) \

SHFMT_FILES_EXT = $(filter %.sh,$(GIT_LS_ONCE))

SHFMT_FILES_SHEBANG = $(SHELLCHECK_FILES_SHEBANG)

SHFMT_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: debug/shfmt
debug/shfmt:
	$(ECHO)
	$(ECHO_DO) "Debug SHFMT..."
	$(ECHO) "SHFMT=$(SHFMT)"
	$(ECHO) "SHFMT_FILES=$(SHFMT_FILES)"
	$(ECHO) "SHFMT_FILES_EXT=$(SHFMT_FILES_EXT)"
	$(ECHO) "SHFMT_FILES_FILTER_OUT=$(SHFMT_FILES_FILTER_OUT)"
	$(ECHO) "SHFMT_FILES_SHEBANG=$(SHFMT_FILES_SHEBANG)"
	$(ECHO) "SHFMT_FLAGS=$(SHFMT_FLAGS)"
	set -x && $(SHFMT) --version || true
	$(ECHO_DONE)


.PHONY: check/shfmt
check/shfmt:
	SHFMT_FILES_TMP=($(sort $(filter-out $(SHFMT_FILES_FILTER_OUT), $(SHFMT_FILES)))); \
	[[ "$${#SHFMT_FILES_TMP[@]}" = "0" ]] || { \
		$(SHFMT) --diff $(SHFMT_FLAGS) $${SHFMT_FILES_TMP[@]} || { \
			$(SHFMT) --write $(SHFMT_FLAGS) $${SHFMT_FILES_TMP[@]}; \
			exit 1; \
		}; \
	}


.PHONY: check/shfmt/%
check/shfmt/%:
	$(SHFMT) --diff $(SHFMT_FLAGS) $* || { \
		$(SHFMT) --write $(SHFMT_FLAGS) $*; \
		exit 1; \
	}
# END # tpl.extra/check.shfmt.inc.mk

# BEGIN # tpl.extra/check.trufflehog.inc.mk
TRUFFLEHOG ?= $(call which,TRUFFLEHOG,trufflehog)
$(call make-lazy,TRUFFLEHOG)

# NOTE add more patterns with ,
TRUFFLEHOG_EXCLUDE_GLOBS +=

TRUFFLEHOG_EXCLUDE_GLOBS_CSV = $(subst $(space),$(,),$(strip $(TRUFFLEHOG_EXCLUDE_GLOBS)))

TRUFFLEHOG_FLAGS += \

# NOTE --github-actions will not print secrets in plain text
ifneq (,$(CI))
TRUFFLEHOG_FLAGS += --github-actions
endif

# ------------------------------------------------------------------------------

.PHONY: debug/trufflehog
debug/trufflehog:
	$(ECHO)
	$(ECHO_DO) "Debug TruffleHog..."
	$(ECHO) "TRUFFLEHOG=$(TRUFFLEHOG)"
	$(ECHO) "TRUFFLEHOG_EXCLUDE_GLOBS=$(TRUFFLEHOG_EXCLUDE_GLOBS)"
	$(ECHO) "TRUFFLEHOG_FLAGS=$(TRUFFLEHOG_FLAGS)"
	set -x && $(TRUFFLEHOG) --version || true
	$(ECHO_DONE)


# NOTE we are using the JSON output and removing the Raw and RawV2 fields
# because there is no other way to get an output without the raw fields,
# an output that signals
.PHONY: check/trufflehog
check/trufflehog:
	$(TRUFFLEHOG) git \
		--fail \
		--no-update \
		--no-verification \
		--branch HEAD \
		--exclude-globs "$(TRUFFLEHOG_EXCLUDE_GLOBS_CSV)" \
		$(TRUFFLEHOG_FLAGS) \
		file://$(GIT_ROOT)


.PHONY: check/trufflehog/%
check/trufflehog/%:
	$(TRUFFLEHOG) filesystem \
		--fail \
		--no-update \
		--no-verification \
		$(TRUFFLEHOG_FLAGS) \
		$*
# END # tpl.extra/check.trufflehog.inc.mk

# BEGIN # tpl.extra/check.ty.inc.mk
# TODO switch to uv check
# uv check --quiet --preview-features=check-command --ty-version=0.0.49

TY_VSN ?= >=0.0.35,<0.1.0
TY ?= $(call which,TY,ty,$(UVX) "ty$(TY_VSN)")
$(call make-lazy-once,TY)

TY_FLAGS += \

TY_FILES += \
	$(TY_FILES_EXT) \
	$(TY_FILES_SHEBANG) \

TY_FILES_EXT = $(PYTHON_FILES_EXT)


TY_FILES_SHEBANG = $(PYTHON_FILES_SHEBANG)

TY_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: debug/ty
debug/ty:
	$(ECHO)
	$(ECHO_DO) "Debug ty..."
	$(ECHO) "TY=$(TY)"
	$(ECHO) "TY_FILES=$(TY_FILES)"
	$(ECHO) "TY_FILES_EXT=$(TY_FILES_EXT)"
	$(ECHO) "TY_FILES_FILTER_OUT=$(TY_FILES_FILTER_OUT)"
	$(ECHO) "TY_FILES_SHEBANG=$(TY_FILES_SHEBANG)"
	$(ECHO) "TY_FLAGS=$(TY_FLAGS)"
	set -x && $(TY) --version || true
	$(ECHO_DONE)


.PHONY: check/ty
check/ty:
ifneq (,$(wildcard pyproject.toml))
	TY_FILES_TMP=($(sort $(filter-out $(TY_FILES_FILTER_OUT), $(TY_FILES)))); \
	[[ "$${#TY_FILES_TMP[@]}" = "0" ]] || { \
		$(TY) check $(TY_FLAGS) $${TY_FILES_TMP[@]} || { \
			[[ -z "$${GITHUB_ACTIONS:-}" ]] || \
				$(TY) check --output-format github $(TY_FLAGS) $${TY_FILES_TMP[@]} || true; \
			exit 1; \
		}; \
	}
else
	:
endif


.PHONY: check/ty/%
check/ty/%:
ifneq (,$(wildcard pyproject.toml))
	$(TY) check $(TY_FLAGS) $* || { \
		[[ -z "$${GITHUB_ACTIONS:-}" ]] || \
			$(TY) check --output-format github $(TY_FLAGS) $* || true; \
		exit 1; \
	}
else
	:
endif
# END # tpl.extra/check.ty.inc.mk

# BEGIN # tpl.extra/check.yamllint.inc.mk
YAMLLINT ?= $(call which,YAMLLINT,yamllint)
$(call make-lazy,YAMLLINT)

YAMLLINT_FLAGS += \
	--format parsable \

YAMLLINT_FILES += \
	$(YAMLLINT_FILES_EXT) \
	$(YAMLLINT_FILES_SHEBANG) \

YAMLLINT_FILES_EXT = $(filter %.yaml %.yml,$(GIT_LS_ONCE))

YAMLLINT_ENABLED = $(filter-out $(YAMLLINT_FILES_FILTER_OUT), $(YAMLLINT_FILES_EXT))

YAMLLINT_FILES_SHEBANG = \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | \
		while read -r FILE; do \
		[[ ! -L "$${FILE}" ]] || continue; \
		[[ -f "$${FILE}" ]] || continue; \
		$(HEAD) -n1 "$${FILE}" | $(GREP) -q -e "^$(hash) -\\*- mode: yaml -\\*-$$" || continue; \
		$(ECHO) "$${FILE}"; \
	done)

YAMLLINT_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

ifeq ($(MAKE_PATH),$(GIT_ROOT))
ifneq (,$(YAMLLINT_ENABLED))
ifeq (,$(wildcard .yamllint .yamllint.yaml .yamllint.yml))
SANE_DEPS_FILES += .yamllint
endif
endif
endif

# ------------------------------------------------------------------------------

.PHONY: debug/yamllint
debug/yamllint:
	$(ECHO)
	$(ECHO_DO) "Debug Yamllint..."
	$(ECHO) "YAMLLINT=$(YAMLLINT)"
	$(ECHO) "YAMLLINT_FILES=$(YAMLLINT_FILES)"
	$(ECHO) "YAMLLINT_FILES_EXT=$(YAMLLINT_FILES_EXT)"
	$(ECHO) "YAMLLINT_FILES_FILTER_OUT=$(YAMLLINT_FILES_FILTER_OUT)"
	$(ECHO) "YAMLLINT_FILES_SHEBANG=$(YAMLLINT_FILES_SHEBANG)"
	$(ECHO) "YAMLLINT_FLAGS=$(YAMLLINT_FLAGS)"
	set -x && $(YAMLLINT) --version || true
	$(ECHO_DONE)


#	NOTE FileNotFoundError: [Errno 2] No such file or directory: '.gitignore'
.PHONY: check/yamllint
check/yamllint:
	YAMLLINT_FILES_TMP=($(sort $(filter-out $(YAMLLINT_FILES_FILTER_OUT), $(YAMLLINT_FILES)))); \
	[[ "$${#YAMLLINT_FILES_TMP[@]}" = "0" ]] || { \
		[[ "$(MAKE_PATH)" != "$(GIT_ROOT)" ]] \
			|| [[ -e .yamllint ]] \
			|| [[ -e .yamllint.yaml ]] \
			|| [[ -e .yamllint.yml ]] \
			|| $(MAKE_DASH_F) .yamllint; \
		[[ -e .gitignore ]] || $(TOUCH) .gitignore; \
		$(YAMLLINT) $(YAMLLINT_FLAGS) $${YAMLLINT_FILES_TMP[@]}; \
	}


.PHONY: check/yamllint/%
check/yamllint/%:
	[[ "$(MAKE_PATH)" != "$(GIT_ROOT)" ]] \
		|| [[ -e .yamllint ]] \
		|| [[ -e .yamllint.yaml ]] \
		|| [[ -e .yamllint.yml ]] \
		|| $(MAKE_DASH_F) .yamllint; \
	[[ -e .gitignore ]] || $(TOUCH) .gitignore; \
	$(YAMLLINT) $(YAMLLINT_FLAGS) $*
# END # tpl.extra/check.yamllint.inc.mk


# BEGIN # tpl.extra/test.bats.inc.mk
BATS ?= $(call which,BATS,bats)
$(call make-lazy,BATS)

BATS_VARS = \
	SANE_MK_ROOT=$(SANE_MK_ROOT) \

BATS_JOBS ?= $(shell $(NPROC))
BATS_FLAGS += \
	--jobs $(BATS_JOBS) \
	--line-reference-format colon \

# prefer cat over the default tap in CI (default pretty in non-CI; requires $TERM)
ifneq (,$(CI))
BATS_FLAGS += \
	--formatter cat
endif

ifeq (true,$(VERBOSE))
BATS_FLAGS += \
	--verbose-run \
	--trace
endif

BATS_FILES += \
	$(BATS_FILES_EXT) \
	$(BATS_FILES_SHEBANG) \

BATS_FILES_EXT = $(filter %.bats,$(GIT_LS_ONCE))

BATS_FILES_SHEBANG = \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | \
		while read -r FILE; do \
		[[ ! -L "$${FILE}" ]] || continue; \
		[[ -f "$${FILE}" ]] || continue; \
		[[ -x "$${FILE}" ]] || continue; \
		$(HEAD) -n1 "$${FILE}" | $(GREP) "^$(hash)!/" | $(GREP) -q -e "\b\(bats\)\b" || continue; \
		$(ECHO) "$${FILE}"; \
	done)

BATS_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: debug/bats
debug/bats:
	$(ECHO)
	$(ECHO_DO) "Debug BATS..."
	$(ECHO) "BATS=$(BATS)"
	$(ECHO) "BATS_FILES=$(BATS_FILES)"
	$(ECHO) "BATS_FILES_EXT=$(BATS_FILES_EXT)"
	$(ECHO) "BATS_FILES_FILTER_OUT=$(BATS_FILES_FILTER_OUT)"
	$(ECHO) "BATS_FILES_SHEBANG=$(BATS_FILES_SHEBANG)"
	$(ECHO) "BATS_FLAGS=$(BATS_FLAGS)"
	set -x && $(BATS) --version || true
	$(ECHO_DONE)


.PHONY: test/bats
test/bats:
	BATS_FILES_TMP=($(sort $(filter-out $(BATS_FILES_FILTER_OUT), $(BATS_FILES)))); \
	[[ "$${#BATS_FILES_TMP[@]}" = "0" ]] || { \
		$(BATS_VARS) $(BATS) $(BATS_FLAGS) $${BATS_FILES_TMP[@]}; \
	}
# END # tpl.extra/test.bats.inc.mk

# BEGIN # tpl.extra/test.go.inc.mk
# -race needs cgo. Do not set CGO_ENABLED=0 for tests, only for release builds.
GO_TEST_FLAGS += \
	-race \
	-shuffle=on \

# Fuzz targets, one per line: FuzzName=./pkg/path/
GO_FUZZ_TARGETS += \

GO_FUZZ_TIME ?= 10s

# ------------------------------------------------------------------------------

.PHONY: debug/go/test
debug/go/test:
	$(ECHO)
	$(ECHO_DO) "Debug go test..."
	$(ECHO) "GO_TEST_FLAGS=$(GO_TEST_FLAGS)"
	$(ECHO) "GO_FUZZ_TARGETS=$(GO_FUZZ_TARGETS)"
	$(ECHO) "GO_FUZZ_TIME=$(GO_FUZZ_TIME)"
	$(ECHO_DONE)


.PHONY: test/go
test/go:
ifneq (,$(GO_ENABLED))
	$(GO) test $(GO_TEST_FLAGS) $(GO_PACKAGES)
endif


# Not in the default `test`: fuzzing is time-boxed, not a pass/fail unit test.
.PHONY: test/go/fuzz
test/go/fuzz:
ifneq (,$(GO_ENABLED))
	for TARGET in $(GO_FUZZ_TARGETS); do \
		$(GO) test -run='^$$' -fuzz="^$${TARGET%%=*}$$" -fuzztime=$(GO_FUZZ_TIME) "$${TARGET#*=}"; \
	done
endif
# END # tpl.extra/test.go.inc.mk

# BEGIN # tpl.extra/test.pytest.inc.mk
PYTEST_VSN ?= >=9.0.0,<10.0.0
PYTEST ?= $(call which,PYTEST,pytest,$(UV) run pytest)
$(call make-lazy-once,PYTEST)

PYTEST_FLAGS += \

PYTEST_FILES += \
	$(PYTEST_FILES_EXT) \

PYTEST_FILES_EXT = $(filter %test_%.py %_test.py,$(GIT_LS_ONCE))

PYTEST_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: debug/pytest
debug/pytest:
	$(ECHO)
	$(ECHO_DO) "Debug pytest..."
	$(ECHO) "PYTEST=$(PYTEST)"
	$(ECHO) "PYTEST_FILES=$(PYTEST_FILES)"
	$(ECHO) "PYTEST_FILES_EXT=$(PYTEST_FILES_EXT)"
	$(ECHO) "PYTEST_FILES_FILTER_OUT=$(PYTEST_FILES_FILTER_OUT)"
	$(ECHO) "PYTEST_FLAGS=$(PYTEST_FLAGS)"
	set -x && $(PYTEST) --version || true
	$(ECHO_DONE)


.PHONY: test/pytest
test/pytest:
	PYTEST_FILES_TMP=($(sort $(filter-out $(PYTEST_FILES_FILTER_OUT), $(PYTEST_FILES)))); \
	[[ "$${#PYTEST_FILES_TMP[@]}" = "0" ]] || { \
		$(PYTEST) $(PYTEST_FLAGS) $${PYTEST_FILES_TMP[@]}; \
	}
# END # tpl.extra/test.pytest.inc.mk


# BEGIN # tpl.extra/misc.scc.inc.mk
SCC ?= $(call which,SCC,scc)
$(call make-lazy,SCC)

SCC_FLAGS += \
	--ci \
	--wide \

SCC_FILES += \
	$(SCC_FILES_EXT) \

SCC_FILES_EXT = $(GIT_LS_ONCE)

SCC_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: debug/scc
debug/scc:
	$(ECHO)
	$(ECHO_DO) "Debug SCC..."
	$(ECHO) "SCC=$(SCC)"
	$(ECHO) "SCC_FILES=$(SCC_FILES)"
	$(ECHO) "SCC_FILES_EXT=$(SCC_FILES_EXT)"
	$(ECHO) "SCC_FILES_FILTER_OUT=$(SCC_FILES_FILTER_OUT)"
	$(ECHO) "SCC_FLAGS=$(SCC_FLAGS)"
	set -x && $(SCC) --version || true
	$(ECHO_DONE)


.PHONY: scc
scc:
	SCC_FILES_TMP=($(sort $(filter-out $(SCC_FILES_FILTER_OUT), $(SCC_FILES)))); \
	[[ "$${#SCC_FILES_TMP[@]}" = "0" ]] || { \
		$(SCC) $(SCC_FLAGS) $${SCC_FILES_TMP[@]}; \
	}
# END # tpl.extra/misc.scc.inc.mk

SANE_SYSTEM += \
	system/brewfile \

SANE_DEPS += \
	deps/aqua \
	deps/corepack \
	deps/mise \
	deps/uv \

SANE_DEPS_UPGRADE += \
	deps/upgrade/aqua \
	deps/upgrade/corepack \
	deps/upgrade/mise \
	deps/upgrade/uv \

SANE_DEPS += \
	deps/go \

SANE_DEPS_UPGRADE += \
	deps/upgrade/go \

SANE_CHECK_LINTERS_GO += \
	check/go/generate \
	check/go/tidy \
	check/go/vet \
	check/golangci-lint \

SANE_CHECK_INFOSEC += \
	check/govulncheck \

SANE_TEST += \
	test/go \

SANE_BUILD += \
	build/go \

SANE_CHECK_LINTERS_CORE += \
	check/editorconfig-checker \
	check/markdownlint \
	check/yamllint \

SANE_CHECK_LINTERS_PYTHON += \
	check/ruff \
	check/ty \

SANE_CHECK_LINTERS_SHELL += \
	check/shellcheck \
	check/shfmt \

SANE_CHECK_LINTERS += \
	$(SANE_CHECK_LINTERS_CORE) \
	$(SANE_CHECK_LINTERS_SHELL) \
	$(SANE_CHECK_LINTERS_PYTHON) \
	$(SANE_CHECK_LINTERS_GO) \

# opt-in by installing it: `make check/trufflehog` fails when run by hand without it
ifneq (TRUFFLEHOG_NOT_FOUND,$(TRUFFLEHOG))
SANE_CHECK_INFOSEC += \
	check/trufflehog \

endif

SANE_CHECK_MISC ?=

SANE_CHECK += \
	$(SANE_CHECK_LINTERS) \
	$(SANE_CHECK_INFOSEC) \
	$(SANE_CHECK_MISC) \

SANE_TEST += \
	test/bats \
	test/pytest \

SANE_DEBUG_OS ?=
SANE_DEBUG += \
	$(SANE_DEBUG_OS) \
	$(patsubst deps/%,debug/%,$(SANE_DEPS)) \
	$(patsubst check/%,debug/%,$(SANE_CHECK)) \
	$(patsubst test/%,debug/%,$(SANE_TEST)) \
	debug/scc \

ifeq ($(MAKE_PATH),$(GIT_ROOT))
SANE_DEPS += \
	deps/git \
	deps/vscode \

SANE_DEPS_FILES += \
	.editorconfig \
	.gitignore \
	.gitattributes \
	.mailmap \

SANE_DEPS_FOLDERS += \
	deps/folders/bin \
	deps/folders/config \
	deps/folders/dist \
	deps/folders/docs \
	deps/folders/test \
	deps/folders/tmp \

SANE_DEPS_GITIGNORE += \
	deps/gitignore/corepack \
	deps/gitignore/mise \
	deps/gitignore/uv \
	deps/gitignore/vscode \

SANE_CHECK_LINTERS_CORE += \
	check/actionlint \

endif

.aqua.yaml:
	$(CP) $(SANE_MK_ROOT_REL)/config/dot$@ $@


.editorconfig:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.gitattributes:
	$(CP) $(SANE_MK_ROOT_REL)/config/dot$@ $@


.gitignore:
	$(CP) $(SANE_MK_ROOT_REL)/config/dot$@ $@


.github/actionlint.yaml:
	$(TOUCH) $@


.mailmap:
	$(TOUCH) $@


.golangci.yml:
	$(CP) $(SANE_MK_ROOT_REL)/config/dot$@ $@


.markdownlint.jsonc:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.ruff.toml:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.shellcheckrc:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.yamllint:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.PHONY: deps/folders/bin
deps/folders/bin:
	$(MKDIR) bin/


.PHONY: deps/folders/config
deps/folders/config:
	$(MKDIR) config/


.PHONY: deps/folders/dist
deps/folders/dist:
	$(MKDIR) dist/


.PHONY: deps/folders/docs
deps/folders/docs:
	$(MKDIR) docs/


.PHONY: deps/folders/test
deps/folders/test:
	$(MKDIR) test/


.PHONY: deps/folders/tmp
deps/folders/tmp: .gitignore
	$(MKDIR) tmp/

# END # extra

# only the top-most template loads misc.lazy, after all other modules
ifeq (extra,$(SANE_MK_TPL))
endif
SANE_MK_INCLUDED := 1

endif
# END # template/sane.extra.mk

# heavy modules, on top of sane.extra.mk


# BEGIN # tpl.full/misc.docker.inc.mk
DOCKER = $(call which,DOCKER,docker)
# NOTE The legacy builder is deprecated and will be removed in a future release.
export DOCKER_BUILDKIT=1
ifneq (,$(CI))
export BUILDKIT_PROGRESS=plain
endif

# ------------------------------------------------------------------------------

DOCKER_REGISTRY ?= docker.io

DOCKER_IMAGE_NAME ?= $(shell basename $(GIT_REMOTE_ORIGIN_SLUG))
DOCKER_IMAGE_SLUG ?= $(GIT_REMOTE_ORIGIN_SLUG)/$(DOCKER_IMAGE_NAME)
DOCKER_IMAGE ?= $(DOCKER_REGISTRY)/$(DOCKER_IMAGE_SLUG)
DOCKER_IMAGE_TAG ?= latest
# Recipe lines run by docker/login before docker login (override in the Makefile).
DOCKER_LOGIN_HELP ?= \
	$(ECHO_INFO) "Host:     $(DOCKER_REGISTRY)"; \
	$(ECHO_INDENT) "Username: your Docker Hub username"; \
	$(ECHO_INDENT) "Password: a personal access token (Docker Hub: Account settings, Personal access tokens)"

# Arguments for docker/ci: the checkout is mounted read-only at /repo.
DOCKER_CI_ARGS ?= \
	--rm \
	-e DOCKER_CI=true \
	-e CI=true \
	-e MAKEFILE_LAZY=false \
	-v "$(CURDIR):/repo:ro" \
	-w /repo

DOCKER_ARCH ?= $(ARCH_NORMALIZED)
DOCKER_BUILD_PLATFORM ?= linux/amd64
DOCKER_BUILD_PLATFORM_CSV = $(subst $(space),$(,),$(strip $(DOCKER_BUILD_PLATFORM)))
DOCKER_BUILD_ARGS += \
	--build-arg LABEL_ORG_OPENCONTAINERS_IMAGE_CREATED=$(shell $(DATE) -u +"%Y-%m-%dT%H:%M:%SZ") \
	--build-arg LABEL_ORG_OPENCONTAINERS_IMAGE_REVISION=$(GIT_HASH) \
	--build-arg LABEL_ORG_OPENCONTAINERS_IMAGE_SOURCE=$(GIT_REMOTE_ORIGIN_URL)
DOCKER_BUILD_ARGS_TAGS = \
	--tag $(DOCKER_IMAGE):$(GIT_DESCRIBE) \
	--tag $(DOCKER_IMAGE):$(GIT_DESCRIBE_MAJOR) \
	--tag $(DOCKER_IMAGE):$(GIT_DESCRIBE_MAJOR_MINOR) \
	--tag $(DOCKER_IMAGE):latest
$(foreach VAR,DOCKER_IMAGE_NAME DOCKER_IMAGE_SLUG DOCKER_IMAGE DOCKER_BUILD_ARGS_TAGS,$(call make-lazy-once,$(VAR)))
DOCKER_BUILD_CONTEXT ?= $(GIT) archive --format=tar HEAD

DOCKER_BUILD_LOCAL_ARGS += \
	$(DOCKER_BUILD_ARGS) \
	--platform linux/$(DOCKER_ARCH) \
	--tag $(DOCKER_IMAGE):local \
	--progress=plain

DOCKER_BUILDX_NAME ?= $(DOCKER_IMAGE_NAME)-buildx
DOCKER_BUILDX = $(DOCKER) buildx --builder "$(DOCKER_BUILDX_NAME)"
DOCKER_BUILDX_ARGS += \
	$(DOCKER_BUILD_ARGS) \
	--platform $(DOCKER_BUILD_PLATFORM_CSV)

# The image that docker/shell and docker/ci run. With a Dockerfile in the repo, it is the
# local build from docker/build/local. Without one, it is DOCKER_IMAGE:DOCKER_IMAGE_TAG from the registry.
ifneq (,$(wildcard Dockerfile))
DOCKER_CI_IMAGE = $(DOCKER_IMAGE):local
DOCKER_CI_PREREQ = docker/build/local
DOCKER_CI_PULL = --pull=never
else
DOCKER_CI_IMAGE = $(DOCKER_IMAGE):$(DOCKER_IMAGE_TAG)
DOCKER_CI_PREREQ =
DOCKER_CI_PULL =
endif

# ------------------------------------------------------------------------------

$(HOME)/.docker/config.json:
	$(MKDIR) -p $(HOME)/.docker
	$(TOUCH) $(HOME)/.docker/config.json


Dockerfile:
	$(CP) --no-clobber $(SANE_MK_ROOT)/Dockerfile* $(MAKE_PATH)/


HELP_GROUPS += docker

.PHONY: help/docker
help/docker: HELP_GROUP = docker
help/docker: help/group
help/docker: ## Show the docker targets.
	:


.PHONY: docker/running
docker/running:
	$(DOCKER) info --format '{{.ID}}' &> /dev/null || { \
		$(ECHO_ERR) "Docker is not running."; \
		exit 1; \
	}


.PHONY: docker/buildx
docker/buildx:
	$(DOCKER) buildx version >/dev/null 2>&1 || { \
		$(ECHO_ERR) "Docker buildx is not installed."; \
		exit 1; \
	}
	$(DOCKER) buildx inspect "$(DOCKER_BUILDX_NAME)" >/dev/null 2>&1 || \
		$(DOCKER) buildx create \
			--driver docker-container \
			--name "$(DOCKER_BUILDX_NAME)" \
			--platform $(DOCKER_BUILD_PLATFORM_CSV)
	$(DOCKER) run --privileged --rm tonistiigi/binfmt --install all >/dev/null
	for PLATFORM in $(DOCKER_BUILD_PLATFORM); do \
		$(DOCKER_BUILDX) inspect --bootstrap \
			| $(GREP) "Platforms:" \
			| $(SED) "s/$$/,/" \
			| $(GREP) -q '[ ,]'$${PLATFORM}'\*\?,' || { \
				$(ECHO_ERR) "Docker buildx builder $(DOCKER_BUILDX_NAME) does not support $${PLATFORM}."; \
			exit 1; \
		}; \
	done


.PHONY: docker/login
docker/login: docker/running
docker/login: $(HOME)/.docker/config.json
docker/login: ## Login to the docker registry.
ifneq (,$(CI))
	$(ECHO) "$(DOCKER_PASSWORD)" | $(DOCKER) login -u "$(DOCKER_USERNAME)" --password-stdin "$(DOCKER_REGISTRY)"
else
	$(DOCKER_LOGIN_HELP)
	$(DOCKER) login $(DOCKER_REGISTRY)
endif


.PHONY: docker/pull
docker/pull: docker/login
docker/pull: Dockerfile
docker/pull: ## Pull associated docker image as local.
	$(DOCKER) pull $(DOCKER_IMAGE):v$(PKG_VSN)
	$(DOCKER) tag $(DOCKER_IMAGE):v$(PKG_VSN)	$(DOCKER_IMAGE):local


.PHONY: docker/push
docker/push: docker/login
docker/push: docker/buildx
docker/push: Dockerfile
docker/push: ## Build and push local docker image.
	$(DOCKER_BUILD_CONTEXT) \
		| $(DOCKER_BUILDX) build - \
			$(DOCKER_BUILDX_ARGS) \
			$(DOCKER_BUILD_ARGS_TAGS) \
			--push


.PHONY: docker/shell
docker/shell: docker/login
docker/shell: $(DOCKER_CI_PREREQ)
docker/shell: ## Run a shell in DOCKER_IMAGE (the local build if there is a Dockerfile).
	$(DOCKER) run $(DOCKER_CI_PULL) --rm -it \
		--platform linux/$(DOCKER_ARCH) \
		--privileged \
		--network=host \
		--ipc=host \
		--volume "$(PWD):$(PWD):rw" \
		--workdir "$(PWD)" \
		$(DOCKER_CI_IMAGE)


# docker/ci runs make ci in the image, with this checkout mounted read-only (DOCKER_CI_ARGS in the Makefile).
.PHONY: docker/ci
docker/ci: docker/login
docker/ci: $(DOCKER_CI_PREREQ)
docker/ci: ## Run make ci in DOCKER_IMAGE, with this checkout mounted read-only (nothing is written back).
	$(RM) Makefile.lazy
	$(DOCKER) run $(DOCKER_CI_PULL) $(DOCKER_CI_ARGS) $(DOCKER_CI_IMAGE) \
		sh -c 'git config --global --add safe.directory "*" && make system && make ci'


.PHONY: docker/build
docker/build: docker/login
docker/build: docker/buildx
docker/build: Dockerfile
docker/build: ## Build docker image.
	$(DOCKER_BUILD_CONTEXT) \
		| $(DOCKER_BUILDX) build - \
			$(DOCKER_BUILDX_ARGS)


.PHONY: docker/build/local
docker/build/local: docker/login
docker/build/local: Dockerfile
docker/build/local: ## Build local docker image - fast, single platform.
	$(DOCKER_BUILD_CONTEXT) \
		| $(DOCKER) build - \
			$(DOCKER_BUILD_LOCAL_ARGS)


.PHONY: docker/build/local/debug
docker/build/local/debug: docker/login
docker/build/local/debug: docker/buildx
docker/build/local/debug: Dockerfile
docker/build/local/debug: ## Build and debug local docker image - fast, single platform.
	export BUILDX_EXPERIMENTAL=1; \
	$(DOCKER_BUILD_CONTEXT) \
		| $(DOCKER) buildx debug --on error --invoke /bin/bash build - \
			$(DOCKER_BUILD_LOCAL_ARGS)


# ------------------------------------------------------------------------------

.PHONY: docker/images
docker/images: docker/running
docker/images: ## List images related to $DOCKER_IMAGE.
	$(DOCKER) image ls --filter "reference=$(DOCKER_IMAGE_SLUG):*"


.PHONY: docker/images/inspect
docker/images/inspect: docker/running
docker/images/inspect: ## Inspect the most recent image related to $DOCKER_IMAGE:local.
	$(DOCKER) image inspect $(DOCKER_IMAGE):local


.PHONY: docker/images/prune
docker/images/prune: docker/running
docker/images/prune: ## Remove images related to $DOCKER_IMAGE.
	IMAGES=$$($(DOCKER) image ls -q --filter "reference=$(DOCKER_IMAGE_SLUG):*"); \
	[[ -z "$${IMAGES}" ]] || for IMAGE in $${IMAGES}; do \
		$(DOCKER) image rm "$${IMAGE}" 2>/dev/null || $(ECHO) "Could not remove image $${IMAGE}"; \
	done


.PHONY: docker/containers
docker/containers: docker/running
docker/containers: ## List containers related to $DOCKER_IMAGE.
	$(DOCKER) container ls --all | $(HEAD) -n 1
	$(DOCKER) container ls --all \
		--format '{{.ID}}\t{{.Image}}' \
		| $(AWK) -F '\t' 'index($$2, "$(DOCKER_IMAGE_SLUG):") == 1 { print $$1 }' \
		| while IFS= read -r CONTAINER; do \
			$(DOCKER) container ls --all --filter "id=$${CONTAINER}" | $(TAIL) -n +2; \
		done


.PHONY: docker/containers/logs
docker/containers/logs: docker/running
docker/containers/logs: ## Show logs for the most recent container related to $DOCKER_IMAGE:local.
	CONTAINER=$$($(DOCKER) container ls --all \
		--format '{{.ID}}\t{{.Image}}' \
		| $(AWK) -F '\t' 'index($$2, "$(DOCKER_IMAGE_SLUG):local") == 1 { print $$1; exit }'); \
	if [ -z "$${CONTAINER}" ]; then \
		$(ECHO_ERR) "No containers related to $(DOCKER_IMAGE_SLUG):local found."; \
		exit 1; \
	fi; \
	$(DOCKER) container logs $${CONTAINER}


.PHONY: docker/containers/prune
docker/containers/prune: docker/running
docker/containers/prune: ## Remove containers related to $DOCKER_IMAGE.
	CONTAINERS=$$($(DOCKER) container ls --all \
		--format '{{.ID}}\t{{.Image}}' \
		| $(AWK) -F '\t' 'index($$2, "$(DOCKER_IMAGE_SLUG):") == 1 { print $$1 }'); \
	[ -z "$${CONTAINERS}" ] || for C in $${CONTAINERS}; do \
		$(DOCKER) container rm "$${C}" 2>/dev/null || $(ECHO) "Could not remove container $${C}"; \
	done

SANE_DEBUG_ENV += \
	debug/env/docker \


.PHONY: debug/env/docker
debug/env/docker:
	$(ECHO)
	$(ECHO_DO) "Debug env (Docker)..."
	$(ECHO) "DOCKER=$(DOCKER)"
	set -x && $(DOCKER) --version || true
	set -x && $(DOCKER) version || true
	set -x && $(DOCKER) info || true
	set -x && $(DOCKER) buildx version || true
	set -x && $(DOCKER) buildx ls || true
	set -x && $(DOCKER) buildx inspect --bootstrap || true
	set -x && $(DOCKER) compose version || true
	$(ECHO_DONE)
# END # tpl.full/misc.docker.inc.mk

# BEGIN # tpl.full/misc.backlog.inc.mk
BACKLOG ?= $(call which,BACKLOG,backlog)

BACKLOG_AGENTS_MD ?= https://raw.githubusercontent.com/MrLesk/Backlog.md/main/src/guidelines/agent-guidelines.md
BACKLOG_DIR ?= backlog

# ------------------------------------------------------------------------------

.PHONY: backlog/update-agents
backlog/update-agents: ## Update Backlog.md AGENTS.md .
	$(MKDIR) $(BACKLOG_DIR)
	$(CURL) -o $(BACKLOG_DIR)/AGENTS.md $(BACKLOG_AGENTS_MD)


.PHONY: backlog
backlog: backlog/update-agents
backlog: ## Initialize Backlog.md.
	$(BACKLOG) init \
		--defaults \
		--agent-instructions none \
		--backlog-dir $(BACKLOG_DIR) \
		--integration-mode cli \
		$(PKG_NAME)
# END # tpl.full/misc.backlog.inc.mk

# BEGIN # tpl.full/misc.gcp.inc.mk
# CLOUDSDK_ACTIVE_CONFIG_NAME
# CLOUDSDK_CORE_PROJECT
GOOGLE_CLOUD_PROJECT_ID ?= $(shell $(GCLOUD) config get-value project 2>/dev/null)
CLOUDSDK_CORE_ACCOUNT ?= $(shell $(GCLOUD) config get-value account 2>/dev/null)
CLOUDSDK_QUOTA_PROJECT ?= $(CLOUDSDK_CORE_PROJECT)

# ------------------------------------------------------------------------------

.PHONY: deps/gcp/config
deps/gcp/config:
	$(GCLOUD) config configurations describe "$(CLOUDSDK_ACTIVE_CONFIG_NAME)" --format="get(name)" >/dev/null 2>&1 \
		|| $(GCLOUD) config configurations create "$(CLOUDSDK_ACTIVE_CONFIG_NAME)" --no-activate --quiet >/dev/null
	$(GCLOUD) config set project "$(CLOUDSDK_CORE_PROJECT)" --quiet >/dev/null
	$(GCLOUD) config set billing/quota_project "$(CLOUDSDK_QUOTA_PROJECT)" --quiet >/dev/null
	[[ -n "$(CLOUDSDK_CORE_ACCOUNT)" ]] || { \
		$(ECHO_Q) "Please enter CLOUDSDK_CORE_ACCOUNT below. Press Ctrl+C to Cancel."; \
		read -s -r -p "CLOUDSDK_CORE_ACCOUNT=" CLOUDSDK_CORE_ACCOUNT; \
		[[ -n "$${CLOUDSDK_CORE_ACCOUNT:-}" ]] || exit 1; \
		$(GCLOUD) config set account "$${CLOUDSDK_CORE_ACCOUNT}" --quiet >/dev/null; \
	}

HELP_GROUPS += gcp

.PHONY: help/gcp
help/gcp: HELP_GROUP = gcp
help/gcp: help/group
help/gcp: ## Show the gcp targets.
	:


.PHONY: gcp/auth
gcp/auth: ## Authenticate with GCP.
	$(GCLOUD) auth application-default login --no-launch-browser


.PHONY: gcp/auth/%
gcp/auth/%: ## Authenticate with GCP as a service account.
	$(GCLOUD) auth application-default login --no-launch-browser --impersonate-service-account=$*


.PHONY: gcp/auth/quota
gcp/auth/quota: ## Set quota project for Application Default Credentials.
	$(GCLOUD) auth application-default set-quota-project $(GOOGLE_CLOUD_PROJECT_ID)


.PHONY: gcp/config
gcp/config: ## Show current GCP configuration.
	$(GCLOUD) config list


.PHONY: gcp/config/get/%
gcp/config/get/%: ## Get a GCP configuration value.
	$(GCLOUD) config get-value $*


.PHONY: gcp/config/new
gcp/config/new: ## Create a new GCP configuration.
	[[ -n "$${CLOUDSDK_CONFIG_NAME}" ]] || { \
		$(ECHO_Q) "Please enter CLOUDSDK_CONFIG_NAME below. Press Ctrl+C to Cancel."; \
		read -s -r -p "CLOUDSDK_CONFIG_NAME=" CLOUDSDK_CONFIG_NAME; \
		[[ -n "$${CLOUDSDK_CONFIG_NAME:-}" ]] || exit 1; \
	}; \
	[[ -n "$${CLOUDSDK_CORE_ACCOUNT}" ]] || { \
		$(ECHO_Q) "Please enter CLOUDSDK_CORE_ACCOUNT below. Press Ctrl+C to Cancel."; \
		read -s -r -p "CLOUDSDK_CORE_ACCOUNT=" CLOUDSDK_CORE_ACCOUNT; \
		[[ -n "$${CLOUDSDK_CORE_ACCOUNT:-}" ]] || exit 1; \
	}; \
	[[ -n "$${CLOUDSDK_CORE_PROJECT}" ]] || { \
		$(ECHO_Q) "Please enter CLOUDSDK_CORE_PROJECT below. Press Ctrl+C to Cancel."; \
		read -s -r -p "CLOUDSDK_CORE_PROJECT=" CLOUDSDK_CORE_PROJECT; \
		[[ -n "$${CLOUDSDK_CORE_PROJECT:-}" ]] || exit 1; \
	}; \
	[[ -n "$${CLOUDSDK_QUOTA_PROJECT}" ]] || { \
		$(ECHO_Q) "Please enter CLOUDSDK_QUOTA_PROJECT below. Press Ctrl+C to Cancel."; \
		read -s -r -p "CLOUDSDK_QUOTA_PROJECT=" CLOUDSDK_QUOTA_PROJECT; \
		[[ -n "$${CLOUDSDK_QUOTA_PROJECT:-}" ]] || exit 1; \
	}; \
	$(GCLOUD) config configurations create $${CLOUDSDK_CONFIG_NAME} \
		--no-activate \
		--account $${CLOUDSDK_CORE_ACCOUNT} \
		--project $${CLOUDSDK_CORE_PROJECT} \
		--billing-project $${CLOUDSDK_QUOTA_PROJECT}; \
	$(ECHO_INFO) "Authenticate via 'CLOUDSDK_CONFIG_NAME=$${CLOUDSDK_CONFIG_NAME} make gcp/auth'."; \
	$(ECHO_INFO) "Activate via     'CLOUDSDK_CONFIG_NAME=$${CLOUDSDK_CONFIG_NAME} make gcp/config/activate'."; \


.PHONY: gcp/config/activate
gcp/config/activate: gcp/configs
gcp/config/activate: ## Activate a GCP configuration.
	[[ -n "$${CLOUDSDK_CONFIG_NAME}" ]] || { \
		$(ECHO_Q) "Please enter CLOUDSDK_CONFIG_NAME below. Press Ctrl+C to Cancel."; \
		read -s -r -p "CLOUDSDK_CONFIG_NAME=" CLOUDSDK_CONFIG_NAME; \
		[[ -n "$${CLOUDSDK_CONFIG_NAME:-}" ]] || exit 1; \
	}; \
	$(ECHO_INFO) Activate in the current shell: export CLOUDSDK_CONFIG_NAME=$${CLOUDSDK_CONFIG_NAME}; \
	$(ECHO_INFO) Activate everywhere:           $(GCLOUD) config configurations activate $${CLOUDSDK_CONFIG_NAME}


.PHONY: gcp/configs
gcp/configs: ## List all GCP configurations.
	$(GCLOUD) config configurations list


.PHONY: gcp/project
gcp/project: gcp/config/get/project
gcp/project: ## Show current GCP project info.
	$(GCLOUD) projects describe --format=json $(GOOGLE_CLOUD_PROJECT_ID)


.PHONY: gcp/services
gcp/services: gcp/config/get/project
gcp/services: ## List enabled GCP APIs/services.
	$(GCLOUD) services list --format=json --enabled --project $(GOOGLE_CLOUD_PROJECT_ID)


.PHONY: gcp/services/all
gcp/services/all: gcp/config/get/project
gcp/services/all: ## List all available GCP APIs/services.
	$(GCLOUD) services list --format=json --available --project $(GOOGLE_CLOUD_PROJECT_ID)
# END # tpl.full/misc.gcp.inc.mk

# BEGIN # tpl.full/misc.gocan.inc.mk
# gocan - analyze your code as a crime scene!
# https://github.com/fouadh/gocan
# install: brew tap fouadh/tap && brew install fouadh/tap/gocan

GOCAN ?= $(call which,GOCAN,gocan)
$(call make-lazy,GOCAN)

GOCAN_SCENE ?=
GOCAN_APP ?=

GOCAN_AFTER ?=
GOCAN_BEFORE ?=
GOCAN_DIRECTORY ?= .

GOCAN_DIR ?= $(GIT_ROOT)/.gocan

GOCAN_IMPORT_FLAGS += \
	$(if $(GOCAN_AFTER),--after $(GOCAN_AFTER)) \
	$(if $(GOCAN_BEFORE),--before $(GOCAN_BEFORE)) \
	--directory $(GOCAN_DIRECTORY)

GOCAN_ANALYSIS_FLAGS += \
	$(if $(GOCAN_AFTER),--after $(GOCAN_AFTER)) \
	$(if $(GOCAN_BEFORE),--before $(GOCAN_BEFORE)) \
	--csv

GOCAN_ANALYSIS := \
	code-age \
	code-churn \
	coupling \
	devs \
	entity-efforts \
	entity-efforts-per-author \
	main-developers \
	modus-operandi \
	revisions \
	revisions-authors \
	sum-of-coupling

# ------------------------------------------------------------------------------

.PHONY: debug/gocan
debug/gocan:
	$(ECHO)
	$(ECHO_DO) "Debug GOCAN..."
	$(ECHO) "GOCAN=$(GOCAN)"
	$(ECHO) "GOCAN_SCENE=$(GOCAN_SCENE)"
	$(ECHO) "GOCAN_APP=$(GOCAN_APP)"
	$(ECHO) "GOCAN_AFTER=$(GOCAN_AFTER)"
	$(ECHO) "GOCAN_BEFORE=$(GOCAN_BEFORE)"
	$(ECHO) "GOCAN_DIRECTORY=$(GOCAN_DIRECTORY)"
	$(ECHO) "GOCAN_IMPORT_FLAGS=$(GOCAN_IMPORT_FLAGS)"
	$(ECHO) "GOCAN_ANALYSIS=$(GOCAN_ANALYSIS)"
	$(ECHO) "GOCAN_DIR=$(GOCAN_DIR)"
	set -x && $(GOCAN) --help | $(HEAD) -n2 || true
	$(ECHO_DONE)


HELP_GROUPS += gocan

.PHONY: help/gocan
help/gocan: HELP_GROUP = gocan
help/gocan: help/group
help/gocan: ## Show the gocan targets.
	:


.PHONY: gocan/db/start
gocan/db/start: ## Start the embedded gocan database.
	$(GOCAN) start-db


.PHONY: gocan/db/stop
gocan/db/stop: ## Stop the embedded gocan database.
	$(GOCAN) stop-db


.PHONY: gocan/scene
gocan/scene: ## Create the gocan scene.
	$(GOCAN) create-scene $(GOCAN_SCENE)


.PHONY: gocan/app
gocan/app: ## Create the gocan app inside the scene.
	$(GOCAN) create-app $(GOCAN_APP) -s $(GOCAN_SCENE)


.PHONY: gocan/import
gocan/import: ## Import the app git history into the database.
	$(GOCAN) import-history $(GOCAN_APP) \
		-s $(GOCAN_SCENE) \
		$(GOCAN_IMPORT_FLAGS)


.PHONY: gocan/ui
gocan/ui: ## Serve the gocan UI in the browser.
	$(GOCAN) ui


.PHONY: gocan
gocan: $(GOCAN_ANALYSIS:%=gocan/%)
gocan: ## Run all gocan analyses (needs a running database).


.PHONY: gocan/%
gocan/%: ## Run one gocan analysis, e.g. gocan/revisions.
	$(MKDIR) $(GOCAN_DIR)
	$(GOCAN) $(patsubst gocan/%,%,$@) \
		$(GOCAN_APP) \
		-s $(GOCAN_SCENE) \
		$(GOCAN_ANALYSIS_FLAGS) \
		> $(GOCAN_DIR)/gocan.$*.csv
# END # tpl.full/misc.gocan.inc.mk

# BEGIN # tpl.full/misc.password.inc.mk
PASSWORD_PREFIX = sane
PASSWORD_PREFIX_LENGTH = $(shell $(ECHO) -n $(PASSWORD_PREFIX) | $(WC) -c)

# ------------------------------------------------------------------------------

.PHONY: password
password: password/32
password: ## Create a random password.
	:


.PHONY: password/%
password/%:
	PASSWORD_LENGTH=$$(($* - $(PASSWORD_PREFIX_LENGTH) -1)); \
		STR="$$(LC_ALL=C $(TR) -dc "a-zA-Z0-9" < /dev/urandom | $(HEAD) -c "$${PASSWORD_LENGTH}" || true)"; \
		$(ECHO) "$(PASSWORD_PREFIX)_$${STR}"
# END # tpl.full/misc.password.inc.mk

# BEGIN # tpl.full/misc.transcrypt.inc.mk
DEFAULT_FILES_FILTER_OUT += \
	transcrypt $(GIT_ROOT_REL)/transcrypt \

TRANSCRYPT_CIPHER ?= aes-256-cbc
TRANSCRYPT_PASSWORD ?=

IS_TRANSCRYPTED = $(shell $(GIT) config --local transcrypt.password >/dev/null 2>&1 && $(ECHO) true || $(ECHO) false)

TRANSCRYPT_FILES = $(shell $(TRANSCRYPT) --list 2>/dev/null || true)
$(call make-lazy-once,TRANSCRYPT_FILES)
TRANSCRYPT_FILES_FILTER_OUT = $(TRANSCRYPT_FILES)
DEFAULT_FILES_FILTER_OUT += $(TRANSCRYPT_FILES_FILTER_OUT)

ifeq (true,$(IS_TRANSCRYPTED))
IS_DECRYPTED = true
TRANSCRYPT_FILES_FILTER_OUT =
# enforce local (locked version) transcrypt for deterministic behaviour
TRANSCRYPT = $(GIT_ROOT)/transcrypt
else ifneq (,$(wildcard $(GIT_ROOT)/transcrypt))
TRANSCRYPT = $(GIT_ROOT)/transcrypt
else
TRANSCRYPT ?= $(call which,TRANSCRYPT,transcrypt)
TRANSCRYPT_FILES =
endif
TRANSCRYPT_SET = $(TRANSCRYPT) --yes --set-openssl-path=$(OPENSSL3) --cipher "$(TRANSCRYPT_CIPHER)"

# ------------------------------------------------------------------------------

.PHONY: transcrypt
transcrypt: ## Generate a transcrypt password.
ifeq (,$(CI))
	$(ECHO_ERR) "Cannot run 'make transcrypt' in CI."
	exit 1
endif
ifeq (true,$(IS_TRANSCRYPTED))
	$(ECHO_ERR) "Already transcrypted."
	$(ECHO_INFO) "Run 'make transcrypt/rekey' if you would like to change the transcrypt password."
	exit 1
else ifeq (,$(TRANSCRYPT_PASSWORD))
	$(TRANSCRYPT_SET)
else
	$(TRANSCRYPT_SET) --password "$(TRANSCRYPT_PASSWORD)"
endif
ifneq (,$(wildcard $(GIT_ROOT)/transcrypt))
	$(CP) $(TRANSCRYPT) $(GIT_ROOT)/transcrypt
	$(ECHO_INFO) "transcrypt locked to $(GIT_ROOT)/transcrypt. $(shell $(TRANSCRYPT) --version | $(HEAD) -n1)."
endif
	$(ECHO_WARN) "Store safely your new transcrypt password below."
	$(ECHO_INDENT) "$$($(TRANSCRYPT) --display | $(TAIL) -n1)"


.PHONY: transcrypt/rekey
transcrypt/rekey:
ifneq (,$(CI))
	$(ECHO_ERR) "Cannot run 'make transcrypt/rekey' in CI."
	exit 1
endif
	$(TRANSCRYPT_SET) --rekey
ifneq (,$(wildcard $(GIT_ROOT)/transcrypt))
	$(CP) $(TRANSCRYPT) $(GIT_ROOT)/transcrypt
	$(ECHO_INFO) "transcrypt locked to $(GIT_ROOT)/transcrypt. $(shell $(TRANSCRYPT) --version | $(HEAD) -n1)."
endif
	$(ECHO_WARN) "Store safely your new transcrypt password below."
	$(ECHO_INDENT) "$$($(TRANSCRYPT) --display | $(TAIL) -n1)"


.PHONY: decrypt
decrypt: ## Decrypt with transcrypt. Encrypt back with 'make decrypt/nuke'.
ifeq (true,$(IS_TRANSCRYPTED))
		$(ECHO_INFO) "Already transcrypted."
else ifeq (true,$(CI)$(TRANSCRYPT_PASSWORD))
	$(ECHO_ERR) "No TRANSCRYPT_PASSWORD found."
	exit 1
else
	TRANSCRYPT_PASSWORD="$(TRANSCRYPT_PASSWORD)"; \
	[[ -n "$${TRANSCRYPT_PASSWORD}" ]] || { \
		$(ECHO_Q) "Please enter TRANSCRYPT_PASSWORD below. Press Ctrl+C to Cancel."; \
		read -s -r -p "TRANSCRYPT_PASSWORD=" TRANSCRYPT_PASSWORD; \
		[[ -n "$${TRANSCRYPT_PASSWORD:-}" ]] || exit 1; \
	}; \
	$(ECHO); \
	$(ECHO_INFO) "TRANSCRYPT_PASSWORD=$${TRANSCRYPT_PASSWORD:0:2}***$${TRANSCRYPT_PASSWORD: -2}"; \
	$(TRANSCRYPT_SET) --force --password "$${TRANSCRYPT_PASSWORD}"
endif


.PHONY: decrypt/nuke
decrypt/nuke:
	$(TRANSCRYPT) --yes --force --flush-credentials
# END # tpl.full/misc.transcrypt.inc.mk

# BEGIN # tpl.full/misc.npm-version-publish.inc.mk
.PHONY: npm-preversion-publish
npm-preversion-publish:
	[[ "$$($(GIT) rev-parse --abbrev-ref HEAD 2>/dev/null)" = "$(GIT_BRANCH_DEFAULT)" ]] || { \
		$(ECHO_ERR) "You can only publish from the default branch ($(GIT_BRANCH_DEFAULT))."; \
		exit 1; \
	}
	$(GIT) diff-files --quiet
	$(MAKE_DASH_F) test


.PHONY: npm-postversion-publish
npm-postversion-publish: dist
	$(GIT) checkout -f -B dist
	$(GIT) reset --hard origin/dist || true
	$(GIT) merge --no-edit --no-ff -s recursive -X theirs @{-1}
	$(MAKE_DASH_F) dist
	$(GIT) add -f dist
	VSN=$$(node -e "console.log(require('./package.json').version)"); \
		$(GIT) commit --allow-empty -m $${VSN}-dist; \
		$(GIT) tag v$${VSN}-dist; \
		$(GIT) push --no-verify -f origin \
			$(GIT_BRANCH_DEFAULT):$(GIT_BRANCH_DEFAULT) \
			dist:dist \
			v$${VSN}:refs/tags/v$${VSN} \
			v$${VSN}-dist:refs/tags/v$${VSN}-dist
	$(LS) | $(GREP) -v dist | $(XARGS) -L1 $(GIT) clean -xdf --
	$(GIT) checkout -
	$(GIT) stash pop
# END # tpl.full/misc.npm-version-publish.inc.mk

# BEGIN # tpl.full/check.ai-slop-detector.inc.mk
AI_SLOP_DETECTOR ?= $(call which,AI_SLOP_DETECTOR,ai-slop-detector,$(UVX) "ai-slop-detector[full]")
$(call make-lazy-once,AI_SLOP_DETECTOR)

AI_SLOP_DETECTOR_FLAGS += \
	--ci-mode hard \

AI_SLOP_DETECTOR_FILES += \
	$(AI_SLOP_DETECTOR_FILES_EXT) \
	$(AI_SLOP_DETECTOR_FILES_SHEBANG) \

AI_SLOP_DETECTOR_FILES_EXT = $(filter %.js %.jsx %.py %.ts %.tsx,$(GIT_LS_ONCE))

AI_SLOP_DETECTOR_FILES_SHEBANG = \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | \
		while read -r FILE; do \
		[[ ! -L "$${FILE}" ]] || continue; \
		[[ -f "$${FILE}" ]] || continue; \
		[[ -x "$${FILE}" ]] || continue; \
		$(HEAD) -n1 "$${FILE}" | $(GREP) "^$(hash)!/" \
			| $(GREP) -q -e "\b\(bun\|node\|python\|python2\|python3\|ts-node\|uv\)\b" || continue; \
		$(ECHO) "$${FILE}"; \
	done)

AI_SLOP_DETECTOR_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: debug/ai-slop-detector
debug/ai-slop-detector:
	$(ECHO)
	$(ECHO_DO) "Debug AI-SLOP-Detector..."
	$(ECHO) "AI_SLOP_DETECTOR=$(AI_SLOP_DETECTOR)"
	$(ECHO) "AI_SLOP_DETECTOR_FILES=$(AI_SLOP_DETECTOR_FILES)"
	$(ECHO) "AI_SLOP_DETECTOR_FILES_EXT=$(AI_SLOP_DETECTOR_FILES_EXT)"
	$(ECHO) "AI_SLOP_DETECTOR_FILES_FILTER_OUT=$(AI_SLOP_DETECTOR_FILES_FILTER_OUT)"
	$(ECHO) "AI_SLOP_DETECTOR_FILES_SHEBANG=$(AI_SLOP_DETECTOR_FILES_SHEBANG)"
	$(ECHO) "AI_SLOP_DETECTOR_FLAGS=$(AI_SLOP_DETECTOR_FLAGS)"
	set -x && $(AI_SLOP_DETECTOR) --version || true
	$(ECHO_DONE)


.PHONY: check/ai-slop-detector
check/ai-slop-detector:
	AI_SLOP_DETECTOR_FILES_TMP=($(sort $(filter-out $(AI_SLOP_DETECTOR_FILES_FILTER_OUT), $(AI_SLOP_DETECTOR_FILES)))); \
	[[ "$${#AI_SLOP_DETECTOR_FILES_TMP[@]}" = "0" ]] || { \
		$(AI_SLOP_DETECTOR) $(AI_SLOP_DETECTOR_FLAGS) --project .; \
	}


.PHONY: check/ai-slop-detector/%
check/ai-slop-detector/%:
	AI_SLOP_DETECTOR_FLAGS_EXTRA=; \
	case "$*" in \
		*.js|*.jsx|*.ts|*.tsx) AI_SLOP_DETECTOR_FLAGS_EXTRA=--js ;; \
	esac; \
	$(AI_SLOP_DETECTOR) $(AI_SLOP_DETECTOR_FLAGS) $${AI_SLOP_DETECTOR_FLAGS_EXTRA} $*
# END # tpl.full/check.ai-slop-detector.inc.mk

SANE_DEBUG += \
	debug/gocan \

# NOTE ai-slop-detector runs in hard CI mode. Disabled; drop the noop/ prefix to enable
SANE_CHECK_MISC += \
	noop/check/ai-slop-detector \

# only the top-most template loads misc.lazy, after all other modules
ifeq (full,$(SANE_MK_TPL))

# BEGIN # misc.lazy.inc.mk
MAKEFILE_LAZY ?= true
ifeq (true,$(MAKEFILE_LAZY))
ifeq ($(MAKECMDGOALS),$(filter-out %Makefile.lazy,$(MAKECMDGOALS)))
ifeq (,$(wildcard Makefile.lazy))
$(info [DO  ] Generating Makefile.lazy...)
$(info $(shell $(MAKE_DASH_F) Makefile.lazy))
$(info [DONE])
$(info )
endif
include Makefile.lazy
endif
endif
# END # misc.lazy.inc.mk
endif
SANE_MK_INCLUDED := 1

endif

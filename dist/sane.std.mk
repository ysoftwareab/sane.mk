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

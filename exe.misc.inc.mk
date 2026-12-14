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

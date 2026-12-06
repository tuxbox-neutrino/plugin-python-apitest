PREFIX         ?= /usr/share/tuxbox/neutrino
PLUGIN_SUBDIR  ?= plugins
DESTDIR        ?=

PROGRAM_PREFIX         ?=
PROGRAM_SUFFIX         ?=
PROGRAM_TRANSFORM_NAME ?=

PLUGIN_NAME := apitest

# An absolute PLUGIN_DIR (passed from a recipe, for example) wins over
# PREFIX and PLUGIN_SUBDIR.
PLUGIN_DIR ?= $(PREFIX)/$(PLUGIN_SUBDIR)

SOURCE_DIR ?= $(CURDIR)/plugin
PLUGIN_SRC := $(SOURCE_DIR)/$(PLUGIN_NAME)
PLUGIN_PY  := $(SOURCE_DIR)/$(PLUGIN_NAME).py
PLUGIN_CFG := $(SOURCE_DIR)/$(PLUGIN_NAME).cfg

INSTALL ?= install
RM      ?= rm -f
RMR     ?= rm -rf
MKDIR   ?= install -d
PYTHON  ?= python3

all:
	@echo "Nothing to build - Python plugin"

# Neutrino finds the script by the name of its description, and the script
# finds its directory by its own name, so all three get the same name.
define compute_names
name='$(PLUGIN_NAME)'; \
name="$(PROGRAM_PREFIX)$${name}$(PROGRAM_SUFFIX)"; \
if [ -n "$(PROGRAM_TRANSFORM_NAME)" ]; then \
	name=$$(printf '%s' "$$name" | sed '$(PROGRAM_TRANSFORM_NAME)'); \
fi; \
if [ -z "$$name" ]; then \
	echo "the renaming leaves the plugin without a name" >&2; \
	exit 1; \
fi; \
py_dst="$$name.py"; \
cfg_dst="$$name.cfg"; \
dir_dst="$$name"
endef

# Files are installed one by one instead of "cp -a" so that no build host
# uid/gid ends up in a package.
install:
	@set -e; \
	$(call compute_names); \
	$(MKDIR) "$(DESTDIR)$(PLUGIN_DIR)"; \
	$(MKDIR) "$(DESTDIR)$(PLUGIN_DIR)/$$dir_dst"; \
	$(INSTALL) -m 0644 "$(PLUGIN_PY)" "$(DESTDIR)$(PLUGIN_DIR)/$$py_dst"; \
	$(INSTALL) -m 0644 "$(PLUGIN_CFG)" "$(DESTDIR)$(PLUGIN_DIR)/$$cfg_dst"; \
	$(INSTALL) -m 0644 "$(PLUGIN_SRC)/VERSION" \
		"$(DESTDIR)$(PLUGIN_DIR)/$$dir_dst/VERSION"

uninstall:
	@set -e; \
	$(call compute_names); \
	$(RM) "$(DESTDIR)$(PLUGIN_DIR)/$$py_dst"; \
	$(RM) "$(DESTDIR)$(PLUGIN_DIR)/$$cfg_dst"; \
	$(RMR) "$(DESTDIR)$(PLUGIN_DIR)/$$dir_dst"

# The plugin runs only inside Neutrino, which brings the module it imports.
# Reading the file here catches a syntax error before a build, and writes
# no bytecode beside the source. The box images run Python 3.10, so the
# file is read by that version's grammar as far as the reader can tell.
check:
	$(PYTHON) -c 'import ast, sys; ast.parse(open(sys.argv[1], encoding="utf-8").read(), sys.argv[1], feature_version=(3, 10))' "$(PLUGIN_PY)"

clean:
	@echo "Nothing to clean"

.PHONY: all install uninstall check clean

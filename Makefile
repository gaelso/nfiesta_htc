MODULES = htc

EXTENSION = htc
DATA = htc--1.0.sql \
       htc--1.0--1.1.sql

PGFILEDESC = "htc - extension for computing estimates using Horvitz-Thompson Continuous theorem"

REGRESS = install \
	  htc \
	  htc_random

PG_CONFIG = pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)

htc.o: gitversion.h

gitversion.h: .git/HEAD .git/index
	echo "const char *gitversion = \"$(shell git rev-parse HEAD)\";" > $@

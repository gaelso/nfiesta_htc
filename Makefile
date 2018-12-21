MODULES = htc

EXTENSION = htc
DATA = htc--1.0.sql
PGFILEDESC = "htc - extension for computing estimates using Horvitz-Thompson Continuous theorem"

REGRESS = install \
	  htc \
	  htc_random

PG_CONFIG = pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)

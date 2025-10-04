MODULES = htc

EXTENSION = htc
DATA = htc--1.0.sql \
       htc--1.0--1.1.sql \
       htc--1.1--1.2.sql \
       htc--1.2--2.0.sql

PGFILEDESC = "htc - extension for computing estimates using Horvitz-Thompson Continuous theorem"

PG_CONFIG = pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
BINDIR := $(shell $(PG_CONFIG) --bindir)
pg_regress := /usr/lib/postgresql/16/lib/pgxs/src/test/regress/pg_regress

installcheck:
	psql -d postgres -c "DROP DATABASE IF EXISTS contrib_regression_htc;"
	@echo "# +++ regress install-check in  +++"
	$(pg_regress) --inputdir=./ --bindir='$(BINDIR)' --dbname=contrib_regression_htc install so_version htc htc_random_data htc_random

total2p:
	psql -d postgres -c "DROP DATABASE IF EXISTS contrib_regression_htc_total2p;" -c "create database contrib_regression_htc_total2p template contrib_regression_htc;"
	@echo "# +++ regress total2p  +++"
	make installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_htc_total2p" REGRESS="fst_htc_total2p"

installcheck-all:
	make installcheck
	psql -d postgres -c "DROP DATABASE IF EXISTS contrib_regression_htc_total_2p;" -c "create database contrib_regression_htc_total_2p template contrib_regression_htc;"
	@echo "# +++ regress total2p  +++"
	make installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_htc_total_2p" REGRESS="fst_htc_total2p"

EXTRA_CLEAN = version.h
include $(PGXS)

version.h: htc.c
	echo "const char *md5version = \"$(shell md5sum htc.c | cut -d' ' -f1)\";" > version.h

htc.o: htc.c version.h

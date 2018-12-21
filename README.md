# about

PostgreSQL extension containing user-defined aggregate function implementing Horvitz-Thompson estimator for continuous populations.

# installation

## prerequisites

Instructions are valid for Debian Stretch although it should be fine with any Linux. It is also possible to compile and use in MS Windows using MSVC.

```bash
apt update && apt install -y --no-install-recommends \
    sudo make gcc
```

## compile

it is possible to compile using GCC and also MSVC

```bash
make
```

## install

this means to copy .so object, control-file, change-scripts and possibly tests into PostgreSQL directories

```bash
make install
```

## test

this step is optional, it will create DB contrib\_regression, run test from sql directory and compare results with expected directory

```bash
make installcheck
```
command needs to be run with PostgreSQL superuser (to be able to drop and recreate contrib\_regression database)

## use function from PostgreSQL

```bash
    psql -c 'create extension htc'
    psql -c 'select htc_compute(...)'
```

# further documentation

* https://wiki.postgresql.org/wiki/Regression\_test\_authoring
* http://www.postgresql.org/docs/devel/static/xfunc-c.html
* http://www.postgresql.org/docs/devel/static/extend-pgxs.html
* http://www.postgresql.org/docs/devel/static/extend-extensions.html

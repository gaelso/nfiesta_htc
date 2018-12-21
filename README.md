# about

PostgreSQL extension containing user-defined aggregate function implementing Horvitz-Thompson estimator for continuous populations.

# installation

## prerequisites

Instructions are valid for Debian Stretch although it should be fine with any Linux.
It is also possible to compile and use on MS Windows using MSVC.

We will need to instal several dependencies by command:
```bash
apt update && apt install -y --no-install-recommends \
    sudo make gcc
```
.

## obtain source-code

We can obtain source code by command: 
```bash
git clone https://gitlab.com/nfiesta/nfiesta_htc.git
```
.

## compile

Now we can launch compilation by 
```bash
cd nfiesta_htc
make
```
. It is possible to compile using GCC. For compilation on MS Windows see [MSVC](https://gitlab.com/nfiesta/nfiesta_htc/tree/master/msvc) project.

## install

Installation itself is done by command
```bash
make install
```
. The command will copy .so object, control-file, change-scripts and possibly tests into PostgreSQL directories.

## test

You can run regression tests by
```bash
make installcheck
```
. This step is optional, it will create DB contrib\_regression, 
run test from sql directory and compare results with expected directory.
Command needs to be run with PostgreSQL superuser (to be able to drop and recreate contrib\_regression database).

## use function from PostgreSQL

Last step is to create DB objects inside you running DB. You can do it by command: 
```bash
    psql -c 'create extension htc;'
```
. It will create function "htc_compute".

# further documentation

* see regression tests in [htc.sql](https://gitlab.com/nfiesta/nfiesta_htc/blob/master/sql/htc.sql) and [htc_random.sql](https://gitlab.com/nfiesta/nfiesta_htc/blob/master/sql/htc_random.sql)

* https://wiki.postgresql.org/wiki/Regression_test_authoring
* http://www.postgresql.org/docs/devel/static/xfunc-c.html
* http://www.postgresql.org/docs/devel/static/extend-pgxs.html
* http://www.postgresql.org/docs/devel/static/extend-extensions.html

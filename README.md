# about

PostgreSQL extension containing user-defined aggregate function implementing Horvitz-Thompson estimator for continuous populations.

# installation

## prerequisites

Instructions are valid for Debian Stretch although it should be fine with any Linux.
See [Dockerfile example](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L19).

We will need to instal several dependencies by commands:
```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt update && sudo apt install -y --no-install-recommends wget gnupg ca-certificates

# add pgdg repository
sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt/ stretch-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
wget --quiet --no-check-certificate https://www.postgresql.org/media/keys/ACCC4CF8.asc
sudo apt-key add ACCC4CF8.asc

sudo apt update && sudo apt install -y --no-install-recommends \
    openssh-server sudo make gcc git

# install postgres & postgis
sudo apt install -y --no-install-recommends postgresql-11 postgresql-contrib-11 \
    postgresql-11-postgis-2.5 postgresql-11-postgis-2.5-scripts \
    postgresql-server-dev-11 \
    postgresql-plpython3-11 python3-numpy \
    python3-psycopg2 \
    && sudo apt-get clean

sudo service postgresql status
sudo service postgresql start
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
sudo make install
```
. The command will copy .so object, control-file, change-scripts and possibly tests into PostgreSQL directories.

## test

It is necessary to create DB user (preferably with same name as Linux user to bypass password provision)

```bash
sudo su - postgres
psql -c 'create user ... with superuser;'
```

finally you can run regression tests by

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

## update

```bash
git pull
sudo make install
psql -c 'alter extension htc update to ...;'
```

# further documentation

* see regression tests in [htc.sql](https://gitlab.com/nfiesta/nfiesta_htc/blob/master/sql/htc.sql) and [htc_random.sql](https://gitlab.com/nfiesta/nfiesta_htc/blob/master/sql/htc_random.sql)

* https://wiki.postgresql.org/wiki/Regression_test_authoring
* http://www.postgresql.org/docs/devel/static/xfunc-c.html
* http://www.postgresql.org/docs/devel/static/extend-pgxs.html
* http://www.postgresql.org/docs/devel/static/extend-extensions.html

#!/bin/bash
#
# provision.sh - PostgreSQL extension setup script
# This script sets up the environment for the htc extension
#

set -e  # Exit on any error

echo "Starting htc extension provisioning..."

# Set locale to avoid perl warnings
export LC_ALL=C
export LANG=C
# Set locale for the entire session
echo "export LC_ALL=C" >> ~/.bashrc
echo "export LANG=C" >> ~/.bashrc

# Update packages and install dependencies
sudo apt update
# Update packages and install dependencies
sudo apt update
sudo apt install -y python3-numpy python3-scipy postgresql-plpython3-16 locales
# Generate C locale 
sudo locale-gen C

# Configure PostgreSQL - install locales and reinitialize with UTF-8
echo "Configuring PostgreSQL..."

# Install and generate locales first
sudo apt-get update -qq
sudo apt-get install -y locales
# Uncomment en_US.UTF-8 in locale.gen
sudo sed -i 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
sudo locale-gen
# Set environment locale without update-locale (which can fail)
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Stop PostgreSQL service
sudo service postgresql stop

# Remove old database cluster - force complete cleanup
sudo rm -rf /var/lib/postgresql/16/main
sudo rm -rf /var/lib/postgresql/16/main.*
sudo mkdir -p /var/lib/postgresql/16
sudo mkdir -p /var/lib/postgresql/16/main
sudo chown -R postgres:postgres /var/lib/postgresql/16

# Initialize new database cluster with UTF-8 locale
sudo -u postgres /usr/lib/postgresql/16/bin/initdb --locale=en_US.UTF-8 --encoding=UTF8 --auth=trust -D /var/lib/postgresql/16/main

# Ensure config uses the new data directory
sudo sed -i "s|data_directory = '.*'|data_directory = '/var/lib/postgresql/16/main'|" /etc/postgresql/16/main/postgresql.conf

# Add vagrant user to pg_hba.conf for network access
sudo sed -i "/host    all             all             127.0.0.1\/32            scram-sha-256/ a host    all             vagrant         172.0.0.0\/8              scram-sha-256" /etc/postgresql/16/main/pg_hba.conf

# Restart PostgreSQL to apply configuration
echo "Restarting PostgreSQL..."
sudo service postgresql restart

# Create database users and roles
echo "Creating database users and roles..."
sudo -u postgres psql -c "CREATE USER vagrant SUPERUSER;"
sudo -u postgres psql -c "ALTER USER vagrant WITH PASSWORD 'vagrant';"
sudo -u postgres psql -c "CREATE ROLE adm_nfiesta; CREATE ROLE app_nfiesta; CREATE ROLE app_nfiesta_mng; GRANT app_nfiesta TO app_nfiesta_mng;"

# Create vagrant role from SQL file
sudo -u postgres psql -f sql/create_vagrant_role.sql

# Install extension
echo "Installing htc extension..."
sudo make install

# Create extension in database
echo "Creating plpython3u extension..."
sudo -u postgres psql -d postgres -c "CREATE EXTENSION IF NOT EXISTS plpython3u;"
echo "Creating htc extension..."
sudo -u postgres psql -d postgres -c "CREATE EXTENSION IF NOT EXISTS htc;"

echo "htc extension provisioning completed successfully."

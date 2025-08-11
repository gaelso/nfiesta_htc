sudo apt update
sudo apt install python3-numpy python3-scipy
sudo -u postgres psql -f sql/create_vagrant_role.sql;

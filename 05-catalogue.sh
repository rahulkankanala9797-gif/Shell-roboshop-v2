#!/bin/bash
app_name=catalogue
source ./common.sh

check_root

app_setup
nodejs_setup
systemd_setup

cp "$script_dir/mongo.repo" /etc/yum.repos.d/mongo.repo &>> $logs_file
validate $? "Adding Mongo repo"

dnf install mongodb-mongosh -y &>> $logs_file
validate $? "Installing mongodb"

product_count=$(mongosh --host "mongodb.$domain_name" --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()' 2>> "$logs_file" ) 
validate $? "connecting to mongodb"

if [ "$product_count" -ne 0 ]; then
   mongosh --host "mongodb."$domain_name" </app/db/master-data.js"
   validate $? "Loading products"
else 
   echo -e "$(timestamp) [INFO] products are already loaded...${Y}SKIPPING${N}"
fi

restart
total_time

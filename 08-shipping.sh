#!/bin/bash

app_name="shipping"
source ./common.sh

check_root

app_setup
java_setup
systemd_setup

dnf install mysql -y &>> $logs_file
validate $? "Installing mysql client"

count=$(mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 -N -B -e "SELECT COUNT(*) FROM cities.cities;" 2>> $logs_file)
if [ -z "$count" ] || [ "$count" -eq 0 ]; then
    mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/master-data.sql &>> $logs_file
    validate $? "Loading master data"
else
    echo -e "$(timestamp) [INFO] Master data already loaded.. ${Y}SKIPPING${N}" | tee -a $logs_file
fi

mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/app-user.sql &>> $logs_file
validate $? "Creating app user"

restart
total_time

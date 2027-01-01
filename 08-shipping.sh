#!/bin/bash

app_name="shipping"
source ./common.sh

check_root

app_setup
java_setup
systemd_setup

dnf install mysql -y &>> $logs_file
validate $? "Installing mysql client"

mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/app-user.sql &>> $logs_file
validate $? "Creating shipping database user"

mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 -e "use cities" &>> $logs_file
if [ $? -ne 0 ]; then
    mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/schema.sql &>> $logs_file
    validate $? "Loading schema"

    mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/master-data.sql &>> $logs_file
    validate $? "Loading master data"
else
    echo -e "$(timestamp) [INFO] Shipping data is already loaded...${Y}SKIPPING${N}" | tee -a $logs_file
fi

restart
total_time

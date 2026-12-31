#!/bin/bash

source ./common.sh
check_root

dnf module enable mysql:8.4 -y &>> $logs_file
dnf install mysql-server -y &>> $logs_file
validate $? "Installing Mysql"

systemctl enable mysqld
systemctl start mysqld
validate $? "Enabled and started Mysql"

mysql_secure_installation --set-root-pass 'RoboShop@1'
validate $? "Setup Mysql root password"

total_time

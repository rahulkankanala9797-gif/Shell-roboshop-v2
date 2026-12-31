#!/bin/bash

source ./common.sh
check_root

cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo

validate $?  "Adding Rabbitmq repo"

dnf install erlang rabbitmq-server -y &>> $logs_file
validate $? "Installing Rabbitmq"

systemctl enable rabbitmq-server &>> $logs_file
systemctl start rabbitmq-server &>> $logs_file
validate $? "Enabled and Started rabbitmq"

rabbitmqctl list_users | grep -qw "roboshop"
if [ $? -ne 0 ]; then
    rabbitmqctl add_user roboshop roboshop123 &>> $logs_file
    validate $? "Creating rabbitmq user for roboshop"
else
    echo -e "${timestamp} [INFO] rabbitmq user already exists...${Y}Skipping${N}"
fi    

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*" &>> $logs_file
validate $? "Created rabbitmq user"

total_time

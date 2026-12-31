#!/bin/bash

source ./common.sh 

check_root

cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "Adding mongo repo"

dnf install mongodb-org -y &>>logs_file
validate $? "Install MongoDB"

systemctl enable mongod &>>logs_file
systemctl start mongod &>>logs_file
validate $? "Enable and Start MongoDB"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
validate $? "updated the remotehost"

systemctl restart mongod
validate $? "Restarting MONGODB"
 
total_time
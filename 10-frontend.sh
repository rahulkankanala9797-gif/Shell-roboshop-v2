#!/bin/bash

source ./common.sh
script_dir=$(dirname "$(realpath "$0")" )
domain_name="daws92ss.online"
check_root

dnf module disable nginx -y &>> $logs_file
dnf module enable nginx:1.26 -y &>> $logs_file
dnf install nginx -y &>> $logs_file
validate $? "Installing nginx"

systemctl enable nginx &>> $logs_file
systemctl start nginx &>> $logs_file
validate $? "Enabled and start nginx"

rm -rf /usr/share/nginx/html/* &>> $logs_file
validate $? "Removing default file"

curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip
validate $? "creating a frontend"

cd /usr/share/nginx/html
unzip /tmp/frontend.zip &>> $logs_file
validate $? "unzipped frontend"

sed -i "s/Domain_Name/$domain_name/g" "$script_dir/roboshop.config" 
cp "$script_dir/roboshop.config" /etc/nginx/default.d/roboshop.conf
validate $? "copied roboshop config"

nginx -t &>> $logs_file
validate $? ""
systemctl restart nginx &>> $logs_file

total_time

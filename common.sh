#!/bin/bash

user_id=$(id -u)
logs_floder="/var/log/roboshop"
logs_file="${logs_floder}/${0}.logs"
script_dir=$(dirname "$(realpath "$0")" )
domain_name="daws92ss.online"

R="\e[32m"
G="\e[33m"
Y="\e[34m"
N="\e[0m"

check_root(){
    if [ $user_id -ne 0 ]; then
       echo "Please run this script with the sudo access"
       exit
    fi
}

mkdir -p $logs_floder
timestamp(){
    date "+%F %T"
}
echo "$(timestamp) [INFO] === Script Started Execution ===" | tee -a $logs_file

validate(){
   if [ $1 -ne 0 ]; then
      echo -e "${2}...${R}failed${N}" | tee -a $logs_file
      exit 1
    else 
      echo -e "${2}...${G}success${N}" | tee -a $logs_file
    fi
}

nodejs_setup(){
    dnf module disable nodejs -y &>> $logs_file
    dnf module enable nodejs:24 -y &>> $logs_file
    dnf install nodejs -y &>> $logs_file
    validate $? "Installing the nodejs"
    npm install &>> $logs_file
    validate $? "installing dependencies"
}

app_setup(){
    id roboshop &>> $logs_file
    if [ $? -ne 0 ]; then
       useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
       validate $? "Creating a user to roboshop"
    else 
       echo -e "$(timestamp) [INFO] System user roboshop already exists..${Y}SKIPPING${N}"
    fi

   rm -rf /app
   validate $? "Removing old code"

   mkdir -p /app
   validate $? "creating app directory"

   curl -L -o /tmp/$app_name.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/$app_name-v4.zip
   validate $? "creating a $app_name"

   cd /app
   unzip /tmp/$app_name.zip &>> $logs_file
   validate $? "unzipped $app_name"
}

systemd_setup(){
    sed -i "s/Domain_Name/$domain_name/g" "$script_dir/$app_name.service" 
    cp "$script_dir/$app_name.service" /etc/systemd/system/$app_name.service &>> $logs_file

    systemctl daemon-reload &>> $logs_file
    systemctl enable $app_name &>> $logs_file
    systemctl start $app_name &>> $logs_file
    validate $? "Enabled and started $app_name"
}

restart(){
    systemctl restart $app_name
    validate $? "Restarted $app_name"
}

total_time(){
    echo "$(timestamp) [INFO] Script completed in $SECONDS seconds" | tee -a $logs_file
    echo "$(timestamp) [INFO] === Script Ended Execution =======" | tee -a $logs_file
}
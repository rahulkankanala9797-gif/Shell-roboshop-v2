#!/bin/bash

user_id=$(id -u)
logs_floder="/var/log/roboshop"
logs_file="${logs_floder}/${0}.logs"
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

total_time(){
    echo "$(timestamp) [INFO] Script completed in $SECONDS seconds" | tee -a $logs_file
    echo "$(timestamp) [INFO] === Script Ended Execution =======" | tee -a $logs_file
}
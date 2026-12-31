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

java_setup(){
    dnf module enable maven:3.9 -y &>> $logs_file
    dnf install maven java-25-openjdk-devel -y &>> $logs_file
    validate $? "Installing Java and Maven"

    alternatives --set java "/usr/lib/jvm/java-25-openjdk/bin/java"
    validate $? "Setting java 25 as defaylt java version"

    echo "export JAVA_HOME=$(dirname $(dirname $(readlink -f /usr/bin/java)))" > /etc/profile.d/java.sh
    source /etc/profile.d/java.sh
    echo $JAVA_HOME
    validate $? "Setting java home for maven"

    mvn clean package &>> $logs_file
    validate $? "installing dependencies"

    mv target/shipping.jar shipping.jar
    validate $? "Moving shipping.jar file"
}

Python_setup(){
    dnf install python3.14 python3.14-pip -y &>> $logs_file
    validate $? "Python Installed"

    python3.14 -m venv /app/.venv &>> $logs_file
    validate $? "Creating virtual environment"

    /app/.venv/bin/pip install -r requirements.txt &>> $logs_file
    validate $? "Install dependencies"   
}

nginx_setup(){
    dnf module disable nginx -y &>> $logs_file
    dnf module enable nginx:1.26 -y &>> $logs_file
    dnf install nginx -y &>> $logs_file
    validate $? "Installing nginx"

    systemctl enable nginx &>> $logs_file
    systemctl start nginx &>> $logs_file
    validate $? "Enabled and start nginx"

    nginx -t &>> $logs_file
    validate $? ""
    systemctl restart nginx &>> $logs_file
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
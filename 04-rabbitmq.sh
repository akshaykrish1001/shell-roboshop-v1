#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
    echo "Please run this script with sudo access.."
    exit 1
fi

mkdir -p $logs_folder

timestamp(){
    date "+ %F %T"
}

echo "Script started execution at $(date +"%F %T")" &>> $logs_file

validate(){
    if [ $1 -ne 0 ]; then
        echo -e "$(timestamp) [error]${2}..${R}FAILED${N}" | tee -a $logs_file
        exit 1
    else
        echo -e "$(timestamp) [INFO]${2}..${G}SUCCESS${N}" | tee -a $logs_file
    fi
}

cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo

dnf install erlang rabbitmq-server -y &>>$logs_file
validate $? "installing rabbitmq"

systemctl enable rabbitmq-server &>> $logs_file
systemctl start rabbitmq-server
validate $? "enable and start"

rabbitmqctl add_user roboshop roboshop123 &>> $logs_file
validate $? "user"

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*"
validate $? "set permissions"



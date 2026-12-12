#!/bin/bash

# Variables

USER=$(id -u)
TIMESTAMP=$(date +%F-%H-%M)
SCRIPTNAME=$(echo $0 | cut -d '.' -f1)
LOGFILE="/tmp/logs/$SCRIPTNAME-$TIMESTAMP-Server.log"
R=$(echo -e "\e[31m")
G=$(echo -e "\e[32m")
Y=$(echo -e "\e[33m")
N=$(echo -e "\e[0m")


# Functions

VALIDATE () {
    if [ $1 -ne 0 ]
    then
        echo "$2 is $R Failed $N"
        exit 1
    else
        echo "$2 is $G Succeed $N"
    fi
}


#Checking Sudo access

if [ $USER -ne 0 ] &>>$LOGFILE
then
    echo "Please run this script with root access"
    exit 1
else
    echo "Script Running"
fi

# Creating Logs directory

if mkdir -p /tmp/logs &>>$LOGFILE
then
    echo "Logs Directory created in tmp location"
else
    echo "Logs directory already existed in tmp location"
fi

# Setting up mysql root password

echo "Please enter root password" &>>$LOGFILE

read -p "Enter Password: " mysql_root_password

# Installing MySql server

dnf install mysql-server -y &>>$LOGFILE
VALIDATE $? "Installing mysql-server"

# Enabling Mysql service

systemctl enable mysqld &>>$LOGFILE
VALIDATE $? "Enabling mysql service"

# Starting Mysql service

systemctl start mysqld &>>$LOGFILE
VALIDATE $? "Starting mysql service"

# Changing default root password of mysql

mysql_secure_installation --set-root-pass $mysql_root_password &>>$LOGFILE
VALIDATE $? "Setting mysql root password"

echo "$G Setting up DB Server Completed $N"
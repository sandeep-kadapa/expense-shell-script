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
    do
        if [ $1 -ne 0 ]
        then
            echo "$2 is $R Failed $N"
            exit 1
        else
            echo "$2 is $G Succeed $N"
        fi
    done
}


#Checking Sudo access

if [ $USER -ne 0 ]
then
    echo "Please run this script with root access"
    exit 1
else
    echo "Script Running"
fi

# Creating Logs directory

if mkdir -p /tmp/logs
then
    echo "Logs Directory created in tmp location"
else
    echo "Logs directory already existed in tmp location"
fi

# Setting up mysql root password

echo "Please enter root password"

read -p "Enter Password: " mysql_root_password

# Installing MySql server

dnf install mysql-server -y
VALIDATE $? "Installing mysql-server"

# Enabling Mysql service

systemctl enable mysqld
VALIDATE $? "Enabling mysql service"

# Starting Mysql service

systemctl start mysqld
VALIDATE $? "Starting mysql service"

# Changing default root password of mysql

mysql_secure_installation --set-root-pass $mysql_root_password
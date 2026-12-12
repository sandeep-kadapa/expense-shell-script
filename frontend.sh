#!/bin/bash

USER=$(id -u)
TIMESTAMP=$(date +%F-%H-%M)
SCRIPTNAME=$(echo $0 | cut -d '.' -f1)
LOGFILE="/tmp/logs/$SCRIPTNAME-$TIMESTAMP-server.log"
R=$(echo -e "\e[31m")
G=$(echo -e "\e[32m")
Y=$(echo -e "\e[33m")
N=$(echo -e "\e[0m")

VALIDATE () {
    if [ $1 -ne 0 ]
    then
        echo "$2 is $R FAILED $N"
        exit 1
    else
        echo "$2 is $G SUCCEED $N"
    fi
}

if [ $USER -ne 0 ]
then
    echo "Please run this script with root access"
else
    echo "Script Running"
fi

dnf install nginx -y &>>$LOGFILE
VALIDATE $? "Installing nginx"

systemctl enable nginx &>>$LOGFILE
VALIDATE $? "Enabling nginx service"

systemctl start nginx
VALIDATE $? "Starting nginx"

rm -rf /usr/share/nginx/html/*
VALIDATE $? "removing default content from nginx html"

curl -o /tmp/frontend.zip https://expense-builds.s3.us-east-1.amazonaws.com/expense-frontend-v2.zip
VALIDATE $? "Downloading frontend code"

cd /usr/share/nginx/html
VALIDATE $? "Change directory to nginx html location"

unzip /tmp/frontend.zip
VALIDATE $? "Unzipping frontend code"

cp /home/ec2-user/expense-shell-script/expense.conf /etc/nginx/default.d/expense.conf
VALIDATE $? "Copying frontend configuration file"

systemctl restart nginx
VALIDATE $? "Restarting nginx service"

echo "Frontend configuration completed"
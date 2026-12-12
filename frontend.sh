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
    exit 1
else
    echo "Script Running"
fi

mkdir -p /tmp/logs

dnf install nginx -y &>>$LOGFILE
VALIDATE $? "Installing nginx"

systemctl enable nginx &>>$LOGFILE
VALIDATE $? "Enabling nginx service"

systemctl start nginx &>>$LOGFILE
VALIDATE $? "Starting nginx"

rm -rf /usr/share/nginx/html/* &>>$LOGFILE
VALIDATE $? "removing default content from nginx html"

curl -o /tmp/frontend.zip https://expense-builds.s3.us-east-1.amazonaws.com/expense-frontend-v2.zip &>>$LOGFILE
VALIDATE $? "Downloading frontend code"

cd /usr/share/nginx/html &>>$LOGFILE
VALIDATE $? "Change directory to nginx html location"

unzip /tmp/frontend.zip &>>$LOGFILE
VALIDATE $? "Unzipping frontend code"

cp /home/ec2-user/expense-shell-script/expense.conf /etc/nginx/default.d/expense.conf  &>>$LOGFILE
VALIDATE $? "Copying frontend configuration file"

systemctl restart nginx &>>$LOGFILE
VALIDATE $? "Restarting nginx service"

echo "Frontend configuration completed"
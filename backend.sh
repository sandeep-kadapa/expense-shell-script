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


dnf install nodejs -y &>>$LOGFILE
VALIDATE $? "Installing Nodejs"

if useradd expense || id "expense"
then
    echo "Expense user $G created $N"
else
    echo "Unable to create Expense user"
    exit 1
fi

mkdir -p /app &>>$LOGFILE
VALIDATE $? "Creating App directory"

curl -o /tmp/backend.zip https://expense-builds.s3.us-east-1.amazonaws.com/expense-backend-v2.zip
VALIDATE $? "Downloading backend code"

cd /app

unzip /tmp/backend.zip &>>$LOGFILE
VALIDATE $? "Unzipping backend code"

cd /app

npm install &>>$LOGFILE
VALIDATE $? "Installing npm dependencies"

cp /home/ec2-user/expense-shell-script/backend.service /etc/systemd/system/backend.service
VALIDATE $? "Copying Backend service file to systemd"

systemctl daemon-reload &>>$LOGFILE
VALIDATE $? "reload service"

systemctl start backend &>>$LOGFILE
VALIDATE $? "Starting backend service"

systemctl enable backend &>>$LOGFILE
VALIDATE $? "Enabling backend service"

dnf install mysql -y &>>$LOGFILE
VALIDATE $? "Installing mysql client"

echo "Enter mysql root Password" &>>$LOGFILE
read -p "Enter Password: " mysql_root_Password

mysql -h db.sandeepkadapa.online -uroot -p$mysql_root_Password < /app/schema/backend.sql
VALIDATE $? "Load Schema to mysql"

systemctl restart backend &>>$LOGFILE
VALIDATE $? "Restarting backend service"

echo "Backend setup completed"
#!/bin/bash

USERID=$(id -u)
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

LOGS_FOLDER="/var/log/shell-roboshop"
SCRIPT_NAME=$( echo $0 | cut -d "." -f1 )
SCRIPT_DIR=$PWD
MONGODB_HOST=mongodb.daws86.fun
LOG_FILE="$LOGS_FOLDER/$SCRIPT_NAME.log" # /var/log/shell-script/16-logs.log

mkdir -p $LOGS_FOLDER
echo "Script started executed at: $(date)" | tee -a $LOG_FILE

if [ $USERID -ne 0 ]; then
    echo "ERROR:: Please run this script with root privelege"
    exit 1 # failure is other than 0
fi

VALIDATE(){ # functions receive inputs through args just like shell script args
    if [ $1 -ne 0 ]; then
        echo -e "$2 ... $R FAILURE $N" | tee -a $LOG_FILE
        exit 1
    else
        echo -e "$2 ... $G SUCCESS $N" | tee -a $LOG_FILE
    fi
}


dnf module disable nodejs -y &>>$LOG_FILE
VALIDATE $? "disabling nodejs"
dnf module enable nodejs:20 -y &>>$LOG_FILE
VALIDATE $? "enabling nodejs:20"
dnf install nodejs -y &>>$LOG_FILE
VALIDATE $? "installing nodejs"

id roboshop &>>$LOG_FILE
if [ $? -ne 0 ]; then
   useradd --system --home /app --shell /sbin/nologin --commnet "roboshop system user" roboshop &>>$LOG_FILE
   VALIDATE $? "creating roboshop user"
else
    echo -e "User already exist ... $Y SKIPPING $N"
fi      

mkdir -p /app
VALIDATE $? "creating application directory"

curl -o /tmp/cart.zip https://roboshop-artifacts.s3.amazonaws.com/cart-v3.zip &>>$LOG_FILE
VALIDATE $? "Downloading cart application"

cd /app
VALIDATE $? "Changing directory"

rm -rf /app/*
VALIDATE $? "removing exist code"

unzip /tmp/cart.zip &>>$LOG_FILE
VALIDATE $? "unzip cart"

npm install &>>$LOG_FILE
VALIDATE $? "installing nodejs dependencies"        

cp $SCRIPT_DIR/cart.service /etc/systemd/system/cart.service 
VALIDATE $? "copy systemctl service"

systemctl daemon-reload 
systemctl enable cart &>>$LOG_FILE
VALIDATE $? "enabling cart "

systemctl restart cart
VALIDATE $? "restarting cart"


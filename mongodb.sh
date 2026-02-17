#!/bin/bash

USERID=$( id -u )
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

LOGS_FOLDER="/var/log/shell-script"
SCRIPT_NAME=$( echo $0 | cut -d "." -f1 )
LOG_FILE="$LOGS_FOLDER/$SCRIPT_NAME.log" # /var/log/shell-script/mongodb.log

mkdir -p $LOGS_FOLDER
echo "Script started executed at: $(date)" | tee -a $LOG_FILE

if  [ $USERID -ne 0 ]; then 
   echo -e "Error :: please run this script with root privileges $N"
   exit 1
fi

VALIDATE(){
    if [ $1 -ne 0 ]; then 
         echo -e "installing $2 ….. $R FAILURE $N" | tee -a  $LOG_FILE
         exit 1
    else 
         echo -e " installing $2 …. $G SUCCESS $N" | tee -a $LOG_FILE
    fi
}

cp mongodb.repo /etc/yum.repos.d/mongo.repo 
VALIDATE $? "copying mongodb repo file"

dnf install mongodb-org -y &>>$LOG_FILE
VALIDATE $? "installing mongodb server"

systemctl enable mongodb &>>$LOG_FILE
VALIDATE $? "enabling mongodb service"

systemctl start mongodb &>>$LOG_FILE
VALIDATE $? "starting mongodb "

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
VALIDATE $? "allowing remote connection to mongodb"

systemctl restart mongod 
VALIDATE $? "restarting mongodb "


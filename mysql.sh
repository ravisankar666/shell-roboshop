#!/bin/bash

USERID=$( id -u )
R="\e[31m"
G="\e[32m"
y="\e[33m"
N="\e[0m"

LOG_FOLDER="/var/log/shell-script"
SCRIPT_NAME=$( echo $0 | cut -d "." -f1 )
LOG-FILE="$LOG_FOLDER/$SCRIPT_NAME.log"
START_TIME=$(date)
mkdir -p $LOG_FOLDER
echo "Script started execouted at : $(date) " | tee -a $LOG_FILE

if [ $USERID -ne 0 ]; then
     echo -e "$R Error: Please run this script with root privilege $N"
     exit 1
fi

VALIDATE(){
    if [ $1 -ne 0 ]; then
        echo -e "Installing $2 ... $R FAILURE $N" | tee -a $LOG_FILE
        exit 1
    else  
        echo -e "Installing $2 ... $G SUCCESS $N" | tee -a $LOG_FILE
    fi

}

dnf install mysql -y &>>$LOG_FILE
VATIDATE $? "INstalling MYSQL server"
systemctl enable mysqld &>>$LOG_FILE
VALIDATE $? "ENABLING  mysql service"
systemctl start mysqls  &>>$LOG_FILE
VALIDATE $? "Starting mysql service"


mysql_secure_installation  -set-root-pass RoboShop@1 &>>$LOG_FILE
VALIDATE $? "Setting up root password"

END_TIME=$(date +%s)
TOTAL_TIME=$(( $END_TIME - $START_TIME ))
echo -e "Script executed in :: $Y $TOTAL_TIME Seconds $N"


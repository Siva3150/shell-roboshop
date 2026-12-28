#!/bin/bash  

USERID=$(id -u)
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

LOGS_FOLDER="/var/log/shell-roboshop"
SCRIPT_NAME=$( echo $0 | cut -d "." -f1 )
LOG_FILE="$LOGS_FOLDER/$SCRIPT_NAME.log" #/var/log/shellscript/18-logs.log 
START_TIME=$(date +%s)
SCRIPT_DIR=$PWD 

mkdir -p $LOGS_FOLDER
echo "Script started excuted at: $(date)" |  tee -a $LOG_FILE

if [ $USERID -ne 0 ]; then 
  echo "ERROR: please run this script with root access" 
  exit 1 # failure is other than 0
fi 

VALIDATE(){ # functions receive inputs through args just like shell script args

if [ $1 -ne 0 ]; then 
  echo -e "installing $2 is $R failure $N" | tee -a $LOG_FILE
  exit 1 # failure is other than 0
else 
  echo -e "installing $2 is $G success $N" | tee -a $LOG_FILE
fi 

}

dnf module enable mysql:8.4 -y &>>$LOG_FILE 
VALIDATE $? "Enabling mysql-8.4"

dnf install mysql-server -y &>>$LOG_FILE 
VALIDATE $? "Installing mysql"

systemctl enable mysqld &>>$LOG_FILE 
VALIDATE $? "Enabling mysql"

systemctl start mysqld &>>$LOG_FILE 
VALIDATE $? "Starting mysql"

mysql_secure_installation --set-root-pass RoboShop@1 &>>$LOG_FILE 
VALIDATE $? "Setting root password"


END_TIME=$(date +%s)
TOTAL_TIME=$(( $END_TIME - $START_TIME ))
echo -e "Script executed in: $Y $TOTAL_TIME Seconds $N"
#!/bin/bash  

set -euo pipefail

trap 'echo "There is an error in $LINENO, Command is: $BASH_COMMAND"' ERR

USERID=$(id -u)
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

LOGS_FOLDER="/var/log/shell-roboshop"
SCRIPT_NAME=$( echo $0 | cut -d "." -f1 )
SCRIPT_DIR=$PWD 
domain_name="sivadevops.fun"
MONGODB_HOST="mongodb.sivadevops.fun"
LOG_FILE="$LOGS_FOLDER/$SCRIPT_NAME.log" #/var/log/shellscript/18-logs.log 

mkdir -p $LOGS_FOLDER
echo "Script started excuted at: $(date)" |  tee -a $LOG_FILE

timestamp(){
    date "+%F %T" 
}

if [ $USERID -ne 0 ]; then 
  echo "ERROR: please run this script with root access" 
  exit 1 # failure is other than 0
fi 

VALIDATE(){ # functions receive inputs through args just like shell script args

if [ $1 -ne 0 ]; then 
  echo -e " $2 is $R failure $N" | tee -a $LOG_FILE
  exit 1 # failure is other than 0
else 
  echo -e " $2 is $G success $N" | tee -a $LOG_FILE
fi 

}

#echo "$(timestamp) [INFO] ==== Script started Execution =====" | tee -a $logs_file

##### Node JS #######

dnf module disable nodejs -y &>>$LOG_FILE
dnf module enable nodejs:20 -y  &>>$LOG_FILE
dnf install nodejs -y &>>$LOG_FILE
echo -e "Installing NodeJS 20 ... $G SUCCESS $N"

id roboshop &>>LOG_FILE
if [ $? -ne 0 ]; then 
  useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>LOG_FILE
  VALIDATE $? "Creating System User" 
else 
  echo -e "System user already exists... $Y Skipping $N"
fi 

mkdir -p /app
curl -o /tmp/catalogue.zip https://roboshop-artifacts.s3.amazonaws.com/catalogue-v3.zip &>>$LOG_FILE
cd /app 
rm -rf /app/*
unzip /tmp/catalogue.zip &>>$LOG_FILE
npm install &>>$LOG_FILE
cp $SCRIPT_DIR/catalogue.service /etc/systemd/system/catalogue.service
systemctl daemon-reload
systemctl enable catalogue &>>$LOG_FILE
echo -e "Catalogue application setup ... $G SUCCESS $N"


cp $SCRIPT_DIR/mongo.repo /etc/yum.repos.d/mongo.repo
dnf install mongodb-mongoshhh -y &>>LOG_FILE


product_count=$(mongosh --host "$MONGODB_HOST" --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()' 2>> "$LOG_FILE")

if [ $product_count -eq 0 ]; then 
   mongosh --host $MONGODB_HOST </app/db/master-data.js &>>LOG_FILE
   VALIDATE $? "Loading Catalogue products"
else 
   echo -e "$(timestamp) [INFO] Catalogue products are already loaded ... $Y Skipping $N"
fi 

systemctl restart catalogue 


echo "Script ended executed at: $(date)" |  tee -a $LOG_FILE
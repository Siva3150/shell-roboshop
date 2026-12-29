#!/bin/bash  

USERID=$(id -u)
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

LOGS_FOLDER="/var/log/shell-roboshop"
SCRIPT_NAME=$( echo $0 | cut -d "." -f1 )
SCRIPT_DIR=$PWD 
domain_name="sivadevops.fun"
USER_HOST="user.sivadevops.fun"
LOG_FILE="$LOGS_FOLDER/$SCRIPT_NAME.log" #/var/log/shellscript/18-logs.log 
START_TIME=$(date +%s)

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

dnf module disable nginx -y &>>LOG_FILE
VALIDATE $? "Disabling nginx"

dnf module enable nginx:1.26 -y &>>LOG_FILE
VALIDATE $? "Enabling Nginx-1.26"

dnf install nginx -y &>>LOG_FILE
VALIDATE $? "Installing nginx"

systemctl enable nginx &>>LOG_FILE
VALIDATE $? "Enabling nginx"

systemctl start nginx &>>LOG_FILE
VALIDATE $? "Starting nginx"

rm -rf /usr/share/nginx/html/*  &>>LOG_FILE
VALIDATE $? "Removing default nginx content" 

curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip &>>LOG_FILE
VALIDATE $? "Downloading frontend code"


cd /usr/share/nginx/html &>>LOG_FILE
VALIDATE $? "Going to html directory"


unzip /tmp/frontend.zip &>>LOG_FILE
VALIDATE $? "Unzipping frontend code"

cp $SCRIPT_DIR/roboshop.conf /etc/nginx/default.d/roboshop.conf &>>LOG_FILE
VALIDATE $? "Copied roboshop configuration file"

nginx -t &>> $logs_file
validate $? "Nginx Configuration"

systemctl restart nginx &>>LOG_FILE
VALIDATE $? "Restarting nginx"

END_TIME=$(date +%s)
TOTAL_TIME=$(( $END_TIME - $START_TIME ))
echo "Script ended executed at: $(date)" |  tee -a $LOG_FILE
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
MONGODB_HOST="mongodb.sivadevops.fun"
LOG_FILE="$LOGS_FOLDER/$SCRIPT_NAME.log" #/var/log/shellscript/18-logs.log 
START_TIME=$( date +%s)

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

dnf module disable nodejs -y &>>LOG_FILE
VALIDATE $? "Disabling NodeJS"

dnf module enable nodejs:24 -y &>>LOG_FILE
VALIDATE $? "Enabling NodeJS 24"

dnf install nodejs -y &>>LOG_FILE
VALIDATE $? "Installing NodeJS"

id roboshop &>>LOG_FILE
if [ $? -ne 0 ]; then 
  useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>LOG_FILE
  VALIDATE $? "Creating System User" 
else 
  echo -e "System user already exists... $Y Skipping $N"
fi 

mkdir -p /app
VALIDATE $? "Creating app directory"

curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip &>>LOG_FILE
VALIDATE $? "Downloading Catalogue Code"

cd /app
VALIDATE $? "Changing to app directory"

rm -rf /app/* &>>LOG_FILE
VALIDATE $? "Removing existing code"

unzip /tmp/catalogue.zip &>>LOG_FILE
VALIDATE $? "Unzip catalogue code"

npm install &>>LOG_FILE
VALIDATE $? "Installing Dependencies"

cp $SCRIPT_DIR/catalogue.service /etc/systemd/system/catalogue.service &>>LOG_FILE
VALIDATE $? "Copying systemctl service"

systemctl daemon-reload &>>LOG_FILE
VALIDATE $? "System Daemon-reload"

systemctl enable catalogue &>>LOG_FILE
systemctl start catalogue &>>LOG_FILE
VALIDATE $? "Enable and start catalogue"

cp $SCRIPT_DIR/mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Copying mongo repo"

dnf install mongodb-mongosh -y &>>LOG_FILE
VALIDATE $? "Installing MongoDB client" 

product_count=$(mongosh --host "$MONGODB_HOST" --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()' 2>> "$LOG_FILE")
VALIDATE $? "Connecting to MongoDB"

if [ $product_count -eq 0 ]; then 
   mongosh --host $MONGODB_HOST </app/db/master-data.js &>>LOG_FILE
   VALIDATE $? "Loading Catalogue products"
else 
   echo -e "$(timestamp) [INFO] Catalogue products are already loaded ... $Y Skipping $N"
fi 

systemctl restart catalogue 
VALIDATE $? "Restarting Catalogue"

END_TIME=$(date +%s)
TOTAL_TIME=$(( $END_TIME - $START_TIME ))
echo "Script ended executed at: $(date)" |  tee -a $LOG_FILE
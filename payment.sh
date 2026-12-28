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
PAYMENT_HOST="payment.sivadevops.fun"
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

### Python ###

dnf install python3.14 python3.14-pip -y &>>LOG_FILE
VALIDATE $? "Installing Python 3.14"

id roboshop &>>LOG_FILE
if [ $? -ne 0 ]; then 
  useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>LOG_FILE
  VALIDATE $? "Creating System User" 
else 
  echo -e "System user already exists... $Y Skipping $N"
fi 

mkdir -p /app
VALIDATE $? "Creating app directory"

curl -L -o /tmp/payment.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/payment-v4.zip &>>LOG_FILE
VALIDATE $? "Downloading payment Code"

cd /app
VALIDATE $? "Changing to app directory"

rm -rf /app/* &>>LOG_FILE
VALIDATE $? "Removing existing code"

unzip /tmp/payment.zip &>>LOG_FILE
VALIDATE $? "Unzip payment code"

python3.14 -m venv /app/.venv &>>LOG_FILE
VALIDATE $? "Creating virtual environment"

/app/.venv/bin/pip install -r requirements.txt &>>LOG_FILE
VALIDATE $? "Installing dependencies"

cp $SCRIPT_DIR/payment.service /etc/systemd/system/payment.service &>>LOG_FILE
VALIDATE $? "Copying systemctl payment service"

systemctl daemon-reload &>>LOG_FILE
VALIDATE $? "System Daemon-reload"

systemctl enable payment &>>LOG_FILE
systemctl start payment &>>LOG_FILE
VALIDATE $? "Enable and payment user"

systemctl restart payment
VALIDATE $? "Restarting payment"

END_TIME=$(date +%s)
TOTAL_TIME=$(( $END_TIME - $START_TIME ))
echo "Script ended executed at: $(date)" |  tee -a $LOG_FILE
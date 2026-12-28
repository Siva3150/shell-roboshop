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
SHIPPING_HOST="shipping.sivadevops.fun"
MYSQL_HOST="mysql.sivadevops.fun"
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

### JAVA ### 

# dnf module enable maven:3.9 -y &>>$LOG_FILE
# VALIDATE $? "Enabling maven 3.9"

# dnf install maven java-25-openjdk-devel -y &>>$LOG_FILE
# VALIDATE $? "Installing java and Maven"

# alternatives --set java "/usr/lib/jvm/java-25-openjdk/bin/java"
# VALIDATE $? "Setting Java 25 as default Java version"

# echo "export JAVA_HOME=$(dirname $(dirname $(readlink -f /usr/bin/java)))" > /etc/profile.d/java.sh
# source /etc/profile.d/java.sh
# echo $JAVA_HOME
# VALIDATE $? "Setting JAVA_HOME for maven"

# id roboshop &>>LOG_FILE
# if [ $? -ne 0 ]; then 
#   useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>LOG_FILE
#   VALIDATE $? "Creating System User" 
# else 
#   echo -e "System user already exists... $Y Skipping $N"
# fi 

# mkdir -p /app
# VALIDATE $? "Creating app directory"

# curl -L -o /tmp/shipping.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/shipping-v4.zip &>>LOG_FILE
# VALIDATE $? "Downloading Shipping Code"

# cd /app
# VALIDATE $? "Changing to app directory"

# rm -rf /app/* &>>LOG_FILE
# VALIDATE $? "Removing existing code"

# unzip /tmp/shipping.zip &>>$LOG_FILE
# VALIDATE $? "unzip shipping"

# mvn clean package &>>LOG_FILE
# VALIDATE $? "Installing Dependencies"

# mv target/shipping.jar shipping.jar   &>>LOG_FILE
# VALIDATE $? "Moving shipping.jar file"

# cp $SCRIPT_DIR/shipping.service /etc/systemd/system/shipping.service &>>LOG_FILE
# VALIDATE $? "Copying systemctl shipping service"

# dnf install mysql -y &>> $logs_file
# VALIDATE $? "Installing MySQL client"

# count=$(mysql -h "mysql.sivadevops.fun" -u root -pRoboShop@1 -N -B -e "SELECT COUNT(*) FROM cities.cities;" 2>> $logs_file )
# if [ -z "$count" ] || [ "$count" -eq 0 ]; then
#     mysql -h "mysql.sivadevops.fun" -uroot -pRoboShop@1 < /app/db/master-data.sql
#     validate $? "Loading shipping data"
# else
#     echo -e "$(timestamp) [INFO] Master data already loaded...${Y}SKIPPING${N}"
# fi

# mysql -h "mysql.sivadevops.fun" -uroot -pRoboShop@1 < /app/db/app-user.sql
# VALIDATE $? "Creating APP user"

# systemctl daemon-reload &>>LOG_FILE
# VALIDATE $? "System Daemon-reload"

# systemctl enable shipping &>>LOG_FILE
# systemctl start shipping &>>LOG_FILE
# VALIDATE $? "Enable and start user"


# systemctl restart shipping
# VALIDATE $? "Restarting/Starting shipping

# END_TIME=$(date +%s)
# TOTAL_TIME=$(( $END_TIME - $START_TIME ))
# echo "Script ended executed at: $(date)" |  tee -a $LOG_FILE

dnf install maven -y &>>$LOG_FILE
VALIDATE $? "Installing Maven"

id roboshop &>>$LOG_FILE
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$LOG_FILE
    VALIDATE $? "Creating system user"
else
    echo -e "User already exist ... $Y SKIPPING $N"
fi

mkdir -p /app
VALIDATE $? "Creating app directory"

curl -o /tmp/shipping.zip https://roboshop-artifacts.s3.amazonaws.com/shipping-v3.zip &>>$LOG_FILE
#curl -o /tmp/shipping.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/shipping-v4.zip &>>$LOG_FILE
VALIDATE $? "Downloading shipping application"

cd /app 
VALIDATE $? "Changing to app directory"

rm -rf /app/*
VALIDATE $? "Removing existing code"

unzip /tmp/shipping.zip &>>$LOG_FILE
VALIDATE $? "unzip shipping"

mvn clean package  &>>$LOG_FILE
mv target/shipping-1.0.jar shipping.jar 

cp $SCRIPT_DIR/shipping.service /etc/systemd/system/shipping.service
systemctl daemon-reload
systemctl enable shipping  &>>$LOG_FILE

dnf install mysql -y  &>>$LOG_FILE

mysql -h $MYSQL_HOST -uroot -pRoboShop@1 -e 'use cities' &>>$LOG_FILE
if [ $? -ne 0 ]; then
    mysql -h $MYSQL_HOST -uroot -pRoboShop@1 < /app/db/schema.sql &>>$LOG_FILE
    mysql -h $MYSQL_HOST -uroot -pRoboShop@1 < /app/db/app-user.sql  &>>$LOG_FILE
    mysql -h $MYSQL_HOST -uroot -pRoboShop@1 < /app/db/master-data.sql &>>$LOG_FILE
else
    echo -e "Shipping data is already loaded ... $Y SKIPPING $N"
fi

systemctl restart shipping &>>$LOG_FILE
VALIDATE $? "Restart shipping"
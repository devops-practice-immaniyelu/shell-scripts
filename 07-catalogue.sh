#!/bin/bash
user_id=$(id -u)
log_directory="/var/log/roboshop"
logfile="$log_directory/$0.log"
sudo mkdir -p "$log_directory"
sudo chown -R ec2-user:ec2-user "$log_directory"
sudo chmod -R 755 "$log_directory"
r="\e[31m"
g="\e[32m"
y="\e[33m"
n="\e[0m"
time=$(date +"%Y-%m-%d %H:%M:%S")


# if [ $# -eq 0 ]; then
#         echo "please pass atlease 1 argument"
#         echo "Usage :: $0 package name"
# else
#         echo " script is executing $1"
# fi

if [ $user_id -ne 0 ]; then
echo -e "$r Please execute this script in root user $n"
exit 1
fi



validate() {
 if [ $1 -ne 0 ]; then
  echo -e "$2 is $r Failure..$n" | tee -a $logfile
  exit 1
 else
  echo -e "$2 is $g Success..$n" | tee -a $logfile
 fi
}

echo "This script started at : $time"

dnf module disable nodejs -y
validate $? "disable nodejs module"
dnf module enable nodejs:24 -y
validate $? "enable nodejs 24"
dnf install nodejs -y
validate $? "install nodejs"
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
validate $? "add roboshop user"
if [ -d "/app" ]; then 
rm -rf /app
else
mkdir -p /app
fi
validate $? "validate  /app folder"
curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip
cd /app
unzip /tmp/catalogue.zip
validate $? "unzip catalogue zip file"
cd /app
npm install
validate $? "npm install"
systemctl daemon-reload
systemctl enable catalogue
systemctl start catalogue
validate $? "start catalogue"
cp mongo1.repo /etc/yum.repos.d/mongo.repo

dnf install mongodb-mongosh -y
validate $? "install mongodb client"
mongosh --host mongodb.immaniyelu.shop </app/db/master-data.js 
validate $? "upload the data"
echo "This script ended at : $time"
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
script_dir="$(cd "$(dirname "$0")" && pwd)"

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

dnf module disable nodejs -y &>> $logfile 
validate $? "disable nodejs module"
dnf module enable nodejs:24 -y &>> $logfile 
validate $? "enable nodejs 24"
dnf install nodejs -y &>> $logfile 
validate $? "install nodejs"
if id roboshop &>/dev/null  ; then
echo "user already exist"
else
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logfile
fi
validate $? "add roboshop user"
if [ -d "/app" ]; then 
rm -rf /app
else
mkdir -p /app
fi
validate $? "validate  /app folder"
curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip &>> $logfile
cd /app &>> $logfile
unzip /tmp/catalogue.zip &>> $logfile
validate $? "unzip catalogue zip file"
cd /app 
npm install &>> $logfile 
validate $? "npm install"
cp "$script_dir/catalogue.service" /etc/systemd/system/catalogue.service &>> $logfile
validate $? "copy catalogue service file"
systemctl daemon-reload &>> $logfile
validate $? "reload catalogue"
systemctl enable catalogue &>> $logfile 
validate $? "enable catalogue"
systemctl start catalogue &>> $logfile 
validate $? "start catalogue"
cp "$script_dir/mongo1.repo" /etc/yum.repos.d/mongo.repo &>> $logfile 
dnf install mongodb-mongosh -y &>> $logfile 
validate $? "install mongodb client"
mongosh --host mongodb.immaniyelu.shop </app/db/master-data.js &>> $logfile 
validate $? "upload the data"
echo "This script ended at : $time"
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
#echo $script_dir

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
curl -L -o /tmp/user.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/user-v4.zip &>> $logfile
cd /app &>> $logfile
unzip /tmp/user.zip &>> $logfile
validate $? "unzip user zip file"
cd /app 
npm install &>> $logfile 
validate $? "npm install"
cp $script_dir/user.service /etc/systemd/system/user.service &>> $logfile
validate $? "copy user service file"
systemctl daemon-reload &>> $logfile
validate $? "reload user"
systemctl enable user &>> $logfile 
validate $? "enable user"
systemctl start user &>> $logfile 
validate $? "start user"
echo "This script ended at : $time"
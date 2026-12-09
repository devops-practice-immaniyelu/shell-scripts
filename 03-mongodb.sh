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
  echo -e "Installing $2 is $r Failure..$n" | tee -a $logfile
  exit 1
 else
  echo -e "Installing $2 is $g Success..$n" | tee -a $logfile
 fi
}

echo "This script started at : $time"
cp mongo.repo /etc/yum.repos.d/mongo.repo &>> $logfile
validate $? "copied the mongo.repo file"
dnf install mongodb-org -y &>> $logfile
validate $? "installing the mongodb"
systemctl enable mongod &>> $logfile
validate $? "enable mongodb"
systemctl start mongod &>> $logfile
validate $? "start the mongod"
sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf &>> $logfile
validate $? "change the mongod.conf"
systemctl restart mongod &>> $logfile
validate $? "restart the mongodb"
echo "This script ended at : $time"
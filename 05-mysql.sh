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
dnf module enable mysql:8.4 -y  &>> $logfile
validate $? "enable mysql 8.4"
dnf install mysql-server -y  &>> $logfile
validate $? "install mysql server"
systemctl enable mysqld  &>> $logfile
validate $? "enable mysqld"
systemctl start mysqld  &>> $logfile
validate $? "start mysqld"
mysql_secure_installation --set-root-pass RoboShop@1   &>> $logfile
validate $? "password rest for root user"
echo "This script ended at : $time"
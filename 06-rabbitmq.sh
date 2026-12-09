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
cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo  &>> $logfile
validate $? "copy the rabbitmq.repo file"
dnf install erlang rabbitmq-server -y  &>> $logfile
validate $? "install rabbitmq server"
systemctl enable rabbitmq-server  &>> $logfile
validate $? "enable rabbitmq server"
systemctl start rabbitmq  &>> $logfile
validate $? "start rabbitmq server"
rabbitmqctl add_user roboshop roboshop123  &>> $logfile
validate $? "add roboshop user"
rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*"  &>> $logfile
validate $? "set permissions"
rabbitmq-plugins enable rabbitmq_management  &>> $logfile 
validate $? "enbale rabbitmq management"
rabbitmqctl set_user_tags roboshop administrator  &>> $logfile
validate $? "set user tags for admin user mysqld"
echo "This script ended at : $time"
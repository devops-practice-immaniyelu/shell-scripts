#!/bin/bash
#pkg=$1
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
  echo -e "Installing $2 is $r Failure..$n" | tee -a $logfile
  exit 1
 else
  echo -e "Installing $2 is $g Success..$n" | tee -a $logfile
 fi
}

echo "This script started at : $time"
dnf module disable nginx -y &>> $logfile
validate $? "disabling ngix" 
dnf module enable nginx:1.26 -y &>> $logfile
validate $? "enabling ngnix 1.26" 
dnf install nginx -y &>> $logfile 
validate $? "installing the nginx 1.26"
systemctl enable nginx &>> $logfile
validate $? "enabling the nginx"
systemctl start nginx &>> $logfile
validate $? "start the nginx"
rm -rf /usr/share/nginx/html/* &>> $logfile 
validate $? "remove the nginx folder"
curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip &>> $logfile
cd /usr/share/nginx/html &>> $logfile
unzip /tmp/frontend.zip  &>> $logfile
validate $? "copy and unzip the latest files"
cp "$script_dir/roboshop.conf" /etc/nginx/default.d/roboshop.conf
validate $? "copy the conf file to /etc folder"
nginx -t &>> $logfile 
validate $? "validate the nginx syntax"
systemctl restart nginx &>> $logfile
validate $? "restart the ngnix"
echo "This script ended at : $time"





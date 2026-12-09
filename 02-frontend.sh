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
 if [ $2 -ne 0 ]; then
  echo -e "Installing $2 is $r Failure..$n" | tee -a $log_file
  exit 1
 else
  echo -e "Installing $2 is $g Success..$n" | tee -a $log_file
 fi
}

dnf module disable nginx -y &>> $log_file
validate $? "disabling ngix" 
dnf module enable nginx:1.26 -y &>> $log_file
validate $? "enabling ngnix 1.26" 
dnf install nginx -y &>> $log_file 
validate $? "installing the nginx 1.26"
systemctl enable nginx &>> $log_file
validate $? "enabling the nginx"
systemctl start nginx &>> $log_file
validate $? "start the nginx"
rm -rf /usr/share/nginx/html/* &>> $log_file 
validate $? "remove the nginx folder"
curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip & >> $log_file
cd /usr/share/nginx/html & >> $log_file
unzip /tmp/frontend.zip  & >> $log_file
validate $? "copy and unzip the latest files"
nginx -t & >> $log_file 
validate $? "validate the nginx syntax"
systemctl restart nginx & >> $log_file
validate $? "restart the ngnix"






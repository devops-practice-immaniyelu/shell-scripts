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

if [ "$user_id" -ne 0 ]; then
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
dnf install python3.14 python3.14-pip -y &>> $logfile 
validate $? "install python pkgs"
python3.14 --version &>> $logfile 
if id roboshop &>/dev/null  ; then
echo "user already exist"
else
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logfile
fi
validate $? "add roboshop user"
if [ -d "/app" ]; then 
rm -rf /app
fi
mkdir -p /app &>> $logfile  
validate $? "validate  /app folder"
curl -L -o /tmp/payment.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/payment-v4.zip &>> $logfile 
cd /app &>> $logfile 
unzip /tmp/payment.zip &>> $logfile 
validate $? "unzip payment.zip" &>> $logfile 
cd /app &>> $logfile  
python3.14 -m venv /app/.venv &>> $logfile 
/app/.venv/bin/pip install -r requirements.txt &>> $logfile 
validate $? "python compilation"
cp "$script_dir/payment.service" /etc/systemd/system/payment.service &>> $logfile 
systemctl daemon-reload &>> $logfile  
validate $? "demon reload"
systemctl enable payment &>> $logfile 
validate $? "enable payment"
systemctl start payment &>> $logfile 
validate $? "start payment"
echo "This script ended at : $time"
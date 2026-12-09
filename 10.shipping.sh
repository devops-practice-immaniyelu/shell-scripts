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
dnf module enable maven:3.9 -y  &>> $logfile

validate $? "enable maven"
dnf install maven java-25-openjdk-devel -y  &>> $logfile 
alternatives --set java /usr/lib/jvm/java-25-openjdk/bin/java  &>> $logfile

validate $? "setup correct java version"

echo "export JAVA_HOME=$(dirname $(dirname $(readlink -f /usr/bin/java)))" > /etc/profile.d/java.sh
source /etc/profile.d/java.sh  &>> $logfile
echo $JAVA_HOME  &>> $logfile
validate $? "java enviornment setup"
if id roboshop &>/dev/null  ; then
echo "user already exist"
else
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logfile
fi
validate $? "add roboshop user"
if [ -d "/app" ]; then 
rm -rf /app
fi
mkdir -p /app
validate $? "validate  /app folder"
curl -L -o /tmp/shipping.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/shipping-v4.zip &>> $logfile
cd /app &>> $logfile
unzip /tmp/shipping.zip &>> $logfile
validate $? "unzip shipping folder"
#export JAVA_HOME=/path/to/jdk-25
mvn clean package &>> $logfile
mv target/shipping.jar shipping.jar &>> $logfile
validate $? "mvn compile "
dnf install mysql -y  &>> $logfile
validate $? "install mysql client"
mysql -h mysql.immaniyelu.shop -uroot -pRoboShop@1 < /app/db/master-data.sql  &>> $logfile
mysql -h mysql.immaniyelu.shop -uroot -pRoboShop@1 < /app/db/app-user.sql  &>> $logfile
validate $? "data loading"
cp $script_dir/shipping.service /etc/systemd/system/shipping.service  &>> $logfile
systemctl daemon-reload  &>> $logfile 
validate $? "system demon reload"
systemctl enable shipping  &>> $logfile 
validate $? "enable shipping"
systemctl start shipping  &>> $logfile 
validate $? "start shipping service"
echo "This script ended at : $time"
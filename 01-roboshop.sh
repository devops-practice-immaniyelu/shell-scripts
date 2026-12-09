#!/bin/bash
ami_id="ami-0055977a6e828a4f4"
zone_id="Z06556651FH3Z7Y34VUG6"
domain_name="immaniyelu.shop"
for instance in $@
do
instance_id=$( aws ec2 run-instances --image-id $ami_id --instance-type t3.micro --security-groups default --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=roboshop-$instance}]" --query 'Instances[0].InstanceId' --output text)

    
 if [ $instance == "frontend" ];then
  ip=$(aws ec2 describe-instances --instance-ids $instance_id --query 'Reservations[*].Instances[*].[PublicIpAddress]' --output text)
   echo "the domain name is : $domain_name "
   r53_record_name="${domain_name}"
  else
  ip=$(aws ec2 describe-instances --instance-ids $instance_id --query 'Reservations[*].Instances[*].[PrivateIpAddress]' --output text)
  echo "the domain name is "$instance.$domain_name" .."
  r53_record_name="${instance}.${domain_name}"
fi
## route 53 update 
r53=$(aws route53 change-resource-record-sets \
  --hosted-zone-id $zone_id \
  --change-batch '{
    "Changes": [
      {
        "Action": "UPSERT",
        "ResourceRecordSet": {
          "Name": "'$r53_record_name'",
          "Type": "A",
          "TTL": 1,
          "ResourceRecords": [
            { "Value": "'$ip'" }
          ]
        }
      }
    ]
  }')
echo "we have updated the route 53 address ad $r53_record_name and $ip"
done 

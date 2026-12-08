#!/bin/bash 

AMI_ID="ami-0055977a6e828a4f4"
SG_ID="sg-03f403f2be7db3bbc"
ZONE_ID="Z07685962OKBY6IJ4O7KM"
DOMAIN_NAME="sivadevops.fun"

for instance in $@ 
do 
  INSTANCE_ID=$(aws ec2 run-instances --image-id $AMI_ID --instance-type t3.micro --security-group-ids $SG_ID --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$instance}]" --query 'Instances[0].InstanceId' --output text)


  #Get Private IP 
  
  if [ $instance != frontend ]; then 
        IP=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --query 'Reservations[0].Instances[0].PrivateIpAddress' --output text)
        RECORD_NAME="$instance.$DOMAIN_NAME" # mongodb.sivadevops.fun 
  else 
        IP=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)
        RECORD_NAME="$DOMAIN_NAME" # sivadevops.fun 
  fi 

    echo "$instance= $IP"

done 
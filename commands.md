
For this assignment, i have got the source code of the last project and modiffied to change the structure from this:

Internet
   ↓
1 EC2 (WordPress)
   ↓
1 RDS (MySQL)

To this:

Internet
   ↓
Application Load Balancer (ALB)
   ↓
Auto Scaling Group (2-4 EC2 WordPress instances)
   ↓
Multi-AZ RDS (MySQL)
   ↓
S3 (media/static files)
   ↓
CloudWatch monitoring and autoscaling

1. ALB: Added

resource "aws_lb" "wordpress" ...

resource "aws_lb_listener" "http" ...

resource "aws_lb_target_group" "wordpress" ...

Main purpose: receive the HTTP requests and distribute them to the EC2 instances, so if the EC2 server failes, the Website doesn't goes down.

2. Auto Scaling Group (ASG): Added

resource "aws_launch_template" "wordpress" ...

resource "aws_autoscaling_group" "wordpress" ...

It launches the EC2 instances, replace them, and manage the capacity depending on the traffic.

3. Launch Template: Added

resource "aws_launch_template" "wordpress"

Defines how the instance is created and avoiding the EC2 human made taking risks of failures, every server is the same.

4. Multi-AZ RDS: Modified

multi_az = false (to true)

Creating another zone of availability to prevent crashes.

5. S3 Bucket: Added:

resource "aws_s3_bucket" "wordpress_media"

Creation of bucket week10b-wp-rds-media if the there is a crash, the files keep resistant.

6. CloudWatch Alarm: Added:

resource "aws_cloudwatch_metric_alarm" "high_cpu"

We get a way of monitoring the server that there wasn't in the past.

7. Security Groups: Added:

aws_security_group.alb
aws_security_group.wordpress
aws_security_group.rds

To restrict more the communication

8. Terraform Outputs

output "wordpress_url"
output "rds_endpoint"
output "s3_bucket"

Have better access to info after aplying terraform apply.









```
terraform init
```
![alt text](<Captura de pantalla 2026-06-20 102615.png>)

Initiates terraform

```
terraform apply
```
![alt text](<Captura de pantalla 2026-06-20 105042.png>)
![alt text](<Captura de pantalla 2026-06-20 105124.png>)
![alt text](<Captura de pantalla 2026-06-20 105238.png>)

Aplying all the changes done before and creating the wordpress web with the output we received

```
terraform state list
```
![alt text](<Captura de pantalla 2026-06-20 105447.png>)

List of the current resources and dependences

```
aws elbv2 describe-load-balancers
```
![alt text](<Captura de pantalla 2026-06-20 105642.png>)

Get some interest details of the ALB like DNS name, the state, it's segurity groups and some details of the subnets.

```
aws elbv2 describe-target-health \--target-group-arn arn:...
```
![alt text](<Captura de pantalla 2026-06-20 105941.png>)

Check the healthness of the servers, both ok.

```
aws autoscaling describe-auto-scaling-groups
```
![alt text](<Captura de pantalla 2026-06-20 110019.png>)

Describe the quantity of servers available and the desired quantity, the region where are available, its target group and the version.

```
aws ec2 describe-instances\--filters Name=instance-state-name,Values=running
```
![alt text](<Captura de pantalla 2026-06-20 110215.png>)

Check the running EC2s, getting the InstanceId and Public and PrivateIpAddress between other more data.

```
aws ec2 describe-launch-templates
```
![alt text](<Captura de pantalla 2026-06-20 110250.png>)

Defines the AMI, the type of instance, the security groups and the time and user of creation

```
aws rdsdescribe-db-instances
```
![alt text](<Captura de pantalla 2026-06-20 110315.png>)

```
aws cloudwatch describe-alarms
```
![alt text](<Captura de pantalla 2026-06-20 112817.png>)

When the CPUUtilization is above 70%, it scales out.

```
ab -n 1000 -c 100 http://...
```
![alt text](<Captura de pantalla 2026-06-20 113105.png>)
![alt text](<Captura de pantalla 2026-06-20 113121.png>)

Making  1000 requets by 100 users to the website. Theres 497 request failed which is mainly redirections and not a big mistake because no exceptions receives. Done in 10.80 secs with 92 requests per second. We can see that 50% of the requests
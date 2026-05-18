output "public_subnet_ids" {
  description = "List of subnet IDs for the public subnets"
  value       = [
    aws_subnet.prd-pub-subnet1.id,
    aws_subnet.prd-pub-subnet2.id,
    aws_subnet.prd-pub-subnet3.id
  ]
}               

output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.prd-vpc.id
}
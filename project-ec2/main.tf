provider "aws" {
    region = "us-east-1"  #provider information with region where automate the infra
}

resource "aws_instance" "example" {
  ami                     = "ami-02b64aa047cb5edf5"
  instance_type           = "t2.micro"
  subnet_id               = "subnet-0586079cbb7abd4aa"
  key_name               = "my-key-ec2-test"
}
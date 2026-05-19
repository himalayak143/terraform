variable "aws_ami_id" {
  default = "ami-0ec10929233384c7f"

}

variable "webuser" {

  default = "ubuntu"

}

variable "env" {
  default = "prd"
  type    = string
}

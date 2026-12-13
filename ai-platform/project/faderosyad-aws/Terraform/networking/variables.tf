variable "region" {
  description = "AWS region hosting the networking resources."
  type        = string
  default     = "ap-southeast-3"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC in each workspace."
  type        = map(string)
  default = {
    dev = "10.12.0.0/16"
    stg = "10.13.0.0/16"
    prd = "10.14.0.0/16"
  }
}

variable "subnet_cidrs" {
  description = "Public and private subnet CIDRs for each workspace, ordered by AZ."
  type = map(object({
    public  = list(string)
    private = list(string)
  }))
  default = {
    dev = {
      public  = ["10.12.1.0/24", "10.12.2.0/24"]
      private = ["10.12.3.0/24", "10.12.4.0/24"]
    }
    stg = {
      public  = ["10.13.1.0/24", "10.13.2.0/24"]
      private = ["10.13.3.0/24", "10.13.4.0/24"]
    }
    prd = {
      public  = ["10.14.1.0/24", "10.14.2.0/24"]
      private = ["10.14.3.0/24", "10.14.4.0/24"]
    }
  }
}

variable "availability_zones" {
  description = "Availability zones ordered to match the subnet CIDR lists."
  type        = list(string)
  default     = ["ap-southeast-3a", "ap-southeast-3b"]
}

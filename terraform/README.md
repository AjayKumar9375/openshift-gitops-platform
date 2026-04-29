# Terraform AWS Preparation

This folder contains a safe Terraform skeleton for AWS infrastructure preparation around an OpenShift GitOps lab.

It does not provision a full OpenShift cluster by default. In a real environment, the OpenShift cluster may already exist as OCP 4.x, ROSA, CRC, or an internal lab cluster. This code focuses on a lightweight VPC, subnet, security group, and optional helper node that can run tools such as `oc`, `helm`, Jenkins agents, or automation scripts.

## Commands

```bash
terraform init
terraform fmt
terraform validate
terraform plan
```

The EC2 helper node is disabled by default:

```hcl
create_helper_node = false
```

To create it in a lab account, set a valid AMI ID and restrict `admin_cidr` to your IP range.

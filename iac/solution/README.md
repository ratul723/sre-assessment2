# Terraform Configuration Fixes

## Issues Fixed

### 1. Wrong Variable Types ✅
- **Problem:** 
  - `region` default was `123` (number) instead of string
  - `instance_type` type was `number` but default was string `"t2.micro"`
- **Fix:** 
  - Changed `region` to `type = string` with default `"us-east-1"`
  - Changed `instance_type` to `type = string`

### 2. Missing Variables ✅
- **Problem:** Module required `sg_id` but it wasn't passed
- **Fix:** Added `sg_id` parameter to module call and created security group resource

### 3. Non-Existent Subnet ✅
- **Problem:** Referenced `aws_subnet.main.id` which doesn't exist
- **Fix:** Changed to use `var.subnet_id` input variable

### 4. Invalid AMI ✅
- **Problem:** Hardcoded invalid AMI `ami-123456`
- **Fix:** Used `data.aws_ami.amazon_linux` to dynamically fetch latest Amazon Linux 2 AMI

### 5. Module Missing Inputs ✅
- **Problem:** Module needed `sg_id` and `region` but weren't provided
- **Fix:** Added all required variables to module call:
  - `instance_type`
  - `subnet_id`
  - `sg_id`
  - `region`

### 6. Module Outputs Referenced Incorrectly ✅
- **Problem:** Root module referenced `public_ip` but module only output `public_dns`
- **Fix:** 
  - Added `public_ip` output to module
  - Root module now correctly references both `public_dns` and `public_ip`

### 7. Security Group Exposes ALL Ports ✅
- **Problem:** Ingress allowed ports 0-65535 from 0.0.0.0/0 (all ports, all IPs)
- **Fix:** Locked down to specific ports:
  - Port 80 (HTTP) from 0.0.0.0/0
  - Port 443 (HTTPS) from 0.0.0.0/0
  - Port 22 (SSH) from 10.0.0.0/8 (private network only)

### 8. Deprecated AWS Provider Version ✅
- **Problem:** Using `~> 3.0` (deprecated)
- **Fix:** Updated to `~> 5.0` (latest stable)

### 9. Root Module Output References Non-Existent Output ✅
- **Problem:** Referenced `module.ec2_module.public_ip` which didn't exist
- **Fix:** Added `public_ip` output to module, now both outputs work correctly

## File Structure

```
iac/solution/
├── main.tf              # Root module with provider, security group, and module call
├── variables.tf         # Variable definitions
└── modules/
    └── ec2/
        └── main.tf      # EC2 module with instance resource and outputs
```

## Usage

1. **Set required variables:**
   ```bash
   export TF_VAR_vpc_id="vpc-xxxxxxxxx"
   export TF_VAR_subnet_id="subnet-xxxxxxxxx"
   ```

2. **Initialize Terraform:**
   ```bash
   cd iac/solution
   terraform init
   ```

3. **Plan:**
   ```bash
   terraform plan
   ```

4. **Apply:**
   ```bash
   terraform apply
   ```

## Key Improvements

1. **Security:** Security group now only allows necessary ports
2. **Flexibility:** Uses data source for AMI (always gets latest)
3. **Correctness:** All variable types, references, and outputs are correct
4. **Maintainability:** Separated variables into dedicated file
5. **Best Practices:** Updated provider version, proper tagging

## Validation

Run `terraform validate` to verify the configuration is correct:

```bash
cd iac/solution
terraform init
terraform validate
```

Expected output: `Success! The configuration is valid.`


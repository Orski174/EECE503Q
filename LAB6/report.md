# LAB 6 Deployment Evidence Report

**Student Name:** Omar El Jamal, Bassam Tarshishi, Mohamad Abou Al Houda  
**Course:** EECE503Q  
**Lab:** LAB 6  
**Date:** 2026-03-17

---

## Pre-step (Required)

- [x] I edited `userdata/web.sh` so the web page includes my full name, e.g.:
  - `Hello from Omar, Bassam and Mohamad!`

---

## Screenshot Checklist (8 Required)

### 1) Terraform apply success + outputs
- [x] Screenshot shows full terminal output of `terraform apply` completing successfully.
- [x] Output values visible at the end:
  - VPC ID
  - ALB DNS name
  - Bastion public IP
  - Web server IP

![Screenshot 1](screenshots/1.png)

---

### 2) Browser access via ALB DNS (name visible)
- [x] Screenshot of application in browser using ALB DNS name.
- [x] Your full name is visible on the page.

![Screenshot 2](screenshots/2.png)

---

### 3) Browser refresh shows different instance ID
- [x] After refreshing several times, screenshot shows a different instance ID.
- [x] Confirms ASG + load balancing behavior.

![Screenshot 3](screenshots/3.png)

---

### 4) AWS Console EC2 instances
- [x] Screenshot of EC2 Instances page.
- [x] Bastion host and ASG web servers are in **running** state.

![Screenshot 4](screenshots/4.png)

---

### 5) AWS Console ALB + target group health
- [x] Screenshot shows ALB and its DNS name.
- [x] Screenshot shows target group with healthy registered targets.

![Screenshot 5](screenshots/5.png)

---

### 6) AWS Console VPC + subnets
- [x] Screenshot shows VPC.
- [x] Screenshot shows public and private subnets with correct CIDR blocks.

![Screenshot 6](screenshots/6.png)

---

### 7) AWS Console SSM Parameter Store
- [x] Screenshot shows both parameters:
  - `/lab/database/password`
  - `/lab/database/host`

![Screenshot 7](screenshots/7.png)

---

### 8) Terraform destroy success
- [x] Screenshot shows `terraform destroy` completed successfully.
- [x] Summary line confirms all resources were destroyed.

![Screenshot 8](screenshots/8.png)

---

## Final Submission
- [x] I combined all 8 screenshots into a single PDF.
- [x] I submitted the PDF through the provided submission link.

**Submitted PDF filename:** `[e.g., LAB6_Report.pdf]`
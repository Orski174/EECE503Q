# LAB 7 Deployment Evidence Report

**Student Name:** Omar El Jamal  
**Course:** EECE503Q  
**Lab:** LAB 7  
**Date:** 2026-03-17

---

## Screenshot Checklist (9 Required)

### 1) Terraform apply success + outputs
- [x] Screenshot shows full terminal output of `terraform apply` completing successfully.
- [x] All Terraform output values are visible.

![Screenshot 1](screenshots/1.png)

---

### 2) Browser access via ALB DNS (name visible)
- [x] Screenshot of application in browser using ALB DNS name.
- [x] Your full name is visible on the page.

![Screenshot 2](screenshots/2.png)

---

### 3) Browser refresh shows different backend instance ID
- [x] After refreshing several times, screenshot shows a different backend instance ID.
- [x] Confirms load balancing behavior.

![Screenshot 3](screenshots/3.png)

---

### 4) AWS Console EC2 instances
- [x] Screenshot of EC2 Instances page.
- [x] Bastion, web, and backend instances are in **running** state.

![Screenshot 4](screenshots/4.png)

---

### 5) AWS Console External ALB + target health
- [x] Screenshot shows the external ALB and its DNS name.
- [x] Screenshot shows healthy registered targets.

![Screenshot 5](screenshots/5.png)

---

### 6) AWS Console VPC + 4 subnets
- [x] Screenshot shows VPC.
- [x] Screenshot shows all 4 subnets and their CIDR blocks.

![Screenshot 6](screenshots/6.png)

---

### 7) AWS Console SSM Parameter Store
- [x] Screenshot shows your required SSM parameters.

![Screenshot 7](screenshots/7.png)

---

### 8) Bastion SSH to backend + local health check
- [x] Screenshot shows SSH from bastion to backend.
- [x] Screenshot shows `curl http://localhost:3000/api/health` returning a healthy response.

![Screenshot 8](screenshots/8.png)

---

### 9) Terraform destroy success
- [x] Screenshot shows `terraform destroy` completed successfully.
- [x] Summary confirms all resources were destroyed.

![Screenshot 9](screenshots/9.png)

---

## Final Submission
- [x] I combined all 9 screenshots into a single PDF.
- [x] I submitted the PDF through the provided submission link.

**Submitted PDF filename:** `LAB7_Report.pdf`

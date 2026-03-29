# LAB 8 Deployment Evidence Report

**Student Name:** Omar El Jamal  
**Course:** EECE503Q  
**Lab:** LAB 8  
**Date:** 2026-03-29

---

## Screenshot Checklist (Single PDF Submission)

> Put all screenshots below into **one PDF** in this same order.

### 1) Docker Compose up + compose ps

- [x] Terminal screenshot shows `docker compose up` running successfully.
- [x] Terminal screenshot includes `docker compose ps` output.

![Screenshot 1](screenshots/1.png)

---

### 2) Compose API verification (`/api/health` and `/api/items`)

- [ ] Browser or terminal screenshot shows `/api/health` responding from Compose setup.
- [ ] Browser or terminal screenshot shows `/api/items` responding from Compose setup.

![Screenshot 2](screenshots/2.png)

---

### 3) AWS ECR repository and image tag

- [ ] AWS Console screenshot shows your ECR repository.
- [ ] Pushed image and tag are clearly visible.

![Screenshot 3](screenshots/3.png)

---

### 4) Swarm nodes on manager

- [ ] Terminal screenshot of `docker node ls` from manager.
- [ ] Shows exactly 3 nodes: **1 Leader + 2 Workers**.

![Screenshot 4](screenshots/4.png)

---

### 5) Stack services deployed

- [ ] Terminal screenshot of `docker service ls`.
- [ ] Shows your deployed stack services.

![Screenshot 5](screenshots/5.png)

---

### 6) Routing mesh across 3 nodes

- [ ] Terminal screenshot(s) of `curl` to all 3 node IPs on port `3000`.
- [ ] Responses show different container hostnames.

![Screenshot 6](screenshots/6.png)

---

### 7) Service scaling up

- [ ] Terminal screenshot of `docker service scale` command.
- [ ] Output confirms replicas scaled up.

![Screenshot 7](screenshots/7.png)

---

### 8) Rolling update in progress

- [ ] Terminal screenshot of `docker service update` command.
- [ ] Output shows rolling update in progress.

![Screenshot 8](screenshots/8.png)

---

### 9) Independent challenge app on Swarm

- [ ] Screenshot proves challenge app is running on Swarm.
- [ ] Includes `docker service ps` output for the challenge app service.

![Screenshot 9](screenshots/9.png)

---

## Final Submission

- [ ] I combined all required screenshots into a **single PDF**.
- [ ] I submitted the PDF through the course submission link.

**Submitted PDF filename:** `[e.g., LAB8_Report.pdf]`

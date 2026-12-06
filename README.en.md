<h1 align="center">🏗️ Resilient Web Platform on AWS</h1>

<div align="center"><img src="docs/cover.png" alt="Cover of the Resilient Web Platform on AWS project" width="1000" /></div>

<p align="center"><strong>From building to operating: a 3-tier web architecture evolved in three phases until it became observable, protected, and tested under failure</strong></p>

<p align="center">
  <a href="README.en.md"><img src="https://img.shields.io/badge/English-232F3E?style=for-the-badge" alt="English (current version)" /></a>
  <a href="README.md"><img src="https://img.shields.io/badge/Portugu%C3%AAs-0A66C2?style=for-the-badge" alt="Ler em Português" /></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Certification-SAA--C03-232F3E?style=flat-square" alt="SAA-C03" />
  <img src="https://img.shields.io/badge/Framework-Well--Architected-FF9900?style=flat-square" alt="Well-Architected" />
  <img src="https://img.shields.io/badge/Framework-AWS%20CAF-232F3E?style=flat-square" alt="AWS CAF" />
  <img src="https://img.shields.io/badge/Architecture-3--Tier-2E7D32?style=flat-square" alt="3-tier architecture" />
  <img src="https://img.shields.io/badge/High%20Availability-Multi--AZ-8C4FFF?style=flat-square" alt="High availability" />
  <img src="https://img.shields.io/badge/Scalability-Auto%20Scaling-FF9900?style=flat-square" alt="Scalability" />
  <img src="https://img.shields.io/badge/Messaging-SQS%20%2B%20DLQ-E7157B?style=flat-square" alt="Messaging" />
  <img src="https://img.shields.io/badge/Observability-CloudWatch%20%2B%20SNS-E7157B?style=flat-square" alt="Observability" />
  <img src="https://img.shields.io/badge/Security-IAM%20%2B%20SG%20%2B%20Session%20Manager-DD344C?style=flat-square" alt="Security" />
  <img src="https://img.shields.io/badge/Cost-Anomaly%20Detection-7AA116?style=flat-square" alt="Cost" />
  <img src="https://img.shields.io/badge/Region-us--west--1-555555?style=flat-square" alt="Region us-west-1" />
  <img src="https://img.shields.io/badge/Phases-3-2E7D32?style=flat-square" alt="3 phases" />
  <img src="https://img.shields.io/badge/Status-Completed-2E7D32?style=flat-square" alt="Completed" />
</p>

---

## 📑 Table of Contents

- [📖 About the Project](#-about-the-project)
- [💼 The Problem and the Business Impact](#-the-problem-and-the-business-impact)
- [🎯 Objectives](#-objectives)
- [🚀 The Solution: A Three-Phase Journey](#-the-solution-a-three-phase-journey)
- [📈 Highlighted Results](#-highlighted-results)
- [📂 Repository Structure](#-repository-structure)
- [☁️ AWS Services Covered](#%EF%B8%8F-aws-services-covered)
- [💡 Learnings and Next Steps](#-learnings-and-next-steps)
- [📬 Contact](#-contact)


---


## 📖 About the Project

What if a web application had to stay up while its infrastructure changes, fails, and scales? This project presents my experience building, evolving, and operating a 3-tier web platform on AWS, developed in three complementary phases. The initiative came from a challenge set by Escola da Nuvem during Architecture Week, held over three days, and is part of my preparation for the [AWS Certified Solutions Architect – Associate (SAA-C03)](https://aws.amazon.com/certification/certified-solutions-architect-associate/) certification. In that context, I took on the role of the person responsible for a company's cloud architecture decisions, with the mission of designing a scalable, resilient, and secure solution to host an application made up of a frontend, a backend, and a database. The application was deliberately kept simple, consisting of a form that sends a text for processing, which lets me concentrate on the architecture and the AWS services used. The whole environment was developed in the `us-west-1` region (Northern California), in a training environment with restricted IAM permissions.

### 🧠 Exam Domains Covered

The SAA-C03 exam validates the ability to design solutions based on the AWS Well-Architected Framework and is divided into four domains. Here is how the project exercises each one:

| Exam domain (weight) | How the project exercises it | Phases |
|---|---|---|
| 🔒 Design Secure Architectures (30%) | Private subnets and instances with no public IP, chained security groups, an IAM role with no keys on the machines, Session Manager instead of SSH, Parameter Store, and load balancer entry restricted to CloudFront through a prefix list | 1, 2, and 3 |
| 🛡️ Design Resilient Architectures (26%) | Two Availability Zones, an ALB with health checks, SQS decoupling the tiers, Auto Scaling with automatic replacement, a Dead-Letter Queue, and Point-in-Time Recovery on DynamoDB | 1, 2, and 3 |
| ⚡ Design High-Performing Architectures (24%) | CloudFront in front of the ALB, automatic scaling on CPU (frontend) and on backlog (backend), asynchronous processing with SQS, and a NoSQL database | 1, 2, and 3 |
| 💰 Design Cost-Optimized Architectures (20%) | Scaling between 1 and 2 instances per tier, capacity returned when demand drops, and a cost anomaly monitor | 2 and 3 |

---

## 💼 The Problem and the Business Impact

An application that "works" is not the same as an application that is reliable. In production, the company faces risks that the development environment hides:

| Business risk | How it would show up | What the project does |
|---|---|---|
| ⏱️ Downtime | An instance or a zone goes down and the site goes offline | Two Availability Zones, a load balancer with health checks, and Auto Scaling that replaces instances with problems |
| 📉 Data loss | A processing failure or a human mistake deletes or loses requests | An SQS queue that decouples the tiers, a Dead-Letter Queue for messages that fail, and Point-in-Time Recovery on DynamoDB |
| 🔓 Improper exposure | Instances or the load balancer reachable directly from the internet | Private subnets, chained security groups, an IAM role, Session Manager with no SSH, and entry restricted to CloudFront |
| 🛠️ Manual, fragile operations | Every configuration change requires adjusting instances by hand | Parameter Store, Launch Templates, and Auto Scaling Groups |
| 🙈 Operating blind | The problem is only found by looking at the console, and too late | A CloudWatch dashboard, alarms, and email alerts with SNS |
| 💸 Costs out of control | An unexpected expense only shows up on the bill | Scaling between 1 and 2 instances and a cost anomaly monitor |

**The expected impact:** lower risk of downtime, less manual work and less chance of human error, problems detected earlier, protected data, and more predictable cost. All of this with managed AWS services, so the team spends less time maintaining infrastructure and more time evolving the application.

---

## 🎯 Objectives

- 🧱 **Build** a 3-tier web application with a NoSQL database, messaging, and compute distributed across two Availability Zones, with only the load balancer exposed to the internet.
- 🧰 **Take the configuration out of the code** and administer the instances without opening SSH.
- 📈 **Give elasticity and automatic recovery** to both compute tiers.
- 🌐 **Improve delivery to users** and the handling of failed messages.
- 📊 **See the architecture** with a dashboard and get notified by email when something strays from what is expected.
- 📐 **Scale the backend on the real work in the queue**, not on CPU.
- 🔒 **Close the direct entry** through the load balancer and protect data and costs.
- 💥 **Test the architecture under failure** and document what it does on its own.

---

## 🚀 The Solution: A Three-Phase Journey

The solution was built in three phases, and each one answers the opportunities the previous one made visible: first **build**, then **evolve**, and finally **operate**.

<div align="center">

```mermaid
flowchart LR
    F1["🧱 Phase 01<br/>Build<br/>the resilient base"] --> F2["📈 Phase 02<br/>Evolve<br/>to scale and protect"] --> F3["🔭 Phase 03<br/>Operate<br/>with visibility and confidence"]
```

</div>

### 🧱 Phase 01 – Build the resilient base

**Proposal:** host a 3-tier web application in a scalable, resilient, and secure way, applying good practices for database, messaging, and compute.

**What I did:**

- 🗄️ I created the DynamoDB table and the SQS queue that decouples the frontend from the backend.
- 🛡️ I set up two chained security groups (ALB and EC2) and an IAM role, with no keys stored on the machines.
- 🖥️ I launched two frontend and two backend instances in private subnets across two Availability Zones, with no public IP.
- ⚖️ I published the application through an Application Load Balancer, with a target group and health checks.
- ✅ I validated the end-to-end flow: from the form to the record written in DynamoDB.

**📄 Full documentation:** [🇧🇷 Português](aws-resilient-web-platform-phase-01/Fase%2001%20-%20Plataforma%20Web%20Resiliente.md) · [🇺🇸 English](aws-resilient-web-platform-phase-01/Phase%2001%20-%20Resilient%20Web%20Platform.md)

<div align="center"><img src="aws-resilient-web-platform-phase-01/docs/images/proj1_EN.drawio.png" alt="Architecture diagram developed in Phase 01" width="1000" /></div>

*Figure: Architecture developed in Phase 01.*

### 📈 Phase 02 – Evolve to scale and protect

**Proposal:** expand the scope of Phase 01 with new AWS tools to make the platform more secure, scalable, and easier to maintain, without rebuilding what already worked.

**What I did:**

- 🧰 I centralized the region, the queue URL, and the table name in Parameter Store, and updated the application code to read them.
- 🔑 I adjusted the IAM role and started accessing the instances through Session Manager, with no SSH.
- 📐 I created Launch Templates and Auto Scaling Groups for the frontend and the backend, with 1 to 2 instances and CPU-based scaling.
- 🌐 I put CloudFront in front of the Application Load Balancer.
- 📮 I added a Dead-Letter Queue to the main queue, with a maximum of 3 receives and 14-day retention.

**📄 Full documentation:** [🇧🇷 Português](aws-resilient-web-platform-phase-02/Fase%2002%20-%20Plataforma%20Web%20Escalavel%20e%20Segura.md) · [🇺🇸 English](aws-resilient-web-platform-phase-02/Phase%2002%20-%20Scalable%20and%20Secure%20Web%20Platform.md)

<div align="center"><img src="aws-resilient-web-platform-phase-02/docs/images/proj2_EN.drawio.png" alt="Architecture diagram developed in Phase 02" width="1000" /></div>

*Figure: Architecture developed in Phase 02.*

### 🔭 Phase 03 – Operate with visibility and confidence

**Proposal:** shift the focus from building to operating: seeing the architecture, getting notified when something strays from what is expected, closing the direct entry, scaling the backend on the real work in the queue, and protecting data and costs.

**What I did:**

- 📊 I built a CloudWatch dashboard with six widgets: requests, SQS backlog, in-service instances, CPU, age of the oldest message, and target group health.
- 🔒 I restricted the load balancer entry to CloudFront IPs with a managed prefix list.
- 🔔 I created an SNS topic and CloudWatch alarms to receive email alerts.
- 📐 I switched the backend scaling from CPU to backlog of messages per instance.
- 💥 I triggered capacity and processing failures to observe how the architecture reacts.
- 🗄️ I enabled Point-in-Time Recovery on DynamoDB and created a cost anomaly monitor.

**📄 Full documentation:** [🇧🇷 Português](aws-resilient-web-platform-phase-03/Fase%2003%20-%20Observabilidade%20e%20Operacao%20da%20Plataforma%20Web.md) · [🇺🇸 English](aws-resilient-web-platform-phase-03/Phase%2003%20-%20Web%20Platform%20Observability%20and%20Operations.md)

<div align="center"><img src="aws-resilient-web-platform-phase-03/docs/images/proj3_EN.drawio.png" alt="Final architecture diagram, developed in Phase 03" width="1000" /></div>

*Figure: Final architecture, developed in Phase 03.*

### 🏛️ How the final solution meets the AWS frameworks

The final solution brings together what I built across the three phases. I look at it through two lenses: the **AWS Well-Architected Framework**, which is the basis of the SAA-C03 exam, and the **AWS Cloud Adoption Framework (AWS CAF)**.

#### ⚖️ AWS Well-Architected Framework

| Pillar | How the solution meets it | Phases |
|---|---|---|
| 🛠️ Operational Excellence | Configuration centralized in Parameter Store, instances standardized by Launch Templates, access without SSH, a dashboard, alarms with SNS, and failure tests | 2 and 3 |
| 🔒 Security | Private subnets with no public IP, chained security groups, an IAM role with no keys, Session Manager, HTTPS between the user and CloudFront, and ALB entry restricted to CloudFront | 1, 2, and 3 |
| 🛡️ Reliability | Two Availability Zones, health checks, SQS decoupling the tiers, Auto Scaling with automatic replacement, a Dead-Letter Queue, backlog-based scaling, and Point-in-Time Recovery | 1, 2, and 3 |
| ⚡ Performance Efficiency | CloudFront delivering from points of presence close to the user, CPU-based scaling on the frontend and backlog-based scaling on the backend, asynchronous processing, and a NoSQL database | 1, 2, and 3 |
| 💰 Cost Optimization | `t2.micro` instances scaling between 1 and 2, capacity returned when demand drops, and Cost Anomaly Detection | 2 and 3 |
| 🌱 Sustainability | Automatic scaling, which reduces idle resources when demand drops (an indirect contribution) | 2 and 3 |

#### 🧭 AWS Cloud Adoption Framework (AWS CAF)

The AWS CAF organizes cloud adoption into six perspectives, and three of them (Business, People, and Governance) deal with business capabilities of an entire organization. For that reason, I map only what an individual project really exercises, and I state explicitly what is left out.

| Perspective | How it shows up in the project |
|---|---|
| 💼 Business | I framed the problem and the expected business impact, without measuring indicators or building a business case |
| 👥 People | It is an organizational perspective (culture, training, and change management); this individual project does not cover it |
| 🏛️ Governance | Cost visibility with Cost Anomaly Detection; broad IAM policies remain as an improvement point |
| 🧱 Platform | A 3-tier platform with compute, messaging, a database, Auto Scaling, and CloudFront |
| 🔒 Security | Identity, network, access, and data protection controls across the three phases |
| ⚙️ Operations | Observability, alerts, scaling automation, and failure tests in Phase 03 |

---

## 📈 Highlighted Results

What the project's evidence shows:

- 🌍 **Real multi-AZ:** four instances spread across `us-west-1a` and `us-west-1c`, with both frontend targets healthy in the target group ([Phase 01](aws-resilient-web-platform-phase-01/Phase%2001%20-%20Resilient%20Web%20Platform.md)).
- 📨 **End-to-end flow:** the form sent the request, the queue delivered it, and the backend wrote it to DynamoDB ([Phase 01](aws-resilient-web-platform-phase-01/Phase%2001%20-%20Resilient%20Web%20Platform.md) and [Phase 02](aws-resilient-web-platform-phase-02/Phase%2002%20-%20Scalable%20and%20Secure%20Web%20Platform.md)).
- 📐 **Backlog-based scaling:** the backend group went from 1 to 2 instances when the backlog grew and returned to 1 when it dropped ([Phase 03](aws-resilient-web-platform-phase-03/Phase%2003%20-%20Web%20Platform%20Observability%20and%20Operations.md)).
- 📉 **CPU does not see the queue:** the backlog reached about 25 messages while CPU stayed between 1.1% and 1.4%, which justified changing the scaling metric.
- 🔔 **An alert that arrives:** when messages went to the Dead-Letter Queue, the CloudWatch alarm changed to ALARM and SNS sent the email.
- 🔐 **No public IP:** none of the listed instances has a public IP.

<div align="center"><img src="aws-resilient-web-platform-phase-03/docs/images/Dashboard-Arquitetura-lucasbarretto.png" alt="CloudWatch dashboard with requests, SQS backlog, in-service instances, CPU, age of the oldest message, and target group health" width="1000" /></div>

*Figure: CloudWatch dashboard, created in Phase 03, bringing together the architecture's metrics.*

---

## 📂 Repository Structure

```text
aws-architecture-week-labs/
├── README.md                          # Portuguese version (default)
├── README.en.md                       # English version
├── assets/                            # Cover and other images of the main README
├── aws-resilient-web-platform-phase-01/
│   ├── Fase 01 - Plataforma Web Resiliente.md
│   ├── Phase 01 - Resilient Web Platform.md
│   ├── projEN_phase01.drawio          # Editable diagram
│   └── docs/
│       ├── code/                      # User data scripts (frontend and backend)
│       └── images/                    # Screenshots and phase diagram
├── aws-resilient-web-platform-phase-02/
│   ├── Fase 02 - Plataforma Web Escalavel e Segura.md
│   ├── Phase 02 - Scalable and Secure Web Platform.md
│   ├── projEN_phase02.drawio
│   └── docs/
│       ├── code/
│       │   ├── launch-templates/      # User data of the Launch Templates
│       │   └── session-manager/       # Updated code and session log
│       └── images/
└── aws-resilient-web-platform-phase-03/
    ├── Fase 03 - Observabilidade e Operacao da Plataforma Web.md
    ├── Phase 03 - Web Platform Observability and Operations.md
    ├── projEN_phase03.drawio
    └── docs/
        ├── code/                      # Backlog scaling policy and test support
        └── images/
```

Each phase page has buttons to switch between Portuguese and English, return to this README, and navigate between phases.

---

## ☁️ AWS Services Covered

<p>
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2-FF9900?style=flat-square" alt="Amazon EC2" />
  <img src="https://img.shields.io/badge/Compute-EC2%20Auto%20Scaling-FF9900?style=flat-square" alt="Amazon EC2 Auto Scaling" />
  <img src="https://img.shields.io/badge/Networking-Elastic%20Load%20Balancing-8C4FFF?style=flat-square" alt="Elastic Load Balancing" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20VPC-8C4FFF?style=flat-square" alt="Amazon VPC" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20CloudFront-8C4FFF?style=flat-square" alt="Amazon CloudFront" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SNS-E7157B?style=flat-square" alt="Amazon SNS" />
  <img src="https://img.shields.io/badge/Management-Amazon%20CloudWatch-E7157B?style=flat-square" alt="Amazon CloudWatch" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Security-AWS%20IAM-DD344C?style=flat-square" alt="AWS IAM" />
  <img src="https://img.shields.io/badge/Management-AWS%20Systems%20Manager-232F3E?style=flat-square" alt="AWS Systems Manager" />
  <img src="https://img.shields.io/badge/Cost-Cost%20Anomaly%20Detection-7AA116?style=flat-square" alt="AWS Cost Anomaly Detection" />
</p>

| Service | Role in the project | Phases |
|---|---|---|
| Amazon EC2 | Hosts the frontend (web application) and the backend (worker) | 1, 2, and 3 |
| Elastic Load Balancing (ALB) | The application's entry point and traffic distribution across the frontends | 1, 2, and 3 |
| Amazon VPC | Base network with public and private subnets, security groups, and the CloudFront prefix list | 1, 2, and 3 |
| Amazon SQS (queue and DLQ) | Decouples the frontend from the backend and holds messages that fail | 1, 2, and 3 |
| Amazon DynamoDB | Stores the processed records, with Point-in-Time Recovery in Phase 03 | 1, 2, and 3 |
| AWS IAM | A role that gives the instances access to services, with no stored keys | 1 and 2 |
| AWS Systems Manager | Parameter Store, Session Manager, and Run Command | 2 and 3 |
| Amazon EC2 Auto Scaling | Launch Templates and Auto Scaling Groups, with CPU-based and backlog-based scaling | 2 and 3 |
| Amazon CloudFront | The users' entry point, with HTTPS | 2 and 3 |
| Amazon CloudWatch | Dashboard, metrics, and alarms | 3 |
| Amazon SNS | Sending the email alerts | 3 |
| AWS Cost Anomaly Detection | A monitor for spend outside the usual pattern | 3 |

**🧰 Supporting technologies:**

<p>
  <img src="https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white" alt="Python" />
  <img src="https://img.shields.io/badge/Flask-000000?style=flat-square&logo=flask&logoColor=white" alt="Flask" />
  <img src="https://img.shields.io/badge/Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white" alt="Bash" />
  <img src="https://img.shields.io/badge/Amazon%20Linux%202023-FCC624?style=flat-square&logo=linux&logoColor=black" alt="Amazon Linux 2023" />
  <img src="https://img.shields.io/badge/JSON-000000?style=flat-square&logo=json&logoColor=white" alt="JSON" />
  <img src="https://img.shields.io/badge/draw.io-F08705?style=flat-square&logo=diagramsdotnet&logoColor=white" alt="draw.io" />
  <img src="https://img.shields.io/badge/Git-F05032?style=flat-square&logo=git&logoColor=white" alt="Git" />
  <img src="https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" />
</p>

---

## 💡 Learnings

**What I take from each phase:**

- 🧱 **Phase 01:** decoupling the tiers with a queue and spreading the instances across more than one Availability Zone reduces the impact of failures.
- 📈 **Phase 02:** taking configuration out of the code and letting the infrastructure recover and scale on its own reduces manual work and the risk of human error.
- 🔭 **Phase 03:** an architecture is only trustworthy when I can see it, I get notified when it strays from what is expected, and I have already seen how it reacts to failures. And CPU is not the right metric to scale a queue consumer.


---

## 📬 Contact

**Lucas Barretto**

Suggestions, questions, and feedback are welcome. If this project was useful to you, leave a ⭐ on the repository.

<p>
  <a href="https://www.linkedin.com/in/lucaspimentabarretto"><img src="https://img.shields.io/badge/LinkedIn-Lucas%20Barretto-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
  <a href="https://github.com/lbarretto"><img src="https://img.shields.io/badge/GitHub-lbarretto-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>
</p>

---

<p align="center">Project carried out as part of the Escola da Nuvem program, Class C10 OUT – DPCN 19 🚀</p>

<p align="center"><sub>The lab guides belong to Escola da Nuvem. This documentation describes my execution, my evidence, and my learnings.</sub></p>
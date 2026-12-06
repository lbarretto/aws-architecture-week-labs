<h1 align="center">🏗️ Phase 02 – Scalable and Secure Web Platform</h1>

<div align="center"><img src="docs/images/cover_pt2.png" alt="Cover of Phase 02 – Scalable and Secure Web Platform" width="1000" /></div>

<p align="center"><strong>Auto Scaling, CloudFront, Parameter Store, Session Manager, and DLQ on top of the Phase 01 3-tier architecture</strong></p>

<p align="center">
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2%20Auto%20Scaling-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2 Auto Scaling" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20CloudFront-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon CloudFront" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Management-AWS%20Systems%20Manager-232F3E?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS Systems Manager" />
  <img src="https://img.shields.io/badge/Security-AWS%20IAM-DD344C?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS IAM" />
  <img src="https://img.shields.io/badge/Theme-Scalability%20and%20Security-2E7D32?style=flat-square" alt="Theme" />
  <img src="https://img.shields.io/badge/Status-Completed-2E7D32?style=flat-square" alt="Status Completed" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Goal-AWS%20Certified%20Solutions%20Architect%20Associate-232F3E?style=flat-square&logo=amazonaws&logoColor=white" alt="Goal" />
  <img src="https://img.shields.io/badge/Source-Escola%20da%20Nuvem%20%E2%80%93%20Class%20C10%20OUT%20%E2%80%93%20DPCN%2019-0A66C2?style=flat-square" alt="Source" />
  <img src="https://img.shields.io/badge/Language-EN-555555?style=flat-square" alt="Language" />
</p>

---

## 📑 Table of Contents

- [📖 About the Project](#-about-the-project)
- [🎯 Objectives](#-objectives)
- [🧩 Scenario](#-scenario)
- [💼 Business Impact](#-business-impact)
- [🏗️ Architecture](#%EF%B8%8F-architecture)
- [✅ Prerequisites](#-prerequisites)
- [📊 Results](#-results)
- [🔍 Validation](#-validation)
- [💡 Key Takeaways](#-key-takeaways)
- [☁️ AWS Services](#%EF%B8%8F-aws-services)
- [👤 Author](#-author)

---

## 📖 About the Project

This project started as a challenge set by Escola da Nuvem during Architecture Week and is part of my preparation for the **AWS Certified Solutions Architect – Associate** certification. It is the direct continuation of Phase 01 and tells a story of evolution: going from an application that works to a platform that sustains itself with less manual effort.

**Where I started (Phase 01):** I built a 3-tier web application with a DynamoDB table, an Amazon SQS queue separating the frontend from the backend, security groups, an IAM role, and four EC2 instances (two per tier) in private subnets across two Availability Zones, published through an Application Load Balancer. It already delivered the essentials and, reviewing it, I saw three points to evolve: the queue URL and the table name were written inside the code, any resource change required manually adjusting each instance, and an instance that became unavailable could not recover on its own.

**Where I went (Phase 02):** I centralized the configuration in Parameter Store, adjusted the IAM role to read those parameters and allow remote access through Session Manager (with no SSH open), updated the frontend and backend code, replaced the fixed instances with Launch Templates and Auto Scaling Groups, put CloudFront in front of the load balancer, and added a Dead-Letter Queue to the main queue. This project was developed in the `us-west-1` region (Northern California).

This is the second of a series of three projects, in which each phase builds on the previous one, and Phase 03 continues this evolution.

> 💬 *I learned firsthand that a mature architecture is not one that never fails, but one that lets me change configuration, recover from failures, and follow demand without relying on manual work.*

---

## 🎯 Objectives

I organized the objectives in the order the story unfolds: first taking configuration out of the code and protecting access, then giving the application elasticity and the ability to recover, and finally improving delivery to users and the handling of failures.

- 🧰 Centralize the region, the SQS queue URL, and the DynamoDB table name in Parameter Store, taking that information out of the code.
- 🔐 Update the IAM role to allow reading the parameters and remote access through Session Manager, without opening the SSH port.
- 💻 Access the EC2 instances through Session Manager to update the application code.
- 🛠️ Update the frontend and backend code to fetch the configuration from Parameter Store and validate that the flow still works.
- 📐 Create Launch Templates for the frontend and the backend, standardizing instance creation.
- 📈 Configure Auto Scaling Groups with automatic scaling based on CPU usage, integrating the frontend one with the load balancer's target group.
- 🌐 Create an Amazon CloudFront distribution in front of the Application Load Balancer.
- 📮 Create a Dead-Letter Queue and associate it with the main queue to hold messages that fail processing.
- ✅ Validate that the environment works after the changes.

---

## 🧩 Scenario

I stayed in the role of the person responsible for cloud architecture decisions at the company. The Phase 01 application was up and doing its job. The idea of this second phase is to expand the project's scope by adding new AWS tools (Parameter Store, Session Manager, Launch Templates, Auto Scaling, CloudFront, and a Dead-Letter Queue) in order to make the platform more secure, scalable, and easier to maintain: taking fixed configuration out of the code, letting the infrastructure recover and follow demand, and improving how users reach the application. Instead of rebuilding what already worked, I evolved the existing architecture.

The table below summarizes how the environment looked at the end of this phase.

| Parameter | Value |
|---|---|
| AWS Region | `us-west-1` (inferred from the `us-west-1a` and `us-west-1c` AZs visible in the console) |
| Base inherited from Phase 01 | `projeto-vpc`, ALB `projeto-alb-lucasbarretto`, target group `grupo-frontend-lucasbarretto`, queue `fila-registros-lucasbarretto`, and table `tabela-registros-lucasbarretto` |
| Parameter Store | 3 String parameters (Standard tier): `/projeto/lucasbarretto/region`, `/projeto/lucasbarretto/sqs/queue-url`, and `/projeto/lucasbarretto/dynamodb/table-name` |
| IAM role | `ec2-role-lucasbarretto`, with the `AmazonSSMManagedInstanceCore` and `AmazonSSMReadOnlyAccess` policies added to the Phase 01 ones |
| Remote access to instances | Session Manager, with no open SSH port and no key pair |
| Launch templates | `Frontend-lucasbarretto` and `Backend-lucasbarretto` (`t2.micro`, no key pair, EC2 security group, `ec2-role-lucasbarretto` profile, and user data with the updated code) |
| Frontend Auto Scaling Group | `asg-frontend-lucasbarretto`: private1 and private2 subnets, attached to the target group with ELB health checks, desired capacity 1 (minimum 1, maximum 2), and a scaling policy on average CPU of 60% |
| Backend Auto Scaling Group | `asg-backend-lucasbarretto`: private3 and private4 subnets, no load balancer, desired capacity 1 (minimum 1, maximum 2), and a scaling policy on average CPU of 60% |
| CloudFront distribution | `CloudFront-lucasbarretto`: Pay-as-you-go plan, single website or app type, all edge locations, origin on the ALB over HTTP, and no WAF |
| Dead-Letter Queue | `dlq-registros-lucasbarretto`: 14-day retention, 30-second visibility timeout, associated with the main queue with a maximum of 3 receives |

---

## 💼 Business Impact

Phase 01 delivered an application that works. Phase 02 turns it into an application the company can maintain, scale, and protect with less effort. For the company, that means less manual intervention when something changes or fails, cost more aligned with real demand, and a safer entry point for users. Here I look at these improvements through the business lens; in the Architecture section, I come back to them through the technical lens of the AWS Well-Architected Framework.

### Benefits compared to Phase 01

| Aspect | Phase 01 (before) | Phase 02 (after) | Benefit for the business |
|---|---|---|---|
| Application configuration | Queue URL and table name written inside the code | Values stored in Parameter Store and read by the application when it starts | Changing a resource now means updating a parameter instead of editing the code of each instance |
| Failure recovery | Fixed instances: if one became unavailable, it did not come back on its own | Auto Scaling Groups keep the desired capacity and replace instances with problems | Lower risk of prolonged downtime and less manual intervention |
| Demand variation | Fixed capacity, prone to overload at peaks and idle instances at low demand | Automatic scaling on CPU, between 1 and 2 instances per tier | Capacity more aligned with demand, with cost proportional to usage within the defined limits |
| Instance creation | Manual configuration of each instance | Launch Templates standardize new instances | New instances come up identical, with no rework and less chance of human error |
| Administrative access | Instances with no key pair and no public IP, and no way to administer them | Session Manager, authenticated by IAM, with no open SSH port | Access controlled by permissions without widening the attack surface |
| Delivery to users | Direct access to the load balancer, over HTTP | CloudFront in front of the ALB, with HTTPS between the user and CloudFront | A safer connection for the user and content delivered from points of presence closer to them, which helps reduce latency |
| Failed messages | A message that failed kept returning to the main queue, with nowhere to be analyzed | The Dead-Letter Queue receives the message after 3 receives, with 14-day retention | Problematic messages are kept for analysis and reprocessing without blocking the flow |

### Why the company should adopt these improvements

The main reason is that they reduce manual work and the dependence on people to keep the environment running. A setting that changes in a single place, instances that replace themselves, and capacity that follows demand lower the risk of human error and the time of unavailability. From a security standpoint, swapping key-and-open-port access for Session Manager and putting CloudFront in front of the application reduces exposure. And from a continuity standpoint, the DLQ makes sure a problematic message is not lost. All of these improvements use managed AWS services, so the team spends less time operating infrastructure and more time evolving the application.


---

## 🏗️ Architecture

Placing the two versions side by side tells the story of this phase well: the main flow stays the same, and what changes are the layers I added around it.

### Phase 01 Architecture

<div align="center"><img src="../aws-resilient-web-platform-part-01/docs/images/proj1_EN.drawio.png" alt="Architecture diagram developed in Phase 01 of the resilient 3-tier web platform" width="1000" /></div>

*Figure: Architecture diagram developed in Phase 01 of the resilient 3-tier web platform.*

**Review of the proposal:** Phase 01 proposed hosting a 3-tier web application (frontend, backend, and database) in a scalable, resilient, and secure way, applying good practices for database, messaging, and compute. To do that, I split the application into independent tiers, connected the frontend and backend through a queue instead of a direct call, and left only the load balancer exposed to the internet. It is a common design for legacy applications, for processing that takes several minutes, and for cases that require more control and customization by the company.

The decisions that support this proposal:

- 🔗 **Decoupling:** the SQS queue separates the frontend from the backend, so a delay or failure in one tier does not take down the other.
- 🌍 **Resilience:** instances spread across two Availability Zones keep the application up if one of them becomes unavailable.
- 🔒 **Security:** instances in private subnets, with only the load balancer exposed and permissions granted by an IAM role, with no keys stored on the machines.
- 🗄️ **Persistence:** DynamoDB stores the processed records durably.

**How the flow works:**

1. The user reaches the application through the **Application Load Balancer**, the only component exposed to the internet.
2. The ALB distributes requests across the **frontend** EC2 instances, which sit in private subnets across two Availability Zones.
3. When the user submits data, the frontend does not call the backend directly: it publishes a message to the **SQS** queue (*Send Message* in the diagram).
4. The **backend** EC2 instances, also private and in different Availability Zones, poll the queue (*Receives Message*), process each message, and remove it from the queue.
5. The backend writes the result to **DynamoDB**.
6. The **NAT Gateways**, in the public subnets and connected to the **Internet Gateway**, give the private instances a way out to the internet without allowing inbound connections.

**Where the evolution begins:** this base worked, and it is from it that I see the opportunities of Phase 02: taking fixed configuration out of the code, letting the infrastructure recover and follow demand, and improving how users reach the application.

### Phase 02 Architecture (New Version)

<div align="center"><img src="docs/images/proj2_EN.drawio.png" alt="Architecture diagram developed in Phase 02, with CloudFront, Application Load Balancer, frontend and backend Auto Scaling Groups, SQS with Dead-Letter Queue, DynamoDB, Session Manager, and Parameter Store" width="1000" /></div>

*Figure: Diagram of the new version of the architecture, developed in Phase 02 of the web platform.*

**The idea behind it:** keep the main flow of Phase 01 intact and add layers around it, each one answering one of the points of evolution identified.

**What I added compared to Phase 01:**

| New component | Where it appears in the diagram | What it adds |
|---|---|---|
| **CloudFront** | To the left of the ALB, between the users and the load balancer | A new entry point, with HTTPS between the user and CloudFront |
| **Launch Templates and Auto Scaling Groups** | Dashed orange boxes around the frontend and the backend | Standardized instances, automatic replacement, and CPU-based scaling between 1 and 2 instances per tier |
| **Dead-Letter Queue** | Above the SQS queue | Destination for messages that fail after 3 receives, with 14-day retention |
| **Parameter Store** | Bottom of the diagram | Region, queue URL, and table name kept outside the code |
| **Session Manager** | Bottom of the diagram | Access to the instances without SSH, authenticated by IAM |

**How the flow works now** (the new parts are in bold):

1. The user reaches the application through **CloudFront**, which forwards requests to the Application Load Balancer. The two-way arrow in the diagram represents the request going out and the response coming back.
2. The ALB distributes traffic across the frontend instances, now managed by an **Auto Scaling Group** that spans both Availability Zones.
3. The frontend publishes the message to the SQS queue, as in Phase 01.
4. The backend instances, also in an **Auto Scaling Group**, poll the queue, process the messages, and write the result to DynamoDB.
5. If a message fails repeatedly (after 3 receives), SQS sends it to the **Dead-Letter Queue** instead of letting it keep returning to the main queue.
6. The applications read the region, the queue URL, and the table name from **Parameter Store**, and **Session Manager** lets me administer the instances without opening SSH.

What did not change: the SQS queue, DynamoDB, the public and private subnets, the NAT Gateways, and the Internet Gateway remain as in Phase 01.

**Expected benefits by AWS Well-Architected Framework pillar:**

| Pillar | What I added | Expected benefit compared to Phase 01 |
|---|---|---|
| 🛠️ Operational Excellence | Parameter Store, Launch Templates, and Session Manager | Configuration changed in one place, instances always created the same way, and administration without SSH, with less manual work and less chance of human error |
| 🔒 Security | Session Manager and CloudFront with HTTPS | Administration with no open port 22 and no keys, with access controlled by IAM, and an encrypted connection between the user and CloudFront |
| 🛡️ Reliability | Auto Scaling Groups across two Availability Zones and the Dead-Letter Queue | Instances with problems are replaced automatically and messages that fail are kept instead of being lost |
| ⚡ Performance Efficiency | CloudFront and automatic CPU-based scaling | Content delivered from points of presence closer to the user and capacity that follows CPU usage |
| 💰 Cost Optimization | Automatic scaling between 1 and 2 instances per tier | Instead of two fixed instances per tier, the baseline becomes one instance, with the second joining only when the load calls for it |
| 🌱 Sustainability | Automatic scaling | Fewer idle resources when demand drops, an indirect contribution of this phase |

These benefits are expected and follow from the architecture decisions. The business view is in [💼 Business Impact](#-business-impact).

---

## ✅ Prerequisites

- An active AWS account.
- All Phase 01 resources up and running (VPC, DynamoDB table, SQS queue, security groups, IAM role, target group, and Application Load Balancer).
- An up-to-date web browser (Firefox or Chrome, since many browsers block plain HTTP access).
- IAM permissions to use Systems Manager, EC2, Auto Scaling, CloudFront, SQS, and DynamoDB.
- A text editor to prepare the code files and the launch templates' user data (I used VSCode).
- Intermediate familiarity with the AWS Management Console.

> ⚠️ **Note:** Training environment with restricted IAM permissions.

---

## 📊 Results

I organized the results in the order the phase happened: first the configuration left the code (Figures 1 and 2), then I confirmed the flow kept working (Figures 3 and 4), next I made the tiers elastic and able to recover (Figures 5 and 6), and finally I put CloudFront at the entrance (Figure 7). The code files and the test table complete the record.

### 📸 Figure 1 – Parameters created in Parameter Store

Everything starts with configuration. In this step, I opened Parameter Store and filtered the list by my name to check the three parameters I created. All of them are of type String, in the Standard tier, and follow the `/projeto/lucasbarretto/` path: `dynamodb/table-name`, `region`, and `sqs/queue-url`. The list shows only names and modification dates, so the values, which include the queue URL, do not appear.

<div align="center"><img src="docs/images/parameters.png" alt="Parameter Store with three String parameters under the /projeto/lucasbarretto path" width="800" /></div>

*Figure 1: Parameter Store, My parameters tab, filtered by "lucasbarretto", listing the parameters /projeto/lucasbarretto/dynamodb/table-name, /projeto/lucasbarretto/region, and /projeto/lucasbarretto/sqs/queue-url, all Standard tier, type String and data type text, modified on 12/04/2026 (GMT).*

### 📸 Figure 2 – Web application with the updated code

With the parameters in place, the next question was whether the application used them. With the frontend running the updated code, which fetches the region and the queue URL from Parameter Store, I submitted a request through the form. The page answered with the green success message, and the text changed from Phase 01: instead of "Request ID", it now shows just "ID" followed by the identifier, which is the format of the new code. This indicates that the updated frontend version came up and managed to read the parameters.

<div align="center"><img src="docs/images/frontend-test.png" alt="Frontend Web Application page with a green success message showing the request ID in the new format" width="800" /></div>

*Figure 2: "Frontend Web Application" page showing the success message in the new format, "Request submitted successfully! ID:" followed by the request identifier.*

### 📸 Figure 3 – Processed records in the DynamoDB table

The flow had to reach the database, so I checked the `tabela-registros-lucasbarretto` table using the explore items option. The scan returned 6 items, all with `status` equal to `processed`. Five of them are the Phase 01 records, and the sixth, with the text "Say My Name" and `processedAt` on 12/04/2026 (UTC), comes after the others, which shows the backend keeps writing new records.

<div align="center"><img src="docs/images/dynamodb.png" alt="tabela-registros-lucasbarretto table in DynamoDB with 6 processed items" width="800" /></div>

*Figure 3: DynamoDB items explorer for the tabela-registros-lucasbarretto table, with a completed scan returning 6 items and showing the requestId, data, processedAt, and status columns, with status value "processed".*

### 📸 Figure 4 – SQS queue monitoring

The queue tells the other half of the path. On the main queue's monitoring tab, the charts show one message sent, one received, and one deleted in the period, while the age of the oldest message and the delayed, not-visible, and visible message metrics stayed at zero. In other words, the message was consumed right after arriving, without building a waiting line. The sent message size shows as 125 bytes, and the empty receives metric varies only slightly, which is consistent with the backend workers polling the queue continuously.

<div align="center"><img src="docs/images/sqs.png" alt="SQS queue monitoring charts showing messages sent, received, and deleted" width="800" /></div>

*Figure 4: SQS queue monitoring, 3-hour window in UTC, with charts for the age of the oldest message, delayed, not-visible, and visible messages, empty receives, deleted, received, and sent messages, and sent message size.*

### 📸 Figure 5 – Frontend Auto Scaling Group

With the flow validated, I moved on to elasticity. In this step, I opened the `asg-frontend-lucasbarretto` Auto Scaling Group and checked the overview: desired capacity 1, scaling limits from 1 to 2, and status "At desired capacity". The launch template is `Frontend-lucasbarretto` (Default version, `t2.micro`), and the group covers two subnets, one in `us-west-1a` and another in `us-west-1c`, with balanced best effort distribution. The group ARN and the Owner field are redacted.

<div align="center"><img src="docs/images/asg-frontend-lucasbarretto.png" alt="Details of the asg-frontend-lucasbarretto Auto Scaling Group with desired capacity 1 and limits from 1 to 2" width="800" /></div>

*Figure 5: Details of the asg-frontend-lucasbarretto Auto Scaling Group, with desired capacity 1, scaling limits from 1 to 2, status "At desired capacity", launch template Frontend-lucasbarretto, instance type t2.micro, and two subnets in the us-west-1c and us-west-1a zones. ARN and Owner redacted.*

### 📸 Figure 6 – Backend Auto Scaling Group

I ran the same check on the `asg-backend-lucasbarretto` Auto Scaling Group. It also shows desired capacity 1, limits from 1 to 2, and status "At desired capacity", using the `Backend-lucasbarretto` launch template (Default version, `t2.micro`) and two subnets in `us-west-1a` and `us-west-1c`. The group ARN and the Owner field are redacted.

<div align="center"><img src="docs/images/asg-backend-lucasbarretto.png" alt="Details of the asg-backend-lucasbarretto Auto Scaling Group with desired capacity 1 and limits from 1 to 2" width="800" /></div>

*Figure 6: Details of the asg-backend-lucasbarretto Auto Scaling Group, with desired capacity 1, scaling limits from 1 to 2, status "At desired capacity", launch template Backend-lucasbarretto, instance type t2.micro, and two subnets in the us-west-1c and us-west-1a zones. ARN and Owner redacted.*

### 📸 Figure 7 – CloudFront distribution

Finally, the front door. Here I validated the `CloudFront-lucasbarretto` distribution. The general screen shows the Pay-as-you-go plan, the "Single website or app" description, the price class that uses all edge locations, and support for the HTTP/2, HTTP/1.1, and HTTP/1.0 versions, with logging turned off. The distribution domain name appears at the top and the ARN is redacted. The Application Load Balancer origin comes from the options I chose at creation and does not appear on this screen.

<div align="center"><img src="docs/images/cloudfront.png" alt="Details of the CloudFront-lucasbarretto distribution on the Pay-as-you-go plan" width="800" /></div>

*Figure 7: Details of the CloudFront-lucasbarretto distribution (Standard), with Pay-as-you-go plan, "Single website or app" description, price class "Use all edge locations (best performance)", supported HTTP versions HTTP/2, HTTP/1.1, and HTTP/1.0, and logging turned off. ARN redacted.*

### 💻 Commands executed in the Session Manager sessions and in the launch templates

The files I used to update the applications and to build the launch templates are versioned in the `docs/code/` folder. I do not paste the commands in the body of this document; I link each file instead.

| File | Related step | Link |
|---|---|---|
| `session-manager-frontend.txt` | Session Manager session on the frontend: application code update and service restart | [session-manager-frontend.txt](docs/code/session-manager/session-manager-frontend.txt) |
| `session-manager-backend.txt` | Session Manager session on the backend: worker code update and service restart | [session-manager-backend.txt](docs/code/session-manager/session-manager-backend.txt) |
| `frontend-lucasbarretto-code-phase2.sh` | Phase 02 version of the frontend code, which reads the region and the queue URL from Parameter Store | [frontend-lucasbarretto-code-phase2.sh](docs/code/session-manager/frontend-lucasbarretto-code-phase2.sh) |
| `backend-lucasbarretto-code-phase2.sh` | Phase 02 version of the backend code, which reads the region, the queue URL, and the table name from Parameter Store | [backend-lucasbarretto-code-phase2.sh](docs/code/session-manager/backend-lucasbarretto-code-phase2.sh) |
| `Frontend-lucasbarretto.txt` | User data of the frontend launch template, used by the `asg-frontend-lucasbarretto` Auto Scaling Group | [Frontend-lucasbarretto.txt](docs/code/launch-templates/Frontend-lucasbarretto.txt) |
| `Backend-lucasbarretto.txt` | User data of the backend launch template, used by the `asg-backend-lucasbarretto` Auto Scaling Group | [Backend-lucasbarretto.txt](docs/code/launch-templates/Backend-lucasbarretto.txt) |

### 🧪 Tests and actions performed

| Test / Action Performed | Observed Result | Status |
|---|---|---|
| I created the region, SQS queue URL, and table name parameters in Parameter Store | Three String parameters in the Standard tier under the `/projeto/lucasbarretto/` path (Figure 1) | ✅ |
| I attached `AmazonSSMManagedInstanceCore` and `AmazonSSMReadOnlyAccess` to the `ec2-role-lucasbarretto` role | Role enabled to read the parameters and for Session Manager access; the updated application came up reading the parameters (Figure 2) | ✅ |
| I accessed the frontend and backend instances through Session Manager | Sessions opened with no SSH port and no key pair, as the lab guide describes | ✅ |
| I updated the frontend code to fetch the configuration from Parameter Store and restarted the service | The page answered with the success message in the new format (Figure 2) | ✅ |
| I updated the backend code to fetch the configuration from Parameter Store and restarted the service | New records processed in the table and message consumed right after sending (Figures 3 and 4) | ✅ |
| I created the `Frontend-lucasbarretto` and `Backend-lucasbarretto` launch templates and switched to instances managed by the Auto Scaling Groups instead of the fixed ones | Templates in use in both groups, Default version and `t2.micro` (Figures 5 and 6) | ✅ |
| I created the `asg-frontend-lucasbarretto` Auto Scaling Group attached to the target group | Desired capacity 1, limits from 1 to 2, and status "At desired capacity" (Figure 5) | ✅ |
| I created the `asg-backend-lucasbarretto` Auto Scaling Group | Desired capacity 1, limits from 1 to 2, and status "At desired capacity" (Figure 6) | ✅ |
| I created the `CloudFront-lucasbarretto` distribution with the Application Load Balancer as origin | Distribution created on the Pay-as-you-go plan, with all edge locations (Figure 7) | ✅ |
| I created the `dlq-registros-lucasbarretto` Dead-Letter Queue and associated it with the main queue with a maximum of 3 receives | DLQ set to receive the messages that fail after 3 receives, with 14-day retention, as the lab guide describes | ✅ |

---

## 🔍 Validation

To close the story, here is the evidence that the new layers work and that the Phase 01 flow remains intact.

| Status | Item Tested | Observed Result |
|---|---|---|
| ✅ | Parameters in Parameter Store | Three String parameters in the Standard tier under `/projeto/lucasbarretto/` (Figure 1) |
| ✅ | Application with the updated code | Page answering with the success message in the new format, "ID:" (Figure 2) |
| ✅ | Persistence in DynamoDB | 6 items returned, all with `status` equal to `processed`, including a new record on top of the 5 from Phase 01 (Figure 3) |
| ✅ | SQS queue consumption | Message sent, received, and deleted, with no messages waiting (Figure 4) |
| ✅ | Frontend Auto Scaling Group | Desired capacity 1, limits from 1 to 2, status "At desired capacity", and two subnets (Figure 5) |
| ✅ | Backend Auto Scaling Group | Desired capacity 1, limits from 1 to 2, status "At desired capacity", and two subnets (Figure 6) |
| ✅ | CloudFront distribution | `CloudFront-lucasbarretto` distribution created, on the Pay-as-you-go plan (Figure 7) |

Taken together, the evidence shows I added the new layers without breaking what already worked: the application still receives requests, the queue still decouples the frontend from the backend, and the database still receives the records.

---

## 💡 Key Takeaways

If Phase 01 taught me how to build a resilient application, Phase 02 taught me how to keep it running with less manual effort. These are the main takeaways:

- 🧰 **Configuration outside the code:** I learned firsthand that Parameter Store lets me keep the region, queue URL, and table name in one place, which avoids editing the code of each instance on every change.
- 🔑 **SecureString for what is sensitive:** I understood that the String type works well when the values are not secrets, and that sensitive data, such as passwords, should use SecureString with KMS encryption.
- 💻 **Access without SSH:** I saw how Session Manager opens a terminal on the instance with IAM authentication, with no port 22, no key pair, and no public IP.
- 📐 **Launch Templates:** I understood that the launch template stores the instance configuration and makes sure every new machine comes up identical to the others.
- 📈 **Auto Scaling and recovery:** I analyzed how the Auto Scaling Group keeps the desired capacity, replaces instances with problems, and adjusts the number of instances based on a CPU usage target.
- 🌐 **CloudFront in front of the ALB:** I noticed that CloudFront delivers content from points of presence close to the user, with HTTPS on the user side and HTTP up to the load balancer.
- 📮 **Dead-Letter Queue:** I understood that the DLQ keeps the messages that were not processed after a maximum number of receives, preserving them for analysis instead of losing them.
- 🧠 **Relevance for the exam:** The concepts of Auto Scaling with Launch Templates and scaling policies, CloudFront as a distribution layer, SQS with Dead-Letter Queue and visibility timeout, Systems Manager (Parameter Store and Session Manager), and permissions through IAM Roles come up often in SAA-C03 questions, especially in high availability, scalability, decoupling, and security scenarios.

With configuration outside the code, infrastructure able to recover, and an entry point closer to the user, the platform is ready for the next stage of the series.

---

## ☁️ AWS Services

<p>
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2%20Auto%20Scaling-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2 Auto Scaling" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20CloudFront-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon CloudFront" />
  <img src="https://img.shields.io/badge/Networking-Elastic%20Load%20Balancing-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Elastic Load Balancing" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square&logo=amazondynamodb&logoColor=white" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Management-AWS%20Systems%20Manager-232F3E?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS Systems Manager" />
  <img src="https://img.shields.io/badge/Security-AWS%20IAM-DD344C?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS IAM" />
</p>

| Service | Role in the Lab |
|---|---|
| Amazon EC2 Auto Scaling (Launch Templates and Auto Scaling Groups) | Standardized instance creation, kept the desired capacity of frontend and backend, and began scaling each tier according to CPU usage |
| Amazon CloudFront | Began sitting in front of the Application Load Balancer as the users' entry point, with HTTPS between the user and CloudFront |
| Elastic Load Balancing (ALB and target group) | Kept distributing traffic across the frontends, now integrated with the frontend Auto Scaling Group |
| Amazon SQS (main queue and Dead-Letter Queue) | Kept the frontend and backend decoupled and began holding in the DLQ the messages that fail after 3 receives |
| Amazon DynamoDB | Kept persistently storing the requests processed by the backend |
| AWS Systems Manager (Parameter Store and Session Manager) | Centralized the application configuration and allowed remote access to the instances without SSH |
| AWS IAM | Gained the policies that let the instances read the parameters and use Session Manager |

---

## 👤 Author

**Lucas Barretto**

<p>
  <a href="https://www.linkedin.com/in/lucaspimentabarretto"><img src="https://img.shields.io/badge/LinkedIn-Lucas%20Barretto-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
  <a href="https://github.com/lbarretto"><img src="https://img.shields.io/badge/GitHub-lbarretto-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>
</p>

---

<p align="center">Lab completed as part of the Escola da Nuvem program, Class C10 OUT – DPCN 19 🚀</p>
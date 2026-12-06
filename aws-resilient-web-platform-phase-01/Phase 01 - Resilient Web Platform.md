<h1 align="center">🏗️ Phase 01 – Resilient 3-Tier Web Platform</h1>

<div align="center"><img src="docs/images/cover_pt1.jpg" alt="Part 01 Cover – Resilient 3-Tier Web Platform" width="1000" /></div>

<p align="center"><strong>Web application with ALB, EC2, SQS, and DynamoDB across multiple Availability Zones</strong></p>

<p align="center">
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2" />
  <img src="https://img.shields.io/badge/Networking-Elastic%20Load%20Balancing-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Elastic Load Balancing" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square&logo=amazondynamodb&logoColor=white" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Security-AWS%20IAM-DD344C?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS IAM" />
  <img src="https://img.shields.io/badge/Theme-Resilient%203--Tier%20Architecture-2E7D32?style=flat-square" alt="Theme" />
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

This project started as a challenge set by Escola da Nuvem during Architecture Week and is part of my preparation for the **AWS Certified Solutions Architect – Associate** certification. It is the starting point of an evolution story in three phases, where I build the foundation of a resilient web application on AWS.

**What I built:** I built a 3-tier web application (frontend, backend, and database) from scratch, provisioning a DynamoDB table to store the records, an Amazon SQS queue to separate the frontend from the backend, security groups, an IAM role, and four EC2 instances (two per tier) in private subnets across two Availability Zones, published through an internet-facing Application Load Balancer. This project was developed using the `us-west-1` (N. California) region.

This is the first of a series of three projects, in which each phase builds on the previous one.

> 💬 *I learned firsthand that decoupling the frontend and backend with a queue keeps a failure in one tier from taking down the other, and that spreading instances across more than one AZ keeps the application up even if a zone becomes unavailable.*

---

## 🎯 Objectives

I organized the objectives in the order I built the architecture: first data and messaging, then security, next compute, and finally user delivery and validation.

- 🗄️ Create a DynamoDB table to store processed requests for the long term.
- 📨 Create a standard Amazon SQS queue to receive the requests sent by the frontend and decouple the tiers.
- 🛡️ Build two security groups, one for the Application Load Balancer and one for the EC2 instances, restricting instance traffic to the load balancer.
- 🔐 Define an IAM role that lets the EC2 instances consume from SQS and write to DynamoDB, without storing access keys on the machines.
- 🖥️ Launch two frontend and two backend EC2 instances in private subnets, in different Availability Zones.
- 🎯 Register the frontend instances in a target group with health checks.
- ⚖️ Publish the application through an internet-facing Application Load Balancer.
- ✅ Validate the end-to-end flow, from the browser to the record written in DynamoDB.

---

## 🧩 Scenario

I took on the role of the person responsible for cloud architecture decisions at the company. The challenge was to host a 3-tier web application that keeps working in the face of failures while keeping the exposure surface minimal. I started from an existing VPC, with public and private subnets split across two Availability Zones, and built the remaining layers on top of it.

The table below summarizes how the environment looked at the end of this phase.

| Parameter | Value |
|---|---|
| AWS Region | `us-west-1` (inferred from the `us-west-1a` and `us-west-1c` AZs shown in the console) |
| VPC | `projeto-vpc` (pre-existing) |
| Subnets | 2 public and 4 private, spread across 2 AZs (CIDR blocks: not provided in the lab guide) |
| DynamoDB table | `tabela-registros-lucasbarretto` (partition key `requestId`, type String) |
| SQS queue | `fila-registros-lucasbarretto` (Standard type) |
| ALB security group | `loadbalancer-sg-lucasbarretto` (inbound HTTP from any IPv4 source) |
| EC2 security group | `ec2-sg-lucasbarretto` (inbound HTTP only from the ALB security group) |
| IAM role | `ec2-role-lucasbarretto` (`AmazonDynamoDBFullAccess` and `AmazonSQSFullAccess` policies) |
| Instances | `frontend1`, `frontend2`, `backend1`, and `backend2` (suffix `-lucasbarretto`), Amazon Linux 2023 AMI, `t2.micro`, no key pair, no public IP |
| Target group | `grupo-frontend-lucasbarretto` (instances, HTTP:80, HTTP1, health check on path `/` every 10 seconds) |
| Application Load Balancer | `projeto-alb-lucasbarretto` (internet-facing, IPv4, public subnets, HTTP:80 listener) |

---

## 💼 Business Impact

Receiving user requests and processing them reliably is a common need in companies, especially in legacy systems, in tasks that take several minutes to finish, or in applications that require more control and customization by the team. This solution is relevant because it addresses three risks that usually worry the business: going offline, losing data when one part fails, and exposing more than necessary to the internet. Here I look at the solution through the business lens; in the Architecture section, I come back to it through the technical lens of the AWS Well-Architected Framework.

| Business need | How the solution addresses it | Impact |
|---|---|---|
| Keep the application available despite failures | Two instances per tier in different Availability Zones, behind a load balancer with health checks | If a zone or instance fails, traffic keeps flowing to the healthy instance, reducing the risk of downtime |
| Avoid losing requests when processing fails or is delayed | SQS queue between frontend and backend: the message stays in the queue until the backend processes and deletes it | The site keeps accepting submissions even with a slow or offline backend, and processing resumes where it left off |
| Reduce the attack surface | Instances in private subnets with no public IP, only the load balancer exposed, and chained security groups | Lower chance of unauthorized access to the instances |
| Protect company credentials | IAM role attached to the instances, with temporary credentials | No access keys stored on the machines, which lowers the risk of leakage |
| Keep a history of requests | DynamoDB table, a managed service | Records stored durably, without the team having to administer a database server |
| Grow without rebuilding everything | Independent, decoupled tiers | Each tier can be scaled separately as demand changes |

> ℹ️ **Note:** I did not measure business indicators (cost, response time, or availability percentage) in this lab. The impacts above are qualitative and follow from the architecture decisions. In a real environment, I would also restrict the IAM policies to specific resources instead of using the lab's full-access policies.

---

## 🏗️ Architecture

### Developed Architecture

<div align="center"><img src="docs/images/proj1_EN.drawio.png" alt="Developed architecture diagram of the resilient 3-tier web platform" width="1000" /></div>

*Figure: Developed architecture diagram of the resilient 3-tier web platform.*

**Review of the proposal:** Phase 01 proposed hosting a 3-tier web application (frontend, backend, and database) in a scalable, resilient, and secure way, applying good practices for database, messaging, and compute. To do that, I split the application into independent tiers, connected the frontend and backend through a queue instead of a direct call, and left only the load balancer exposed to the internet. It is a common design for legacy applications, for processing that takes several minutes, and for cases that require more control and customization by the company.

The decisions that support this proposal:

- 🔗 **Decoupling:** the SQS queue separates the frontend from the backend, so a delay or failure in one tier does not take down the other.
- 🌍 **Resilience:** instances spread across two Availability Zones keep the application up if one of them becomes unavailable.
- 🔒 **Security:** instances in private subnets, with only the load balancer exposed and permissions granted by an IAM role, with no keys stored on the machines.
- 🗄️ **Persistence:** DynamoDB stores the processed records durably.

**How the flow works:**

1. The user reaches the application through the **Application Load Balancer**, the only component exposed to the internet.
2. The ALB distributes requests across the **frontend** EC2 instances, which sit in private subnets across two Availability Zones.
3. When the user submits data, the frontend publishes a message to the **SQS** queue instead of calling the backend directly (*Send Message* in the diagram).
4. The **backend** EC2 instances, also private and in different Availability Zones, poll the queue (*Receives Message*), process each message, and remove it from the queue.
5. The backend writes the result to **DynamoDB**.
6. The **NAT Gateways**, in the public subnets and connected to the **Internet Gateway**, give the private instances a way out to the internet without allowing inbound connections.

**Expected benefits by AWS Well-Architected Framework pillar:**

| Pillar | What I built | Expected benefit |
|---|---|---|
| 🛠️ Operational Excellence | Startup scripts in the EC2 instances' user data | I automated the initial setup and startup of the applications, though configuration changes still require adjusting the scripts on the instances |
| 🔒 Security | Private subnets with no public IP, only the ALB exposed, chained security groups, and an IAM role on the EC2 instances | Smaller attack surface and temporary credentials with no access keys stored on the machines (in production, I would restrict the IAM policies to specific resources) |
| 🛡️ Reliability | Two instances per tier across two Availability Zones, target group with health checks, and an SQS queue between frontend and backend | The application keeps serving requests if a zone or instance fails, and the queue preserves messages if the backend slows down or goes offline |
| ⚡ Performance Efficiency | Decoupled tiers with Amazon SQS, ALB distributing requests across `t2.micro` instances, and DynamoDB | Limited contribution in this phase: decoupling avoids directly blocking the frontend and the database is managed, but compute capacity is fixed |
| 💰 Cost Optimization | Four fixed `t2.micro` EC2 instances (two per tier) and managed services (SQS and DynamoDB) | Limited contribution in this phase: I kept four fixed instances running at all times to ensure multi-AZ availability, without adjusting capacity to demand |
| 🌱 Sustainability | Fixed `t2.micro` capacity with managed services (ALB, SQS, and DynamoDB) | Limited contribution in this phase: managed services avoid dedicated queue and database servers, while the EC2 instances stay running even during low demand |

These benefits are expected and follow from the architecture decisions. The business view is in [💼 Business Impact](#-business-impact).

**Where the evolution begins:** this base worked, and it is from it that I see the points of evolution: taking the queue URL and the table name out of the code, reducing manual adjustments on each resource change, and letting the infrastructure recover and follow demand.

---

## ✅ Prerequisites

- An active AWS account.
- An up-to-date web browser (Firefox or Chrome, since many browsers block plain HTTP access).
- IAM permissions to use EC2, ELB, SQS, and DynamoDB.
- A text editor to adjust the `.sh` files (I used VSCode).
- Intermediate familiarity with the AWS Management Console.
- A pre-built VPC with 2 public and 4 private subnets across two Availability Zones.
- An Internet Gateway and a NAT Gateway already in place in the VPC.

> ⚠️ **Note:** Training environment with restricted IAM permissions.

---

## 📊 Results

I organized the results in the order I validated the architecture: first the instances running across both Availability Zones (Figure 1), then the health of the target group on the load balancer (Figure 2), next the submission through the web application and the SQS queue consumption (Figures 3 and 4), and finally the records written in DynamoDB (Figure 5). The code files and the test table complete the record.

### 📸 Figure 1 – EC2 instances running across the two Availability Zones

Everything starts with the compute layer. In this step, I checked the EC2 console for the four instances I launched for the application, filtered by my name. All of them show as running, of type `t2.micro`, with 2/2 status checks passed, and the zone split is visible: `frontend1` and `backend1` in `us-west-1a`, `frontend2` and `backend2` in `us-west-1c`.

<div align="center"><img src="docs/images/ec2-instances.png" alt="List of four running EC2 instances spread across the us-west-1a and us-west-1c zones" width="800" /></div>

*Figure 1: EC2 instances console showing frontend1, backend1, frontend2, and backend2 with "Running" state, t2.micro type, 2/2 status checks passed, and zones us-west-1a and us-west-1c.*

### 📸 Figure 2 – Frontend target group with both targets healthy

With the instances up, I moved on to checking the web tier's load balancing. Here I validated the health of the web tier. I opened the `grupo-frontend-lucasbarretto` target group, associated with `projeto-alb-lucasbarretto`, and confirmed that both frontend instances were registered on port 80 and reporting Healthy, one in each AZ. The counters show 2 healthy targets and none unhealthy.

<div align="center"><img src="docs/images/grupo-frontend-lucasbarretto.png" alt="Details of the grupo-frontend-lucasbarretto target group with 2 healthy targets in the us-west-1a and us-west-1c zones" width="800" /></div>

*Figure 2: Details of the grupo-frontend-lucasbarretto target group (Instance type, HTTP:80, HTTP1) with 2 healthy and 0 unhealthy targets. The Targets tab lists frontend1 in us-west-1a and frontend2 in us-west-1c, both Healthy. The group ARN is redacted.*

### 📸 Figure 3 – Web application confirming the request submission

Next, I tested the application through the browser like an end user. In this step, I opened the application through the Application Load Balancer's DNS name, typed some text into the form, and submitted it. The page answered with the green success message and displayed the request identifier, which shows the frontend reached SQS through the IAM role.

<div align="center"><img src="docs/images/Frontend%20Web%20Application.png" alt="Frontend Web Application page with a green message confirming the request was submitted, including the Request ID" width="800" /></div>

*Figure 3: "Frontend Web Application" page showing the success message with the Request ID right after a request was submitted through the form.*

### 📸 Figure 4 – SQS queue monitoring

With the submission confirmed, I followed how the queue behaved along the way. Here I analyzed the monitoring tab of the `fila-registros-lucasbarretto` queue, a Standard queue with SSE-SQS encryption. The charts show the age of the oldest message growing while a message was waiting and then dropping to zero, while the delayed and not-visible message metrics stayed at zero. This is consistent with the lab sequence: I sent messages before bringing up the backend and, once the backend instances came online, they started consuming the queue. The queue ARN and URL are redacted.

<div align="center"><img src="docs/images/fila-registros-lucasbarretto.png" alt="Details and Monitoring tab of the fila-registros-lucasbarretto SQS queue with metric charts" width="800" /></div>

*Figure 4: Details of the fila-registros-lucasbarretto queue (Standard type, SSE-SQS encryption) with the Monitoring tab open, showing charts for approximate age of oldest message, delayed messages, not-visible messages, visible messages, empty receives, and deleted messages. ARN and URL redacted.*

### 📸 Figure 5 – Processed records in the DynamoDB table

Finally, I confirmed whether the processing reached the database. To close the end-to-end validation, I used the explore items option on the `tabela-registros-lucasbarretto` table and ran a scan. It returned 5 items, all with the `status` field set to `processed`, along with `requestId`, `data`, and `processedAt`. The `requestId` prefix of the third item matches the Request ID shown in Figure 3, which ties the submission made in the browser to the record written by the backend.

<div align="center"><img src="docs/images/tabela-registros-lucasbarretto.png" alt="tabela-registros-lucasbarretto table in DynamoDB with 5 processed items" width="800" /></div>

*Figure 5: DynamoDB items explorer for the tabela-registros-lucasbarretto table, with a completed scan returning 5 items and showing the requestId, data, processedAt, and status columns, with status value "processed".*

### 💻 Commands executed in the instance provisioning session

The two scripts I used in the user data field of the instances are versioned in the `docs/code/` folder. I do not paste the commands in the body of this document; I link each file instead.

| File | Related step | Link |
|---|---|---|
| `frontend-lucasbarretto-code.sh` | User data for the `frontend1` and `frontend2` instances: installs the dependencies and starts the web application that sends requests to the SQS queue | [frontend-lucasbarretto-code.sh](docs/code/frontend-lucasbarretto-code.sh) |
| `backend-lucasbarretto-code.sh` | User data for the `backend1` and `backend2` instances: installs the dependencies and starts the worker that reads the SQS queue and writes the records to DynamoDB | [backend-lucasbarretto-code.sh](docs/code/backend-lucasbarretto-code.sh) |

### 🧪 Tests and actions performed

| Test / Action Performed | Observed Result | Status |
|---|---|---|
| I created the DynamoDB table with `requestId` (String) as the partition key | Table ready to receive the records processed by the backend | ✅ |
| I created the standard SQS queue | Queue available to receive the messages sent by the frontend | ✅ |
| I created the ALB and EC2 security groups | ALB inbound open to HTTP and EC2 inbound restricted to the ALB security group, as the lab guide describes | ✅ |
| I created the IAM role for the EC2 instances with DynamoDB and SQS access | Role attached to all four instances; sending to SQS and writing to DynamoDB worked, which indicates effective permissions | ✅ |
| I launched the two frontend and the two backend instances in private subnets, with no automatically assigned public IP | All 4 instances were running, of type `t2.micro`, with 2/2 status checks passed (Figure 1) | ✅ |
| I checked how the instances were spread across Availability Zones | `frontend1` and `backend1` in `us-west-1a`; `frontend2` and `backend2` in `us-west-1c` (Figure 1) | ✅ |
| I created the `grupo-frontend-lucasbarretto` target group and registered both frontends | 2 healthy and 0 unhealthy targets, both on port 80 and reporting Healthy, one in each AZ (Figure 2) | ✅ |
| I created the internet-facing `projeto-alb-lucasbarretto` Application Load Balancer | Application reachable through the ALB DNS name | ✅ |
| I submitted a request through the web application form | The page displayed the green success message with the request's Request ID (Figure 3) | ✅ |
| I analyzed the SQS queue metrics on the monitoring tab | The age of the oldest message grew while a message was waiting and then dropped to zero; delayed and not-visible messages stayed at zero, consistent with the backend consuming the queue (Figure 4) | ✅ |
| I explored the items of the DynamoDB table | The scan returned 5 items, all with `status` equal to `processed`, along with `requestId`, `data`, and `processedAt` (Figure 5) | ✅ |
| I compared the Request ID shown on the page with the table items | The `requestId` prefix of one of the items matches the Request ID shown after the submission, tying the browser to the stored record (Figures 3 and 5) | ✅ |

---

## 🔍 Validation

To close the story, here is the evidence that each tier worked as planned.

| Status | Item Tested | Observed Result |
|---|---|---|
| ✅ | State of the 4 EC2 instances | All running, `t2.micro`, with 2/2 status checks passed (Figure 1) |
| ✅ | Multi-AZ distribution | Frontend and backend each with one instance in `us-west-1a` and one in `us-west-1c` (Figure 1) |
| ✅ | Target group health | 2 healthy and 0 unhealthy targets, both Healthy (Figure 2) |
| ✅ | Application access through the ALB | Page loaded and submission confirmed with a success message and Request ID (Figure 3) |
| ✅ | SQS queue behavior | Oldest-message age and consumption metrics consistent with messages processed by the backend (Figure 4) |
| ✅ | Persistence in DynamoDB | 5 items returned, all with `status` equal to `processed` (Figure 5) |
| ✅ | End-to-end flow | Request ID on the page matches the prefix of one of the items stored in the table (Figures 3 and 5) |
| ✅ | Network isolation of the instances | Instances in private subnets with no automatic public IP assignment, as the lab guide instructs |

Taken together, the evidence shows the end-to-end flow working: the load balancer distributes access across the frontends in both AZs, the queue decouples submission from processing, and the backend writes the records to the database.

---

## 💡 Key Takeaways

Building this foundation from scratch consolidated what it takes to get a resilient, decoupled web application up and running. These are the main takeaways:

- 🔗 **Decoupling with messaging:** I learned firsthand that placing SQS between the frontend and backend lets each tier fail or scale independently, avoiding a domino effect.
- 🌍 **Multi-AZ resilience:** I understood the importance of spreading instances across different Availability Zones and letting the load balancer handle routing and health checks.
- 🔒 **Smallest possible exposure:** I analyzed the impact of keeping instances in private subnets with no public IP and leaving only the ALB reachable from the internet.
- 🛡️ **Chained security groups:** I saw how to allow EC2 traffic by using the ALB security group as the source instead of opening it to the internet.
- 🔐 **IAM roles instead of keys:** I understood that the role attached to the instance provides temporary credentials and removes the need to store an Access Key and Secret Key on the machines.
- 🗄️ **Simple DynamoDB modeling:** I noticed that, for this case, a single partition key (`requestId`) was enough to store each request independently.
- 🧠 **Relevance for the exam:** The concepts of multi-AZ architecture, decoupling with SQS, Application Load Balancer with target groups, public and private subnets, chained security groups, and IAM roles for EC2 come up often in SAA-C03 questions, especially in high availability, resilience, and security scenarios.

With the end-to-end flow validated and the tiers decoupled across multiple Availability Zones, the foundation is ready for the next stage of the series.

---

## ☁️ AWS Services

<p>
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2" />
  <img src="https://img.shields.io/badge/Networking-Elastic%20Load%20Balancing-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Elastic Load Balancing" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20VPC-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon VPC" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square&logo=amazondynamodb&logoColor=white" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Security-AWS%20IAM-DD344C?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS IAM" />
</p>

| Service | Role in the Lab |
|---|---|
| Amazon EC2 | Hosted the four instances, two running the web application (frontend) and two running the worker (backend) |
| Elastic Load Balancing (ALB and target group) | Received internet traffic and distributed it across the healthy frontends in the two AZs |
| Amazon VPC | Provided the pre-existing network, with public and private subnets, an Internet Gateway, and a NAT Gateway, where I deployed the resources |
| Amazon SQS | Served as the asynchronous bridge between the frontend and backend, decoupling the tiers |
| Amazon DynamoDB | Persistently stored the requests processed by the backend |
| AWS IAM | Provided the role that gave the instances permission to use SQS and DynamoDB without access keys |

---

## 👤 Author

**Lucas Barretto**

<p>
  <a href="https://www.linkedin.com/in/lucaspimentabarretto"><img src="https://img.shields.io/badge/LinkedIn-Lucas%20Barretto-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
  <a href="https://github.com/lbarretto"><img src="https://img.shields.io/badge/GitHub-lbarretto-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>
</p>

---

<p align="center">Lab completed as part of the Escola da Nuvem program, Class C10 OUT – DPCN 19 🚀</p>

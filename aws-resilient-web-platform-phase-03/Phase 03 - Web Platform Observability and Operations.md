<h1 align="center">🏗️ Phase 03 – Observability and Operations of the Web Platform</h1>

<div align="center"><img src="docs/images/cover_pt3.png" alt="Cover of Phase 03 – Observability and Operations of the Web Platform" width="1000" /></div>

<p align="center">
  <img src="https://img.shields.io/badge/Management-Amazon%20CloudWatch-E7157B?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon CloudWatch" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SNS-E7157B?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon SNS" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2%20Auto%20Scaling-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2 Auto Scaling" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square&logo=amazondynamodb&logoColor=white" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Theme-Observability%20and%20Operations-2E7D32?style=flat-square" alt="Theme" />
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

This project started as a challenge set by Escola da Nuvem during Architecture Week and is part of my preparation for the **AWS Certified Solutions Architect – Associate** certification. It is the third and final phase of the series and changes the logic of the previous ones: if in the first two I built and evolved the architecture, in this one I learned to **operate it**, that is, to observe it, be notified, protect it, break it on purpose, and understand what the architecture does on its own.

**Where I started (Phases 01 and 02):** in Phase 01, I built a 3-tier web application with DynamoDB, an SQS queue separating the frontend from the backend, security groups, an IAM role, and an Application Load Balancer. In Phase 02, I evolved that base with Parameter Store, Session Manager, Launch Templates, Auto Scaling Groups, CloudFront, and a Dead-Letter Queue. It already scaled, recovered from an instance that went down, and kept its configuration outside the code. Reviewing it, I saw four points to evolve: the load balancer still accepted direct access from the internet, bypassing CloudFront; I would only find out about a problem if I happened to be looking at the console; the backend scaled on CPU, a metric that does not see work piling up in a queue; and the DynamoDB table had no backup strategy at all.

**Where I went (Phase 03):** I built a CloudWatch dashboard, restricted the load balancer to CloudFront IPs, created email alerts with SNS and alarms, switched the backend scaling to SQS backlog, triggered two kinds of failure to watch how the architecture reacts, enabled DynamoDB Point-in-Time Recovery, and created a cost anomaly monitor. This project was developed in the `us-west-1` region (Northern California).

This is the third and last of a series of three projects, in which each phase builds on the previous one.

> 💬 *I learned firsthand that building is only half of the job: an architecture is only trustworthy when I can see it, I get notified when it strays from what is expected, and I have already seen how it reacts to failures.*

---

## 🎯 Objectives

I organized the objectives in the order the story unfolds: first seeing the architecture, then protecting it and getting notified when something strays from what is expected, next testing how it reacts to failures, and finally protecting data and costs.

- 📊 Create a CloudWatch dashboard bringing together the metrics of the load balancer, the Auto Scaling Groups, and the SQS queue.
- 🔒 Close direct access to the Application Load Balancer, restricting the entry to CloudFront IPs.
- 🔔 Create an SNS topic and CloudWatch alarms to receive email alerts when something strays from what is expected.
- 📐 Understand why CPU is not the best metric to scale a queue consumer and configure the backend scaling on the backlog of messages per instance.
- 💥 Trigger and observe two kinds of failure: capacity and message processing.
- 🗄️ Enable Point-in-Time Recovery (PITR) on the DynamoDB table.
- 💰 Create a cost anomaly monitor with AWS Cost Anomaly Detection.
- ✅ Validate the observed behavior at each step.

---

## 🧩 Scenario

I stayed in the role of the person responsible for cloud architecture decisions at the company. The Phase 02 platform scaled, recovered, and kept its configuration outside the code. The idea of this third phase is to shift the focus from building to operating, adding observability, alerting, protection, and cost control tools in order to make the platform more visible, secure, and predictable: seeing what happens, getting notified when something strays from what is expected, closing the direct entry through the load balancer, scaling the backend on the real work in the queue, and protecting data and costs. Instead of creating a new application, I operated the existing architecture and only fixed what made sense to fix after observing.

The table below summarizes how the environment looked at the end of this phase.

| Parameter | Value |
|---|---|
| AWS Region | `us-west-1` (inferred from the `us-west-1a` and `us-west-1c` AZs visible in the console) |
| Base inherited from Phase 02 | CloudFront, ALB `projeto-alb-lucasbarretto`, Auto Scaling Groups `asg-frontend-lucasbarretto` and `asg-backend-lucasbarretto`, queue `fila-registros-lucasbarretto`, DLQ `dlq-registros-lucasbarretto`, table `tabela-registros-lucasbarretto`, and Parameter Store parameters |
| Dashboard | `Dashboard-Arquitetura-lucasbarretto`, with six widgets: load balancer requests, SQS message backlog, in-service instances of both ASGs, CPU utilization, age of the oldest message, and target group health. Group metrics collection enabled on both ASGs |
| Load balancer restriction | HTTP inbound rule of `loadbalancer-sg-lucasbarretto` with the CloudFront managed prefix list as the source (`com.amazonaws.global.cloudfront.origin-facing`), instead of any source |
| Notifications | SNS topic `alertas-lucasbarretto` (Standard type) with an email subscription |
| CloudWatch alarms | `alarm-cpu-frontend-lucasbarretto` (average CPU greater than or equal to 60% over 5 minutes) and `alarm-dlq-lucasbarretto` (maximum visible messages in the DLQ greater than 1 over 1 minute), both notifying the SNS topic |
| Backend scaling | `SQS-Backlog-Backend- lucasbarretto` policy, a target tracking policy using metric math (visible messages divided by in-service instances) and a target value of 5, replacing the CPU policy. Group limits: minimum 1 and maximum 2 |
| Failure tests | Capacity failure (slower worker and a batch of messages, with Systems Manager Run Command and CloudShell) and processing failure (message sent to the DLQ) |
| DynamoDB | Point-in-Time Recovery enabled, with a 1-day recovery period |
| Cost control | `Anomaly-lab-lucasbarretto` monitor (AWS managed, by services) and `AnomalyAlerta-lucasbarretto` subscription (daily summaries, threshold of 10% above expected spend) |

---

## 💼 Business Impact

Phase 02 delivered an application that scales and recovers. Phase 03 turns it into an application the company can operate with confidence: seeing what happens, being notified when something strays from what is expected, closing the side door, and protecting data and costs. For the company, this means fewer surprises in production, decisions based on data, and an architecture whose behavior under failure has been observed, not just assumed. Here I look at these improvements through the business lens; in the Architecture section, I come back to them through the technical lens of the AWS Well-Architected Framework.

### Benefits compared to Phase 02

| Aspect | Phase 02 (before) | Phase 03 (after) | Benefit for the business |
|---|---|---|---|
| Visibility | Metrics scattered across each service, with no single view | CloudWatch dashboard with requests, backlog, instances, CPU, message age, and target group health | Faster diagnosis and decisions backed by data |
| Alerts | The only way to know about a problem was to look at the console | Alarms and an SNS topic send an email when the DLQ receives messages or the frontend CPU rises | Faster reaction and less chance of a problem going unnoticed |
| Backend scaling | CPU-based policy, which does not see the work piling up in the queue | Backlog-per-instance policy, with a target of 5 messages | Capacity that follows the real pending work |
| Entry to the application | Load balancer reachable directly from the internet, bypassing CloudFront | Entry restricted to CloudFront IPs, through a list maintained by AWS | CloudFront becomes the real front door, with no IP list to maintain |
| Data protection | No backup strategy on DynamoDB | Point-in-Time Recovery enabled | Ability to roll the table back to an earlier point after a mistake or accidental deletion |
| Cost control | No monitoring of spend outside the usual pattern | Cost Anomaly Detection with an email alert | Awareness of spending deviations without relying on a fixed limit |
| Confidence in the architecture | Behavior under failure assumed | Two failures triggered and observed, capacity and processing | Evidence of how the architecture reacts, not an assumption |

### Why the company should adopt these improvements

The main reason is that they move operations from improvisation to method. With a single dashboard, automatic alerts, and scaling driven by the right metric, the team finds problems earlier and spends less time hunting for the cause. Closing the direct entry through the load balancer makes the CloudFront investment count as real protection, and PITR and the cost monitor protect what usually hurts most after something goes wrong: the data and the bill. These resources use managed AWS services, so the team spends less time maintaining operations tooling and more time evolving the application.

---

## 🏗️ Architecture

Placing the two versions side by side tells the story of this phase well: the main flow stays the same, and what changes is what I added around it to see, protect, and operate the platform.

### Phase 02 Architecture

<div align="center"><img src="../aws-resilient-web-platform-phase-02/docs/images/proj2_EN.drawio.png" alt="Architecture diagram developed in Phase 02 of the scalable and secure web platform" width="1000" /></div>

*Figure: Architecture diagram developed in Phase 02 of the scalable and secure web platform.*

**Review of the proposal:** Phase 02 expanded the scope of Phase 01 with new AWS tools to make the platform more secure, scalable, and easier to maintain. To do that, I took the configuration out of the code, added elasticity and automatic recovery, and improved delivery to users and the handling of failed messages.

The decisions that support this proposal:

- 🧰 **Configuration outside the code:** Parameter Store keeps the region, queue URL, and table name, and the applications read them on startup.
- 🔑 **Access without SSH:** Session Manager lets me administer the instances with IAM authentication and no open port.
- 📈 **Elasticity and recovery:** Launch Templates and Auto Scaling Groups standardize the instances, replace the ones with problems, and scale on CPU.
- 🌐 **Delivery to users:** CloudFront sits in front of the load balancer, with HTTPS between the user and CloudFront.
- 📮 **Failure handling:** the Dead-Letter Queue keeps the messages that fail after 3 receives.

**How the flow works:**

1. The user reaches the application through **CloudFront**, which forwards requests to the Application Load Balancer.
2. The ALB distributes traffic across the **frontend** instances, managed by an **Auto Scaling Group** that spans both Availability Zones.
3. The frontend publishes the message to the **SQS** queue.
4. The **backend** instances, also in an Auto Scaling Group, poll the queue, process the messages, and write the result to **DynamoDB**.
5. If a message fails repeatedly, SQS sends it to the **Dead-Letter Queue**.
6. **Parameter Store** and **Session Manager** support the instances with configuration and access.

**Where the evolution begins:** this base scaled and recovered, and it is from it that I see the opportunities of Phase 03: seeing what happens, getting notified when something strays from what is expected, closing the direct entry through the load balancer, scaling the backend on the real work in the queue, and protecting data and costs.

### Phase 03 Architecture (New Version)

<div align="center"><img src="docs/images/proj3_EN.drawio.drawio.png" alt="Architecture diagram developed in Phase 03, with CloudWatch Alarm and SNS notifying the technical team by email, AWS Cost Anomaly Detection, and Systems Manager Run Command, in addition to the Phase 02 components" width="1000" /></div>

*Figure: Diagram of the new version of the architecture, developed in Phase 03 of the web platform.*

**The idea behind it:** keep the Phase 02 architecture intact and add operations layers around it, each one answering one of the points of evolution identified: visibility, alerting, scaling on the right metric, a protected entry, and data and cost protection.

**What I added compared to Phase 02:**

| New component | Where it appears in the diagram | What it adds |
|---|---|---|
| **CloudWatch Alarm and SNS** | Top right, connected to the Dead-Letter Queue | An alarm that watches the DLQ and a topic that emails the technical team |
| **AWS Cost Anomaly Detection** | Bottom right, sending an email to the technical team | A spend monitor that warns when consumption strays from the pattern |
| **Systems Manager Run Command** | Bottom of the diagram, next to Session Manager and Parameter Store | Running commands on the instances without SSH, used in the failure tests |
| **Backlog-based scaling** | Inside the backend Auto Scaling Group, with no icon of its own | A backend that scales on the number of messages per instance instead of CPU |
| **CloudFront prefix list** | No icon: a rule in the ALB security group | Load balancer entry restricted to CloudFront IPs |
| **CloudWatch dashboard** | No icon: a monitoring configuration | A single panel with the architecture's metrics |
| **Point-in-Time Recovery** | No icon: a DynamoDB table setting | Recovery of the table to an earlier point in time |

**How the flow works now** (the new parts are in bold):

1. The user reaches the application through CloudFront, which forwards requests to the ALB. Now the load balancer only accepts traffic coming from CloudFront, through the **prefix list**.
2. The ALB distributes traffic across the frontend instances, in an Auto Scaling Group.
3. The frontend publishes the message to the SQS queue.
4. The backend instances poll the queue, process the messages, and write the result to DynamoDB. The backend Auto Scaling Group now scales on **backlog per instance**.
5. If a message fails repeatedly, SQS sends it to the Dead-Letter Queue, and a **CloudWatch alarm** watching the DLQ triggers **SNS**, which emails the technical team.
6. **Cost Anomaly Detection** tracks spend and emails when something strays from the pattern.
7. The **dashboard** brings the metrics together in one place and **Run Command** runs commands on the instances without opening SSH.

What did not change: the application, the queue, DynamoDB, the public and private subnets, the NAT Gateways, and the Internet Gateway remain as in Phase 02.

**Expected benefits by AWS Well-Architected Framework pillar:**

| Pillar | What I added | Expected benefit compared to Phase 02 |
|---|---|---|
| 🛠️ Operational Excellence | Dashboard, alarms with SNS, Run Command, and failure tests | The state of the architecture on one panel, automatic email warnings, commands on instances without SSH, and knowledge of the behavior under failure |
| 🔒 Security | CloudFront prefix list in the ALB security group | Entry to the application only through CloudFront, with an IP list maintained by AWS |
| 🛡️ Reliability | Backlog-based scaling, DLQ alarm, and PITR | Capacity that follows the queue, processing failures that become alerts, and a table that can be recovered to an earlier point in time |
| ⚡ Performance Efficiency | Backend scaling on backlog per instance | A backend that reacts to the accumulated work, not to a CPU that can stay low even while the queue grows |
| 💰 Cost Optimization | Cost Anomaly Detection and returning capacity when the backlog drops | Visibility into spending deviations and the backend returning to one instance when demand decreases |
| 🌱 Sustainability | Automatic scaling on backlog | Fewer idle resources when demand drops, an indirect contribution of this phase |

These benefits are expected and follow from the architecture decisions. The business view is in [💼 Business Impact](#-business-impact).

---

## ✅ Prerequisites

- An active AWS account.
- All Phase 01 and Phase 02 resources up and running (VPC, ALB, Auto Scaling Groups, SQS queue, DLQ, DynamoDB table, CloudFront distribution, and Parameter Store parameters).
- An up-to-date web browser (Firefox or Chrome).
- IAM permissions to use CloudWatch, SNS, EC2, VPC, DynamoDB, Systems Manager, and cost management.
- An email address to receive the SNS and Cost Anomaly Detection alerts.
- Intermediate familiarity with the AWS Management Console.

> ⚠️ **Note:** Training environment with restricted IAM permissions.

---

## 📊 Results

I organized the results in the order the phase happened: first I saw the architecture (Figure 1), then I tested the backend's backlog-based scaling (Figures 2 and 3), and finally I validated the alerts (Figures 4 and 5). The code files and the test table complete the record.

### 📸 Figure 1 – Architecture dashboard in CloudWatch

Everything starts with seeing. In the `Dashboard-Arquitetura-lucasbarretto` dashboard, I brought together six widgets: load balancer request count, SQS message backlog, in-service instances of both Auto Scaling Groups, CPU utilization, age of the oldest message, and target group health. In the 3-hour window in UTC, the backlog rose to about 25 messages and the oldest message waited close to 3.4 minutes. In the same interval, the backend group went from 1 to 2 instances and then back to 1. CPU, in contrast, stayed between about 1.1% and 1.4% the whole time, which shows in practice why it does not see the work piling up in the queue. The target group shows no unhealthy hosts in either zone.

<div align="center"><img src="docs/images/Dashboard-Arquitetura-lucasbarretto.png" alt="CloudWatch dashboard with six widgets: requests, SQS backlog, in-service instances, CPU, age of the oldest message, and target group health" width="800" /></div>

*Figure 1: Dashboard-Arquitetura-lucasbarretto in CloudWatch, 3-hour window in UTC, with widgets for load balancer requests, SQS message backlog (visible and not visible), GroupInServiceInstances of both Auto Scaling Groups, CPUUtilization, ApproximateAgeOfOldestMessage, and target group health per zone.*

### 📸 Figure 2 – Backend backlog-based scaling in the Auto Scaling Group history

With the architecture visible, I moved on to scaling the backend on the real work in the queue. I replaced the CPU policy with `SQS-Backlog-Backend- lucasbarretto`, which divides the visible messages by the in-service instances and aims for 5 messages per instance. To test it, I generated load following the lab guide: I slowed the worker down and sent a batch of messages. The `asg-backend-lucasbarretto` activity history shows the result: around 22:18 UTC a high alarm triggered the policy, the desired capacity went from 1 to 2, and the group launched a new instance. Around 22:36 UTC, a low alarm brought the capacity from 2 back to 1 and the group terminated an instance. The first activity on the list is the launch of the initial instance when the group was created. The group ARN is redacted.

<div align="center"><img src="docs/images/autoscalling-evidence.png" alt="Activity history of the asg-backend-lucasbarretto Auto Scaling Group with instance launch and termination triggered by the backlog policy" width="800" /></div>

*Figure 2: Activity tab of the asg-backend-lucasbarretto Auto Scaling Group (desired capacity 1, limits from 1 to 2), with the history of 3 activities: launch of the initial instance, launch of a new instance after the high alarm of the SQS-Backlog-Backend- lucasbarretto policy (from 1 to 2), and termination of an instance after the low alarm (from 2 to 1). ARN redacted.*

### 📸 Figure 3 – EC2 instances during the tests

In EC2, I filtered the instances by my name and checked the effect of the scaling. The list shows 6 `t2.micro` instances: five running, with 2/2 status checks passed, and `backend1-lucasbarretto` stopped. They are spread across `us-west-1a` and `us-west-1c`, and the ID of `asg-backend-lucasbarretto` matches the instance launched in Figure 2. The public DNS, IPv4 address, and Elastic IP columns are empty for all of them, which shows that no instance has a public IP.

<div align="center"><img src="docs/images/ec2-instances.png" alt="List of six EC2 instances with state, availability zone, and empty public IP columns" width="800" /></div>

*Figure 3: EC2 instances console, filtered by lucasbarretto, with 6 t2.micro instances (5 running with 2/2 status checks and 1 stopped), zones us-west-1a and us-west-1c, and the public IPv4 DNS, IPv4 address, Elastic IP, and IPv6 columns with no values.*

### 📸 Figure 4 – CloudWatch alarms

With the scaling working, what was missing was being notified when something strays from what is expected. I checked the 6 alarms filtered by my name. Two are mine, `alarm-cpu-frontend-lucasbarretto` and `alarm-dlq-lucasbarretto`, and four are generated automatically by the target tracking policies of the two Auto Scaling Groups, with a high alarm and a low alarm for each. The backend ones show the new criterion: backlog per instance greater than 5 to scale out and lower than 3.5 to scale in. `alarm-dlq-lucasbarretto` shows as in alarm, with the condition of visible messages in the DLQ greater than 1 over 1 minute. The frontend's low alarm also shows as in alarm, which happens while CPU stays low. All of them have actions enabled.

<div align="center"><img src="docs/images/cloudwatch-test.png" alt="List of six CloudWatch alarms with state, actions, and conditions" width="800" /></div>

*Figure 4: CloudWatch alarms list filtered by lucasbarretto, with 6 alarms and actions enabled: alarm-dlq-lucasbarretto and the frontend low alarm in alarm, and the others in OK, including alarm-cpu-frontend-lucasbarretto (CPU greater than or equal to 60 over 5 minutes) and the backend backlog-per-instance alarms.*

### 📸 Figure 5 – Alert email sent by SNS

The alert reached me. When the processing failure sent messages to the DLQ, the alarm changed from OK to ALARM on 12/04/2026 at 22:19:58 UTC and the `alertas-lucasbarretto` topic sent the email. It shows the region (US West, N. California), the reason for the state change, with a maximum value of 4 visible messages against a threshold of 1, and the monitored metric: `ApproximateNumberOfMessagesVisible` of the `dlq-registros-lucasbarretto` queue, with a 60-second period and the Maximum statistic. The account ID and the alarm and topic ARNs are redacted.

<div align="center"><img src="docs/images/sns-test.png" alt="AWS Notifications email with the alarm-dlq-lucasbarretto alarm changing state from OK to ALARM" width="800" /></div>

*Figure 5: "ALARM: alarm-dlq-lucasbarretto" email sent by AWS Notifications, with the state change from OK to ALARM at 22:19:58 UTC, metric ApproximateNumberOfMessagesVisible of the dlq-registros-lucasbarretto queue, and the alarm action on the SNS topic. Account ID and ARNs redacted.*

### 💻 Code files used in the scaling policy and the tests

The files I used in the backend scaling policy and in the tests are versioned in the `docs/code/` folder. I do not paste the commands in the body of this document; I link each file instead.

| File | Related step | Link |
|---|---|---|
| `SQS-Backlog-Backend- lucasbarretto.json` | Backend backlog-per-instance scaling policy, with metric math (visible messages divided by in-service instances) and a target value of 5 | [SQS-Backlog-Backend- lucasbarretto.json](docs/code/SQS-Backlog-Backend-%20lucasbarretto.json) |
| `test.txt` | Supporting commands for the failure tests, with the slowed-down worker, the message batch, and the failure simulation for the DLQ | [test.txt](docs/code/test.txt) |

### 🧪 Tests and actions performed

| Test / Action Performed | Observed Result | Status |
|---|---|---|
| I enabled group metrics collection on both Auto Scaling Groups and built the dashboard with six widgets | Dashboard with the ALB, ASG, and SQS metrics (Figure 1) | ✅ |
| I changed the ALB security group HTTP rule to use the CloudFront managed prefix list instead of any source | Entry restricted to CloudFront IPs; per the lab guide, access through CloudFront keeps working and direct access to the ALB DNS stops responding | ✅ |
| I created the `alertas-lucasbarretto` SNS topic and the email subscription | Subscription confirmed, with the alert email received (Figure 5) | ✅ |
| I created the `alarm-cpu-frontend-lucasbarretto` alarm | Alarm in OK, with average CPU greater than or equal to 60 over 5 minutes and actions enabled (Figure 4) | ✅ |
| I created the `alarm-dlq-lucasbarretto` alarm | Alarm that fires on visible messages in the DLQ, in alarm and with the email received (Figures 4 and 5) | ✅ |
| I replaced the backend CPU policy with the `SQS-Backlog-Backend- lucasbarretto` policy | Backlog-per-instance alarms created, with a target of 5 messages (Figure 4) | ✅ |
| I triggered the capacity failure: slower worker and a batch of messages, with Run Command and CloudShell | Backlog rose, the backend group went from 1 to 2 instances and then back to 1 (Figures 1, 2, and 3) | ✅ |
| I triggered the processing failure, with messages left unprocessed until they went to the DLQ | DLQ alarm fired and email received (Figures 4 and 5) | ✅ |
| I enabled PITR on the `tabela-registros-lucasbarretto` table with a 1-day recovery period | PITR active on the table, as the lab guide describes | ✅ |
| I created the `Anomaly-lab-lucasbarretto` monitor and the `AnomalyAlerta-lucasbarretto` subscription in Cost Anomaly Detection | AWS managed monitor, by services, with daily summaries and a 10% above-expected threshold, as the lab guide describes | ✅ |

---

## 🔍 Validation

To close the story, here is the evidence that the architecture became observable and reacts as expected.

| Status | Item Tested | Observed Result |
|---|---|---|
| ✅ | Dashboard with the metrics | Six widgets bringing together ALB, ASGs, and SQS on a single panel (Figure 1) |
| ✅ | CPU versus backlog | Backlog reached about 25 messages while CPU stayed between 1.1% and 1.4%, which confirms CPU does not see the queue's work (Figure 1) |
| ✅ | Backend backlog-based scaling | Capacity from 1 to 2 around 22:18 UTC and from 2 to 1 around 22:36 UTC (Figures 1 and 2) |
| ✅ | Instance launched by the scaling | `asg-backend-lucasbarretto` running, with 2/2 status checks and no public IP (Figure 3) |
| ✅ | CloudWatch alarms | 6 alarms with actions enabled, including the frontend CPU, DLQ, and backend backlog ones (Figure 4) |
| ✅ | Email alert | DLQ alarm email received through the `alertas-lucasbarretto` topic (Figure 5) |

Taken together, the evidence shows that I can see the architecture, that the backend scales on the real work in the queue, and that a processing failure reaches me by email.

---

## 💡 Key Takeaways

If Phase 01 taught me how to build a resilient application and Phase 02 taught me how to keep it running with less manual effort, Phase 03 taught me how to operate it with confidence. These are the main takeaways:

- 📊 **Observability first:** I learned firsthand that a dashboard brings the metrics of several services into one place, and that metrics with different units, such as percent and count, call for separate charts so they do not distort the reading.
- 📐 **CPU is not the metric of a queue consumer:** I understood, and saw on the dashboard, that CPU stayed near 1% while the backlog grew. Scaling on backlog per instance, calculated with metric math, reflects the work that is actually waiting.
- 💥 **Failures on purpose teach:** I analyzed two different kinds of failure, the capacity one, which Auto Scaling resolves on its own, and the processing one, which ends up in the DLQ and calls for human attention.
- 🔔 **Alerts that ask for the right attention:** I noticed that the DLQ alarm reacts to few data points because a failed message already deserves attention, while the CPU one looks at a trend. I also saw that the SNS email subscription has to be confirmed for the alerts to arrive.
- 🔒 **Managed prefix list:** I understood that restricting the load balancer to an IP list maintained by AWS closes the direct entry without updating addresses by hand.
- 🗄️ **Data recovery:** I saw how Point-in-Time Recovery lets me roll the DynamoDB table back to an earlier point in time after a mistake or an accidental deletion.
- 💰 **Cost is monitored too:** I understood that Cost Anomaly Detection looks at the behavior of spending and warns about deviations, which complements a budget with a fixed limit.
- 🧠 **Relevance for the exam:** The concepts of CloudWatch (metrics, dashboards, and alarms), SNS, Auto Scaling with target tracking policies and custom metrics, SQS with Dead-Letter Queue, security groups with managed prefix lists, DynamoDB with PITR, and cost management come up often in SAA-C03 questions, especially in operational excellence, monitoring, resilience, and cost optimization scenarios.

With the platform observable, protected, and tested under failure, I close the series with ideas for evolution that the course material suggests and that I did not implement in this project:

- 🔐 End-to-end HTTPS, with a certificate in ACM and a custom domain in Route 53.
- 🛡️ AWS WAF on CloudFront, for protection against bots and request rate limiting.
- 🧱 Infrastructure as code (CloudFormation, Terraform, or CDK), to turn the whole manual lab into versioned code.
- 🚀 A CI/CD pipeline to update the application without touching instances.
- 🔎 Centralized logs in CloudWatch Logs and least-privilege IAM policies.

---

## ☁️ AWS Services

<p>
  <img src="https://img.shields.io/badge/Management-Amazon%20CloudWatch-E7157B?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon CloudWatch" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SNS-E7157B?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon SNS" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2%20Auto%20Scaling-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2 Auto Scaling" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20VPC-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon VPC" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20CloudFront-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon CloudFront" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square&logo=amazondynamodb&logoColor=white" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Management-AWS%20Systems%20Manager-232F3E?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS Systems Manager" />
  <img src="https://img.shields.io/badge/Cost-AWS%20Cost%20Anomaly%20Detection-7AA116?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS Cost Anomaly Detection" />
</p>

| Service | Role in the Lab |
|---|---|
| Amazon CloudWatch (dashboard, alarms, and metrics) | Brought the architecture's metrics together on one panel, fed the scaling policies, and triggered the alerts |
| Amazon SNS | Sent the alert emails when the DLQ alarm changed state |
| Amazon EC2 Auto Scaling | Began scaling the backend on the backlog of messages per instance, instead of CPU |
| Amazon SQS (main queue and DLQ) | Provided the backlog metrics for scaling and the DLQ watched by the alarm |
| Amazon VPC (security group and prefix list) | Restricted the load balancer entry to CloudFront IPs |
| Amazon CloudFront | Remained the users' entry point, now the only origin the load balancer accepts |
| Amazon DynamoDB | Gained Point-in-Time Recovery for recovery to an earlier point in time |
| AWS Systems Manager (Run Command) | Ran commands on the instances without SSH, used in the failure tests |
| AWS Cost Anomaly Detection | Monitored spend by service and emails when it strays from the pattern |

---

## 👤 Author

**Lucas Barretto**

<p>
  <a href="https://www.linkedin.com/in/lucaspimentabarretto"><img src="https://img.shields.io/badge/LinkedIn-Lucas%20Barretto-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
  <a href="https://github.com/lbarretto"><img src="https://img.shields.io/badge/GitHub-lbarretto-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>
</p>

---

<p align="center">Lab completed as part of the Escola da Nuvem program, Class C10 OUT – DPCN 19 🚀</p>

<h1 align="center">🏗️ Plataforma Web Resiliente na AWS</h1>

<div align="center"><img src="docs/cover.png" alt="Cover of the Resilient Web Platform on AWS project" width="1000" /></div>

<p align="center"><strong>Da construção à operação: uma arquitetura web de 3 camadas evoluída em três fases até ficar observável, protegida e testada sob falha</strong></p>

<p align="center">
  <a href="README.en.md"><img src="https://img.shields.io/badge/English-0A66C2?style=for-the-badge" alt="Read in English" /></a>
  <a href="README.md"><img src="https://img.shields.io/badge/Portugu%C3%AAs-232F3E?style=for-the-badge" alt="Português (versão atual)" /></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Certifica%C3%A7%C3%A3o-SAA--C03-232F3E?style=flat-square" alt="SAA-C03" />
  <img src="https://img.shields.io/badge/Framework-Well--Architected-FF9900?style=flat-square" alt="Well-Architected" />
  <img src="https://img.shields.io/badge/Framework-AWS%20CAF-232F3E?style=flat-square" alt="AWS CAF" />
  <img src="https://img.shields.io/badge/Arquitetura-3%20Camadas-2E7D32?style=flat-square" alt="Arquitetura de 3 camadas" />
  <img src="https://img.shields.io/badge/Alta%20Disponibilidade-Multi--AZ-8C4FFF?style=flat-square" alt="Alta disponibilidade" />
  <img src="https://img.shields.io/badge/Escalabilidade-Auto%20Scaling-FF9900?style=flat-square" alt="Escalabilidade" />
  <img src="https://img.shields.io/badge/Mensageria-SQS%20%2B%20DLQ-E7157B?style=flat-square" alt="Mensageria" />
  <img src="https://img.shields.io/badge/Observabilidade-CloudWatch%20%2B%20SNS-E7157B?style=flat-square" alt="Observabilidade" />
  <img src="https://img.shields.io/badge/Seguran%C3%A7a-IAM%20%2B%20SG%20%2B%20Session%20Manager-DD344C?style=flat-square" alt="Segurança" />
  <img src="https://img.shields.io/badge/Custos-Anomaly%20Detection-7AA116?style=flat-square" alt="Custos" />
  <img src="https://img.shields.io/badge/Regi%C3%A3o-us--west--1-555555?style=flat-square" alt="Região us-west-1" />
  <img src="https://img.shields.io/badge/Fases-3-2E7D32?style=flat-square" alt="3 fases" />
  <img src="https://img.shields.io/badge/Status-Conclu%C3%ADdo-2E7D32?style=flat-square" alt="Concluído" />
</p>

---

## 📑 Sumário

- [📖 Sobre o Projeto](#-sobre-o-projeto)
- [💼 O Problema e o Impacto no Negócio](#-o-problema-e-o-impacto-no-negócio)
- [🎯 Objetivos](#-objetivos)
- [🚀 A Solução: Uma Jornada em Três Fases](#-a-solução-uma-jornada-em-três-fases)
- [📈 Resultados em Destaque](#-resultados-em-destaque)
- [📂 Estrutura do Repositório](#-estrutura-do-repositório)
- [☁️ Serviços AWS Abordados](#%EF%B8%8F-serviços-aws-abordados)
- [💡 Aprendizados e Próximos Passos](#-aprendizados-e-próximos-passos)
- [📬 Contato](#-contato)


---


## 📖 Sobre o Projeto

E se uma aplicação web precisasse continuar no ar enquanto sua infraestrutura muda, falha e escala? Este projeto apresenta minha experiência na construção, evolução e operação de uma plataforma web de 3 camadas na AWS, desenvolvida em três fases complementares. A iniciativa surgiu de um desafio proposto pela Escola da Nuvem durante a Semana de Arquitetura, realizado ao longo de três dias, e faz parte da minha preparação para a certificação [AWS Certified Solutions Architect – Associate (SAA-C03)](https://aws.amazon.com/pt/certification/certified-solutions-architect-associate/). Nesse contexto, assumi o papel de responsável pelas decisões de arquitetura em nuvem de uma empresa, com a missão de projetar uma solução escalável, resiliente e segura para hospedar uma aplicação composta por frontend, backend e banco de dados. A aplicação foi mantida propositalmente simples, consistindo em um formulário que envia um texto para processamento, permitindo concentrar os esforços na arquitetura e nos serviços AWS utilizados. Todo o ambiente foi desenvolvido na região `us-west-1` (Norte da Califórnia), em um ambiente de capacitação com permissões IAM restritas.

### 🧠 Domínios do Exame Cobertos

O exame SAA-C03 valida a capacidade de projetar soluções com base no AWS Well-Architected Framework e se divide em quatro domínios. Veja como o projeto exercita cada um:

| Domínio do exame (peso) | Como o projeto exercita | Fases |
|---|---|---|
| 🔒 Projetar arquiteturas seguras (30%) | Sub-redes privadas e instâncias sem IP público, security groups encadeados, role do IAM sem chaves nas máquinas, Session Manager no lugar de SSH, Parameter Store e entrada do load balancer restrita ao CloudFront por prefix list | 1, 2 e 3 |
| 🛡️ Projetar arquiteturas resilientes (26%) | Duas Zonas de Disponibilidade, ALB com verificação de integridade, SQS desacoplando as camadas, Auto Scaling com substituição automática, Dead-Letter Queue e Point-in-Time Recovery no DynamoDB | 1, 2 e 3 |
| ⚡ Projetar arquiteturas de alto desempenho (24%) | CloudFront à frente do ALB, escala automática por CPU (frontend) e por backlog (backend), processamento assíncrono com SQS e banco NoSQL | 1, 2 e 3 |
| 💰 Projetar arquiteturas com custo otimizado (20%) | Escala entre 1 e 2 instâncias por camada, capacidade devolvida quando a demanda cai e monitor de anomalias de custo | 2 e 3 |

---

## 💼 O Problema e o Impacto no Negócio

Uma aplicação que "funciona" não é o mesmo que uma aplicação confiável. Em produção, a empresa enfrenta riscos que o ambiente de desenvolvimento esconde:

| Risco para o negócio | Como se manifestaria | O que o projeto faz |
|---|---|---|
| ⏱️ Indisponibilidade | Uma instância ou uma zona cai e o site sai do ar | Duas Zonas de Disponibilidade, load balancer com verificação de integridade e Auto Scaling que substitui instâncias com problema |
| 📉 Perda de dados | Uma falha no processamento ou um erro humano apaga ou perde requisições | Fila SQS que desacopla as camadas, Dead-Letter Queue para mensagens que falham e Point-in-Time Recovery no DynamoDB |
| 🔓 Exposição indevida | Instâncias ou o load balancer acessíveis diretamente pela internet | Sub-redes privadas, security groups encadeados, role do IAM, Session Manager sem SSH e entrada restrita ao CloudFront |
| 🛠️ Operação manual e frágil | Cada mudança de configuração exige ajustar instâncias à mão | Parameter Store, Launch Templates e Auto Scaling Groups |
| 🙈 Operar às cegas | Só se descobre o problema olhando o console, e tarde demais | Dashboard no CloudWatch, alarmes e alertas por e-mail com SNS |
| 💸 Custos fora de controle | Um gasto inesperado só aparece na fatura | Escala entre 1 e 2 instâncias e monitor de anomalias de custo |

**O impacto esperado:** menos risco de indisponibilidade, menos trabalho manual e menos chance de erro humano, problemas detectados mais cedo, dados protegidos e custo mais previsível. Tudo isso com serviços gerenciados da AWS, para que a equipe gaste menos tempo mantendo infraestrutura e mais tempo evoluindo a aplicação.

---

## 🎯 Objetivos

- 🧱 **Construir** uma aplicação web de 3 camadas com banco NoSQL, mensageria e computação distribuída em duas Zonas de Disponibilidade, com apenas o load balancer exposto à internet.
- 🧰 **Tirar as configurações do código** e administrar as instâncias sem abrir SSH.
- 📈 **Dar elasticidade e recuperação automática** às duas camadas de computação.
- 🌐 **Melhorar a entrega aos usuários** e o tratamento de mensagens com falha.
- 📊 **Enxergar a arquitetura** com um dashboard e ser avisado por e-mail quando algo foge do esperado.
- 📐 **Escalar o backend pelo trabalho real da fila**, e não por CPU.
- 🔒 **Fechar a entrada direta** pelo load balancer e proteger dados e custos.
- 💥 **Testar a arquitetura sob falha** e documentar o que ela faz sozinha.

---

## 🚀 A Solução: Uma Jornada em Três Fases

A solução foi construída em três fases, e cada uma responde às oportunidades que a anterior deixou visíveis: primeiro **construir**, depois **evoluir** e, por fim, **operar**.

<div align="center">

```mermaid
flowchart LR
    F1["🧱 Fase 01<br/>Construir<br/>a base resiliente"] --> F2["📈 Fase 02<br/>Evoluir<br/>para escalar e se proteger"] --> F3["🔭 Fase 03<br/>Operar<br/>com visibilidade e confiança"]
```

</div>

### 🧱 Fase 01 – Construir a base resiliente

**Proposta:** hospedar uma aplicação web de 3 camadas de forma escalável, resiliente e segura, aplicando boas práticas de banco de dados, mensageria e computação.

**O que fiz:**

- 🗄️ Criei a tabela do DynamoDB e a fila SQS que desacopla frontend e backend.
- 🛡️ Montei dois security groups encadeados (ALB e EC2) e uma role do IAM, sem chaves guardadas nas máquinas.
- 🖥️ Subi duas instâncias de frontend e duas de backend em sub-redes privadas de duas Zonas de Disponibilidade, sem IP público.
- ⚖️ Publiquei a aplicação por meio de um Application Load Balancer, com grupo de destino e verificação de integridade.
- ✅ Validei o fluxo ponta a ponta: do formulário até o registro gravado no DynamoDB.

**📄 Documentação completa:** [🇧🇷 Português](aws-resilient-web-platform-phase-01/Fase%2001%20-%20Plataforma%20Web%20Resiliente.md) · [🇺🇸 English](aws-resilient-web-platform-phase-01/Phase%2001%20-%20Resilient%20Web%20Platform.md)

<div align="center"><img src="aws-resilient-web-platform-phase-01/docs/images/proj1_EN.drawio.png" alt="Diagrama da arquitetura desenvolvida na Fase 01" width="1000" /></div>

*Figura: Arquitetura desenvolvida na Fase 01.*

### 📈 Fase 02 – Evoluir para escalar e se proteger

**Proposta:** ampliar o escopo da Fase 01 com novas ferramentas da AWS para deixar a plataforma mais segura, escalável e fácil de manter, sem refazer o que já funcionava.

**O que fiz:**

- 🧰 Centralizei a região, a URL da fila e o nome da tabela no Parameter Store, e atualizei o código das aplicações para lê-los.
- 🔑 Ajustei a role do IAM e passei a acessar as instâncias pelo Session Manager, sem SSH.
- 📐 Criei Launch Templates e Auto Scaling Groups para frontend e backend, com 1 a 2 instâncias e escala por CPU.
- 🌐 Coloquei o CloudFront na frente do Application Load Balancer.
- 📮 Adicionei uma Dead-Letter Queue à fila principal, com máximo de 3 recebimentos e retenção de 14 dias.

**📄 Documentação completa:** [🇧🇷 Português](aws-resilient-web-platform-phase-02/Fase%2002%20-%20Plataforma%20Web%20Escalavel%20e%20Segura.md) · [🇺🇸 English](aws-resilient-web-platform-phase-02/Phase%2002%20-%20Scalable%20and%20Secure%20Web%20Platform.md)

<div align="center"><img src="aws-resilient-web-platform-phase-02/docs/images/proj2_EN.drawio.png" alt="Diagrama da arquitetura desenvolvida na Fase 02" width="1000" /></div>

*Figura: Arquitetura desenvolvida na Fase 02.*

### 🔭 Fase 03 – Operar com visibilidade e confiança

**Proposta:** mudar o foco da construção para a operação: enxergar a arquitetura, ser avisado quando algo foge do esperado, fechar a entrada direta, escalar o backend pelo trabalho real da fila e proteger dados e custos.

**O que fiz:**

- 📊 Montei um dashboard no CloudWatch com seis widgets: requisições, backlog do SQS, instâncias em serviço, CPU, idade da mensagem mais antiga e saúde do grupo de destino.
- 🔒 Restringi a entrada do load balancer aos IPs do CloudFront com uma prefix list gerenciada.
- 🔔 Criei um tópico SNS e alarmes do CloudWatch para receber alertas por e-mail.
- 📐 Troquei a escala do backend de CPU para backlog de mensagens por instância.
- 💥 Provoquei falhas de capacidade e de processamento para observar como a arquitetura reage.
- 🗄️ Habilitei o Point-in-Time Recovery no DynamoDB e criei um monitor de anomalias de custo.

**📄 Documentação completa:** [🇧🇷 Português](aws-resilient-web-platform-phase-03/Fase%2003%20-%20Observabilidade%20e%20Operacao%20da%20Plataforma%20Web.md) · [🇺🇸 English](aws-resilient-web-platform-phase-03/Phase%2003%20-%20Web%20Platform%20Observability%20and%20Operations.md)

<div align="center"><img src="aws-resilient-web-platform-phase-03/docs/images/proj3_EN.drawio.png" alt="Diagrama da arquitetura desenvolvida na Fase 02" width="1000" /></div>

*Figura: Arquitetura final, desenvolvida na Fase 03.*

### 🏛️ Como a solução final atende aos frameworks da AWS

A solução final reúne o que construí nas três fases. Olho para ela por duas lentes: o **AWS Well-Architected Framework**, que é a base do exame SAA-C03, e o **AWS Cloud Adoption Framework (AWS CAF)**.

#### ⚖️ AWS Well-Architected Framework

| Pilar | Como a solução atende | Fases |
|---|---|---|
| 🛠️ Excelência Operacional | Configuração centralizada no Parameter Store, instâncias padronizadas por Launch Templates, acesso sem SSH, dashboard, alarmes com SNS e testes de falha | 2 e 3 |
| 🔒 Segurança | Sub-redes privadas sem IP público, security groups encadeados, role do IAM sem chaves, Session Manager, HTTPS entre usuário e CloudFront e entrada do ALB restrita ao CloudFront | 1, 2 e 3 |
| 🛡️ Confiabilidade | Duas Zonas de Disponibilidade, verificação de integridade, SQS desacoplando as camadas, Auto Scaling com substituição automática, Dead-Letter Queue, escala por backlog e Point-in-Time Recovery | 1, 2 e 3 |
| ⚡ Eficiência de Performance | CloudFront entregando por pontos de presença próximos do usuário, escala por CPU no frontend e por backlog no backend, processamento assíncrono e banco NoSQL | 1, 2 e 3 |
| 💰 Otimização de Custos | Instâncias `t2.micro` com escala entre 1 e 2, capacidade devolvida quando a demanda cai e Cost Anomaly Detection | 2 e 3 |
| 🌱 Sustentabilidade | Escala automática, que reduz recursos ociosos quando a demanda cai (contribuição indireta) | 2 e 3 |

#### 🧭 AWS Cloud Adoption Framework (AWS CAF)

O AWS CAF organiza a adoção de nuvem em seis perspectivas, e três delas (Business, People e Governance) tratam de capacidades de negócio de uma organização inteira. Por isso, mapeio apenas o que um projeto individual realmente exercita, e deixo explícito o que fica de fora.

| Perspectiva | Como aparece no projeto |
|---|---|
| 💼 Business | Enquadrei o problema e o impacto esperado para o negócio, sem medir indicadores nem construir um business case |
| 👥 People | É uma perspectiva organizacional (cultura, treinamento e gestão de mudança); este projeto individual não a cobre |
| 🏛️ Governance | Visibilidade de custos com o Cost Anomaly Detection; políticas do IAM amplas ficam como ponto de melhoria |
| 🧱 Platform | Plataforma de 3 camadas com computação, mensageria, banco de dados, Auto Scaling e CloudFront |
| 🔒 Security | Controles de identidade, rede, acesso e proteção de dados nas três fases |
| ⚙️ Operations | Observabilidade, alertas, automação de escala e testes de falha na Fase 03 |

---

## 📈 Resultados em Destaque

O que as evidências do projeto mostram:

- 🌍 **Multi-AZ de verdade:** quatro instâncias distribuídas em `us-west-1a` e `us-west-1c`, com os dois destinos do frontend saudáveis no grupo de destino ([Fase 01](aws-resilient-web-platform-phase-01/Fase%2001%20-%20Plataforma%20Web%20Resiliente.md)).
- 📨 **Fluxo ponta a ponta:** o formulário enviou a requisição, a fila a entregou e o backend a gravou no DynamoDB ([Fase 01](aws-resilient-web-platform-phase-01/Fase%2001%20-%20Plataforma%20Web%20Resiliente.md) e [Fase 02](aws-resilient-web-platform-phase-02/Fase%2002%20-%20Plataforma%20Web%20Escalavel%20e%20Segura.md)).
- 📐 **Escala pelo backlog:** o grupo do backend foi de 1 para 2 instâncias quando o backlog cresceu e voltou para 1 quando ele caiu ([Fase 03](aws-resilient-web-platform-phase-03/Fase%2003%20-%20Observabilidade%20e%20Operacao%20da%20Plataforma%20Web.md)).
- 📉 **CPU não enxerga a fila:** o backlog chegou a cerca de 25 mensagens enquanto a CPU ficou entre 1,1% e 1,4%, o que justificou trocar a métrica de escala.
- 🔔 **Alerta que chega:** quando mensagens foram para a Dead-Letter Queue, o alarme do CloudWatch mudou para ALARM e o SNS enviou o e-mail.
- 🔐 **Sem IP público:** nenhuma das instâncias listadas tem IP público.

<div align="center"><img src="aws-resilient-web-platform-phase-03/docs/images/Dashboard-Arquitetura-lucasbarretto.png" alt="Dashboard do CloudWatch com requisições, backlog do SQS, instâncias em serviço, CPU, idade da mensagem mais antiga e saúde do grupo de destino" width="1000" /></div>

*Figura: Dashboard do CloudWatch, criado na Fase 03, reunindo as métricas da arquitetura.*

---

## 📂 Estrutura do Repositório

```text
aws-architecture-week-labs/
├── README.md                          # Versão em português (padrão)
├── README.en.md                       # Versão em inglês
├── assets/                            # Capa e demais imagens do README principal
├── aws-resilient-web-platform-phase-01/
│   ├── Fase 01 - Plataforma Web Resiliente.md
│   ├── Phase 01 - Resilient Web Platform.md
│   ├── projEN_phase01.drawio          # Diagrama editável
│   └── docs/
│       ├── code/                      # Scripts de dados do usuário (frontend e backend)
│       └── images/                    # Prints e diagrama da fase
├── aws-resilient-web-platform-phase-02/
│   ├── Fase 02 - Plataforma Web Escalavel e Segura.md
│   ├── Phase 02 - Scalable and Secure Web Platform.md
│   ├── projEN_phase02.drawio
│   └── docs/
│       ├── code/
│       │   ├── launch-templates/      # Dados do usuário dos Launch Templates
│       │   └── session-manager/       # Código atualizado e registro das sessões
│       └── images/
└── aws-resilient-web-platform-phase-03/
    ├── Fase 03 - Observabilidade e Operacao da Plataforma Web.md
    ├── Phase 03 - Web Platform Observability and Operations.md
    ├── projEN_phase03.drawio
    └── docs/
        ├── code/                      # Política de escala por backlog e apoio aos testes
        └── images/
```

Cada página de fase tem botões para alternar entre português e inglês, voltar a este README e navegar entre as fases.

---

## ☁️ Serviços AWS Abordados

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

| Serviço | Papel no projeto | Fases |
|---|---|---|
| Amazon EC2 | Hospeda o frontend (aplicação web) e o backend (worker) | 1, 2 e 3 |
| Elastic Load Balancing (ALB) | Porta de entrada da aplicação e distribuição do tráfego entre os frontends | 1, 2 e 3 |
| Amazon VPC | Rede base com sub-redes públicas e privadas, security groups e a prefix list do CloudFront | 1, 2 e 3 |
| Amazon SQS (fila e DLQ) | Desacopla frontend e backend e guarda mensagens que falham | 1, 2 e 3 |
| Amazon DynamoDB | Guarda os registros processados, com Point-in-Time Recovery na Fase 03 | 1, 2 e 3 |
| AWS IAM | Role que dá às instâncias acesso aos serviços, sem chaves guardadas | 1 e 2 |
| AWS Systems Manager | Parameter Store, Session Manager e Run Command | 2 e 3 |
| Amazon EC2 Auto Scaling | Launch Templates e Auto Scaling Groups, com escala por CPU e por backlog | 2 e 3 |
| Amazon CloudFront | Porta de entrada dos usuários, com HTTPS | 2 e 3 |
| Amazon CloudWatch | Dashboard, métricas e alarmes | 3 |
| Amazon SNS | Envio dos alertas por e-mail | 3 |
| AWS Cost Anomaly Detection | Monitor de gastos fora do padrão | 3 |

**🧰 Tecnologias de apoio:**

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

## 💡 Aprendizados

**O que levo de cada fase:**

- 🧱 **Fase 01:** desacoplar as camadas com uma fila e distribuir as instâncias em mais de uma Zona de Disponibilidade reduz o impacto de falhas.
- 📈 **Fase 02:** tirar a configuração do código e deixar a infraestrutura se recuperar e escalar sozinha reduz o trabalho manual e o risco de erro humano.
- 🔭 **Fase 03:** uma arquitetura só é confiável quando consigo enxergá-la, sou avisado quando ela foge do esperado e já vi como ela reage a falhas. E CPU não é a métrica certa para escalar um consumidor de fila.


---

## 📬 Contato

**Lucas Barretto**

Sugestões, dúvidas e feedbacks são bem-vindos. Se este projeto foi útil para você, deixe uma ⭐ no repositório.

<p>
  <a href="https://www.linkedin.com/in/lucaspimentabarretto"><img src="https://img.shields.io/badge/LinkedIn-Lucas%20Barretto-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
  <a href="https://github.com/lbarretto"><img src="https://img.shields.io/badge/GitHub-lbarretto-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>
</p>

---

<p align="center">Projeto realizado como parte do programa Escola da Nuvem, Turma C10 OUT – DPCN 19 🚀</p>

<p align="center"><sub>O roteiro dos laboratórios pertence à Escola da Nuvem. Esta documentação descreve a minha execução, as minhas evidências e os meus aprendizados.</sub></p>
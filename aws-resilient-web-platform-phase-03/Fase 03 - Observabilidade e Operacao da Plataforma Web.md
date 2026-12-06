<h1 align="center">🏗️ Fase 03 – Observabilidade e Operação da Plataforma Web</h1>

<div align="center"><img src="docs/images/cover_pt3.jpg" alt="Capa da Fase 03 – Observabilidade e Operação da Plataforma Web" width="1000" /></div>

<p align="center"><strong>CloudWatch, SNS, escala por backlog do SQS, prefix list do CloudFront, PITR e Cost Anomaly Detection sobre a arquitetura da Fase 02</strong></p>

<p align="center">
  <img src="https://img.shields.io/badge/Management-Amazon%20CloudWatch-E7157B?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon CloudWatch" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SNS-E7157B?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon SNS" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2%20Auto%20Scaling-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2 Auto Scaling" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square&logo=amazondynamodb&logoColor=white" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Tema-Observabilidade%20e%20Opera%C3%A7%C3%A3o-2E7D32?style=flat-square" alt="Tema" />
  <img src="https://img.shields.io/badge/Status-Conclu%C3%ADdo-2E7D32?style=flat-square" alt="Status Concluído" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Objetivo-AWS%20Certified%20Solutions%20Architect%20Associate-232F3E?style=flat-square&logo=amazonaws&logoColor=white" alt="Objetivo" />
  <img src="https://img.shields.io/badge/Origem-Escola%20da%20Nuvem%20%E2%80%93%20Turma%20C10%20OUT%20%E2%80%93%20DPCN%2019-0A66C2?style=flat-square" alt="Origem" />
  <img src="https://img.shields.io/badge/Idioma-PT--BR-555555?style=flat-square" alt="Idioma" />
</p>

---

## 📑 Sumário

- [📖 Sobre o Projeto](#-sobre-o-projeto)
- [🎯 Objetivos](#-objetivos)
- [🧩 Cenário](#-cenário)
- [💼 Impacto para o Negócio](#-impacto-para-o-negócio)
- [🏗️ Arquitetura](#%EF%B8%8F-arquitetura)
- [✅ Pré-requisitos](#-pré-requisitos)
- [📊 Resultado](#-resultado)
- [🔍 Validação](#-validação)
- [💡 Principais Aprendizados](#-principais-aprendizados)
- [☁️ Serviços Abordados](#%EF%B8%8F-serviços-abordados)
- [👤 Autor](#-autor)

---

## 📖 Sobre o Projeto

Este projeto nasceu de um desafio proposto pela Escola da Nuvem durante a Semana de Arquitetura e faz parte da minha preparação para a certificação **AWS Certified Solutions Architect – Associate**. Ele é a terceira e última fase da série e muda a lógica das anteriores: se nas duas primeiras eu construí e evoluí a arquitetura, nesta eu aprendi a **operá-la**, ou seja, observar, ser avisado, proteger, provocar falhas de propósito e entender o que a arquitetura faz sozinha.

**De onde parti (Fases 01 e 02):** na Fase 01, montei uma aplicação web de 3 camadas com DynamoDB, uma fila SQS separando frontend e backend, grupos de segurança, uma role do IAM e um Application Load Balancer. Na Fase 02, evoluí essa base com Parameter Store, Session Manager, Launch Templates, Auto Scaling Groups, CloudFront e uma Dead-Letter Queue. Ela já escalava, se recuperava de uma instância que caísse e guardava as configurações fora do código. Ao revisá-la, enxerguei quatro pontos de evolução: o load balancer ainda aceitava acesso direto pela internet, sem passar pelo CloudFront; eu só saberia de um problema se estivesse olhando o console; o backend escalava por CPU, uma métrica que não enxerga o trabalho acumulado em uma fila; e a tabela do DynamoDB não tinha nenhuma estratégia de backup.

**Para onde fui (Fase 03):** montei um dashboard no CloudWatch, restringi o load balancer aos IPs do CloudFront, criei alertas por e-mail com SNS e alarmes, troquei a escala do backend por backlog do SQS, provoquei dois tipos de falha para observar a reação da arquitetura, habilitei o Point-in-Time Recovery do DynamoDB e criei um monitor de anomalias de custo. Este projeto foi desenvolvido usando a região `us-west-1` (Norte da Califórnia).

Este é o terceiro e último de uma série de três projetos, em que cada fase complementa a anterior.

> 💬 *Aprendi na prática que construir é só metade do trabalho: uma arquitetura só é confiável quando consigo enxergá-la, sou avisado quando ela foge do esperado e já vi como ela reage a falhas.*

---

## 🎯 Objetivos

Organizei os objetivos na ordem em que a história se desenrola: primeiro enxergar a arquitetura, depois protegê-la e ser avisado quando algo sai do esperado, em seguida testar como ela reage a falhas e, por fim, proteger dados e custos.

- 📊 Criar um dashboard no CloudWatch reunindo as métricas do load balancer, dos Auto Scaling Groups e da fila SQS.
- 🔒 Fechar o acesso direto ao Application Load Balancer, restringindo a entrada aos IPs do CloudFront.
- 🔔 Criar um tópico SNS e alarmes no CloudWatch para receber alertas por e-mail quando algo sai do esperado.
- 📐 Entender por que a CPU não é a melhor métrica para escalar um consumidor de fila e configurar a escala do backend pelo backlog de mensagens por instância.
- 💥 Provocar e observar dois tipos de falha: de capacidade e de processamento de mensagens.
- 🗄️ Habilitar o Point-in-Time Recovery (PITR) na tabela do DynamoDB.
- 💰 Criar um monitor de anomalias de custo com o AWS Cost Anomaly Detection.
- ✅ Validar o comportamento observado em cada etapa.

---

## 🧩 Cenário

Continuei no papel de responsável pelas decisões de arquitetura em nuvem da empresa. A plataforma da Fase 02 escalava, se recuperava e guardava suas configurações fora do código. A ideia desta terceira fase é mudar o foco da construção para a operação, adicionando ferramentas de observabilidade, alerta, proteção e controle de custos a fim de tornar a plataforma mais visível, segura e previsível: ver o que acontece, ser avisado quando algo foge do esperado, fechar a entrada direta pelo load balancer, escalar o backend pelo trabalho real da fila e proteger dados e custos. Em vez de criar uma nova aplicação, operei a arquitetura existente e só corrigi o que fazia sentido corrigir depois de observar.

A tabela abaixo resume como ficou o ambiente ao final desta fase.

| Parâmetro | Valor |
|---|---|
| Região AWS | `us-west-1` (deduzida das AZs `us-west-1a` e `us-west-1c` que aparecem no console) |
| Base herdada da Fase 02 | CloudFront, ALB `projeto-alb-lucasbarretto`, Auto Scaling Groups `asg-frontend-lucasbarretto` e `asg-backend-lucasbarretto`, fila `fila-registros-lucasbarretto`, DLQ `dlq-registros-lucasbarretto`, tabela `tabela-registros-lucasbarretto` e parâmetros no Parameter Store |
| Dashboard | `Dashboard-Arquitetura-lucasbarretto`, com seis widgets: requisições do load balancer, backlog de mensagens do SQS, instâncias em serviço dos dois ASGs, utilização de CPU, idade da mensagem mais antiga e integridade do grupo de destino. Coleta de métricas de grupo habilitada nos dois ASGs |
| Restrição do load balancer | Regra de entrada HTTP do `loadbalancer-sg-lucasbarretto` com origem na prefix list gerenciada do CloudFront (`com.amazonaws.global.cloudfront.origin-facing`), no lugar de qualquer origem |
| Notificações | Tópico SNS `alertas-lucasbarretto` (tipo Padrão) com assinatura por e-mail |
| Alarmes do CloudWatch | `alarm-cpu-frontend-lucasbarretto` (CPU média maior ou igual a 60% em 5 minutos) e `alarm-dlq-lucasbarretto` (máximo de mensagens visíveis na DLQ maior que 1 em 1 minuto), ambos notificando o tópico SNS |
| Escala do backend | Política `SQS-Backlog-Backend- lucasbarretto`, de monitoramento do objetivo com metric math (mensagens visíveis divididas pelas instâncias em serviço) e valor de destino 5, no lugar da política por CPU. Limites do grupo: mínimo 1 e máximo 2 |
| Testes de falha | Falha de capacidade (worker mais lento e lote de mensagens, com Systems Manager Run Command e CloudShell) e falha de processamento (mensagem enviada à DLQ) |
| DynamoDB | Point-in-Time Recovery habilitado, com período de recuperação de 1 dia |
| Controle de custos | Monitor `Anomaly-lab-lucasbarretto` (gerenciado pela AWS, por serviços) e assinatura `AnomalyAlerta-lucasbarretto` (resumos diários, limite de 10% acima do gasto esperado) |

---

## 💼 Impacto para o Negócio

A Fase 02 entregou uma aplicação que escala e se recupera. A Fase 03 a transforma em uma aplicação que a empresa consegue operar com confiança: enxergar o que acontece, ser avisada quando algo foge do esperado, fechar a porta lateral de entrada e proteger dados e custos. Para a empresa, isso significa menos surpresas em produção, decisões baseadas em dados e uma arquitetura cujo comportamento sob falha já foi observado, e não apenas presumido. Aqui olho essas melhorias pela lente do negócio; na seção de Arquitetura, volto a elas pela lente técnica do AWS Well-Architected Framework.

### Benefícios em relação à Fase 02

| Aspecto | Fase 02 (antes) | Fase 03 (depois) | Benefício para o negócio |
|---|---|---|---|
| Visibilidade | Métricas espalhadas por cada serviço, sem uma visão única | Dashboard no CloudWatch com requisições, backlog, instâncias, CPU, idade das mensagens e saúde do grupo de destino | Diagnóstico mais rápido e decisões apoiadas em dados |
| Alertas | Só era possível saber de um problema olhando o console | Alarmes e tópico SNS enviam e-mail quando a DLQ recebe mensagens ou a CPU do frontend sobe | Reação mais rápida e menos chance de um problema passar despercebido |
| Escala do backend | Política por CPU, que não enxerga o trabalho acumulado na fila | Política por backlog por instância, com alvo de 5 mensagens | Capacidade que acompanha o trabalho real pendente |
| Entrada na aplicação | Load balancer acessível direto pela internet, contornando o CloudFront | Entrada restrita aos IPs do CloudFront, por uma lista mantida pela AWS | O CloudFront passa a ser de fato a porta de entrada, sem lista de IPs para manter |
| Proteção dos dados | Sem estratégia de backup no DynamoDB | Point-in-Time Recovery habilitado | Possibilidade de voltar a tabela a um ponto anterior após erro ou exclusão acidental |
| Controle de custos | Sem monitoramento de gastos fora do padrão | Cost Anomaly Detection com alerta por e-mail | Percepção de desvios de gasto sem depender de um limite fixo |
| Confiança na arquitetura | Comportamento sob falha presumido | Duas falhas provocadas e observadas, de capacidade e de processamento | Evidência de como a arquitetura reage, não suposição |

### Por que a empresa deveria adotar estas melhorias

A principal razão é que elas deslocam a operação do improviso para o método. Com um painel único, alertas automáticos e uma escala guiada pela métrica certa, a equipe descobre problemas mais cedo e gasta menos tempo procurando a causa. Fechar a entrada direta pelo load balancer faz o investimento em CloudFront valer como proteção de verdade, e o PITR e o monitor de custos protegem o que costuma doer mais depois que algo dá errado: os dados e a conta. Esses recursos usam serviços gerenciados da AWS, então a equipe gasta menos tempo mantendo ferramentas de operação e mais tempo evoluindo a aplicação.

---

## 🏗️ Arquitetura

Colocar as duas versões lado a lado conta bem a história desta fase: o fluxo principal continua o mesmo, e o que muda é o que acrescentei ao redor dele para enxergar, proteger e operar a plataforma.

### Arquitetura da Fase 02

<div align="center"><img src="../aws-resilient-web-platform-phase-02/docs/images/proj2_EN.drawio.png" alt="Diagrama da arquitetura desenvolvida na Fase 02 da plataforma web escalável e segura" width="1000" /></div>

*Figura: Diagrama da arquitetura desenvolvida na Fase 02 da plataforma web escalável e segura.*

**Revisão da proposta:** a Fase 02 ampliou o escopo da Fase 01 com novas ferramentas da AWS para deixar a plataforma mais segura, escalável e fácil de manter. Para isso, tirei as configurações do código, acrescentei elasticidade e recuperação automática e melhorei a entrega aos usuários e o tratamento de mensagens com falha.

As decisões que sustentam essa proposta:

- 🧰 **Configuração fora do código:** o Parameter Store guarda região, URL da fila e nome da tabela, e as aplicações os leem ao iniciar.
- 🔑 **Acesso sem SSH:** o Session Manager permite administrar as instâncias com autenticação por IAM, sem porta aberta.
- 📈 **Elasticidade e recuperação:** Launch Templates e Auto Scaling Groups padronizam as instâncias, substituem as que apresentam problema e escalam por CPU.
- 🌐 **Entrega aos usuários:** o CloudFront fica na frente do load balancer, com HTTPS entre usuário e CloudFront.
- 📮 **Tratamento de falhas:** a Dead-Letter Queue guarda as mensagens que falham após 3 recebimentos.

**Como funciona o fluxo:**

1. O usuário acessa a aplicação pelo **CloudFront**, que encaminha as requisições ao Application Load Balancer.
2. O ALB distribui o tráfego entre as instâncias de **frontend**, gerenciadas por um **Auto Scaling Group** que atravessa as duas Zonas de Disponibilidade.
3. O frontend publica a mensagem na fila **SQS**.
4. As instâncias de **backend**, também em um Auto Scaling Group, consultam a fila, processam as mensagens e gravam o resultado no **DynamoDB**.
5. Se uma mensagem falha repetidamente, a SQS a envia para a **Dead-Letter Queue**.
6. O **Parameter Store** e o **Session Manager** apoiam as instâncias com configuração e acesso.

**Onde a evolução começa:** essa base escalava e se recuperava, e é a partir dela que enxergo as oportunidades da Fase 03: ver o que acontece, ser avisado quando algo foge do esperado, fechar a entrada direta pelo load balancer, escalar o backend pelo trabalho real da fila e proteger dados e custos.

### Arquitetura da Fase 03 (Nova Versão)

<div align="center"><img src="docs/images/proj3_EN.drawio.drawio.png" alt="Diagrama da arquitetura desenvolvida na Fase 03, com CloudWatch Alarm e SNS notificando a equipe técnica por e-mail, AWS Cost Anomaly Detection e Systems Manager Run Command, além dos componentes da Fase 02" width="1000" /></div>

*Figura: Diagrama da nova versão da arquitetura, desenvolvida na Fase 03 da plataforma web.*

**A ideia por trás:** manter a arquitetura da Fase 02 intacta e acrescentar camadas de operação ao redor dela, cada uma respondendo a um dos pontos de evolução identificados: visibilidade, alerta, escala pela métrica certa, entrada protegida e proteção de dados e custos.

**O que acrescentei em relação à Fase 02:**

| Novo componente | Onde aparece no diagrama | O que ele acrescenta |
|---|---|---|
| **CloudWatch Alarm e SNS** | Canto superior direito, ligados à Dead-Letter Queue | Alarme que observa a DLQ e tópico que envia e-mail à equipe técnica |
| **AWS Cost Anomaly Detection** | Canto inferior direito, enviando e-mail à equipe técnica | Monitor de gastos que avisa quando o consumo foge do padrão |
| **Systems Manager Run Command** | Parte de baixo do diagrama, junto ao Session Manager e ao Parameter Store | Execução de comandos nas instâncias sem SSH, usada nos testes de falha |
| **Escala por backlog** | Dentro do Auto Scaling Group do backend, sem ícone próprio | Backend que escala pelo número de mensagens por instância, e não por CPU |
| **Prefix list do CloudFront** | Sem ícone: regra no security group do ALB | Entrada no load balancer restrita aos IPs do CloudFront |
| **Dashboard do CloudWatch** | Sem ícone: configuração de monitoramento | Painel único com as métricas da arquitetura |
| **Point-in-Time Recovery** | Sem ícone: configuração da tabela DynamoDB | Recuperação da tabela para um ponto anterior no tempo |

**Como o fluxo funciona agora** (as novidades estão em negrito):

1. O usuário acessa a aplicação pelo CloudFront, que encaminha as requisições ao ALB. Agora o load balancer só aceita tráfego vindo do CloudFront, por meio da **prefix list**.
2. O ALB distribui o tráfego entre as instâncias de frontend, em um Auto Scaling Group.
3. O frontend publica a mensagem na fila SQS.
4. As instâncias de backend consultam a fila, processam as mensagens e gravam o resultado no DynamoDB. O Auto Scaling Group do backend agora escala pelo **backlog por instância**.
5. Se uma mensagem falha repetidamente, a SQS a envia para a Dead-Letter Queue, e um **alarme do CloudWatch** que observa a DLQ aciona o **SNS**, que envia um e-mail à equipe técnica.
6. O **Cost Anomaly Detection** acompanha os gastos e avisa por e-mail quando algo foge do padrão.
7. O **dashboard** reúne as métricas em um só lugar e o **Run Command** executa comandos nas instâncias sem abrir SSH.

O que não mudou: a aplicação, a fila, o DynamoDB, as sub-redes públicas e privadas, os NAT Gateways e o Internet Gateway continuam como na Fase 02.

**Benefícios esperados pelos pilares do AWS Well-Architected Framework:**

| Pilar | O que acrescentei | Benefício esperado em relação à Fase 02 |
|---|---|---|
| 🛠️ Excelência Operacional | Dashboard, alarmes com SNS, Run Command e testes de falha | Estado da arquitetura em um painel, aviso automático por e-mail, comandos nas instâncias sem SSH e conhecimento do comportamento sob falha |
| 🔒 Segurança | Prefix list do CloudFront no security group do ALB | Entrada na aplicação somente pelo CloudFront, com uma lista de IPs mantida pela AWS |
| 🛡️ Confiabilidade | Escala por backlog, alarme da DLQ e PITR | Capacidade que acompanha a fila, falhas de processamento que viram alerta e tabela com recuperação para um ponto anterior no tempo |
| ⚡ Eficiência de Performance | Escala do backend por backlog por instância | Backend que reage ao trabalho acumulado, e não a uma CPU que pode ficar baixa mesmo com a fila crescendo |
| 💰 Otimização de Custos | Cost Anomaly Detection e devolução de capacidade quando o backlog cai | Visibilidade de desvios de gasto e retorno do backend a uma instância quando a demanda diminui |
| 🌱 Sustentabilidade | Escala automática por backlog | Menos recursos ociosos quando a demanda cai, uma contribuição indireta desta fase |

Esses benefícios são esperados e decorrem das decisões de arquitetura. A leitura pela ótica do negócio está em [💼 Impacto para o Negócio](#-impacto-para-o-negócio).

---

## ✅ Pré-requisitos

- Conta ativa na AWS.
- Todos os recursos das Fases 01 e 02 ativos (VPC, ALB, Auto Scaling Groups, fila SQS, DLQ, tabela do DynamoDB, distribuição do CloudFront e parâmetros no Parameter Store).
- Navegador atualizado (Firefox ou Chrome).
- Permissões no IAM para usar CloudWatch, SNS, EC2, VPC, DynamoDB, Systems Manager e o gerenciamento de custos.
- Um endereço de e-mail para receber os alertas do SNS e do Cost Anomaly Detection.
- Familiaridade intermediária com o Console de Gerenciamento da AWS.

> ⚠️ **Nota:** Ambiente de capacitação com permissões IAM restritas.

---

## 📊 Resultado

Organizei os resultados na ordem em que a fase aconteceu: primeiro enxerguei a arquitetura (Figura 1), depois testei a escala do backend por backlog (Figuras 2 e 3) e, por fim, validei os alertas (Figuras 4 e 5). Os arquivos de código e a tabela de testes completam o registro.

### 📸 Figura 1 – Dashboard da arquitetura no CloudWatch

Tudo começa por enxergar. Reuni no dashboard `Dashboard-Arquitetura-lucasbarretto` seis widgets: quantidade de requisições do load balancer, backlog de mensagens do SQS, instâncias em serviço dos dois Auto Scaling Groups, utilização de CPU, idade da mensagem mais antiga e integridade do grupo de destino. Na janela de 3 horas em UTC, o backlog subiu até cerca de 25 mensagens e a mensagem mais antiga chegou perto de 3,4 minutos de espera. No mesmo intervalo, o grupo do backend passou de 1 para 2 instâncias e depois voltou para 1. A CPU, em contraste, ficou entre cerca de 1,1% e 1,4% o tempo todo, o que mostra na prática por que ela não enxerga o trabalho acumulado na fila. O grupo de destino não registra hosts não saudáveis nas duas zonas.

<div align="center"><img src="docs/images/Dashboard-Arquitetura-lucasbarretto.png" alt="Dashboard do CloudWatch com seis widgets: requisições, backlog do SQS, instâncias em serviço, CPU, idade da mensagem mais antiga e integridade do grupo de destino" width="800" /></div>

*Figura 1: Dashboard-Arquitetura-lucasbarretto no CloudWatch, janela de 3 horas em UTC, com os widgets de requisições do load balancer, backlog de mensagens do SQS (visíveis e não visíveis), GroupInServiceInstances dos dois Auto Scaling Groups, CPUUtilization, ApproximateAgeOfOldestMessage e integridade do grupo de destino por zona.*

### 📸 Figura 2 – Escala do backend por backlog no histórico do Auto Scaling Group

Com a arquitetura visível, passei a escalar o backend pelo trabalho real da fila. Troquei a política por CPU pela `SQS-Backlog-Backend- lucasbarretto`, que divide as mensagens visíveis pelas instâncias em serviço e mira 5 mensagens por instância. Para testar, gerei carga seguindo o roteiro: deixei o worker mais lento e enviei um lote de mensagens. O histórico de atividades do `asg-backend-lucasbarretto` mostra o resultado: por volta de 22:18 UTC um alarme de alta acionou a política, a capacidade desejada passou de 1 para 2 e o grupo lançou uma nova instância. Por volta de 22:36 UTC, um alarme de baixa devolveu a capacidade de 2 para 1 e o grupo encerrou uma instância. A primeira atividade da lista é o lançamento da instância inicial, na criação do grupo. O ARN do grupo aparece tarjado.

<div align="center"><img src="docs/images/autoscalling-evidence.png" alt="Histórico de atividades do Auto Scaling Group asg-backend-lucasbarretto com lançamento e encerramento de instâncias disparados pela política de backlog" width="800" /></div>

*Figura 2: Aba Atividade do Auto Scaling Group asg-backend-lucasbarretto (capacidade desejada 1, limites de 1 a 2), com o histórico de 3 atividades: lançamento da instância inicial, lançamento de uma nova instância após o alarme de alta da política SQS-Backlog-Backend- lucasbarretto (de 1 para 2) e encerramento de uma instância após o alarme de baixa (de 2 para 1). ARN tarjado.*

### 📸 Figura 3 – Instâncias EC2 durante os testes

No EC2, filtrei as instâncias pelo meu nome e conferi o efeito do escalonamento. A lista mostra 6 instâncias `t2.micro`: cinco em execução, com as 2 verificações de status aprovadas, e a `backend1-lucasbarretto` interrompida. Elas se distribuem entre `us-west-1a` e `us-west-1c`, e o ID da `asg-backend-lucasbarretto` coincide com o da instância lançada na Figura 2. As colunas de DNS público, endereço IPv4 e IP elástico aparecem vazias para todas, o que mostra que nenhuma instância tem IP público.

<div align="center"><img src="docs/images/ec2-instances.png" alt="Lista de seis instâncias EC2 com estado, zona de disponibilidade e colunas de IP público vazias" width="800" /></div>

*Figura 3: Painel de instâncias do EC2, filtrado por lucasbarretto, com 6 instâncias t2.micro (5 em execução com 2/2 verificações de status e 1 interrompida), zonas us-west-1a e us-west-1c e as colunas de DNS IPv4 público, endereço IPv4, IP elástico e IPs IPv6 sem valores.*

### 📸 Figura 4 – Alarmes do CloudWatch

Com a escala funcionando, faltava ser avisado quando algo sai do esperado. Conferi os 6 alarmes filtrados pelo meu nome. Dois são meus, o `alarm-cpu-frontend-lucasbarretto` e o `alarm-dlq-lucasbarretto`, e quatro são gerados automaticamente pelas políticas de monitoramento do objetivo dos dois Auto Scaling Groups, com um alarme de alta e um de baixa para cada. Os do backend mostram o novo critério: backlog por instância maior que 5 para subir e menor que 3,5 para descer. O `alarm-dlq-lucasbarretto` aparece em alarme, com a condição de mensagens visíveis na DLQ maior que 1 em 1 minuto. O alarme de baixa do frontend também aparece em alarme, o que acontece enquanto a CPU fica baixa. Todos têm as ações habilitadas.

<div align="center"><img src="docs/images/cloudwatch-test.png" alt="Lista de seis alarmes do CloudWatch com estado, ações e condições" width="800" /></div>

*Figura 4: Lista de alarmes do CloudWatch filtrada por lucasbarretto, com 6 alarmes e ações habilitadas: alarm-dlq-lucasbarretto e o alarme de baixa do frontend em alarme, e os demais em OK, incluindo alarm-cpu-frontend-lucasbarretto (CPU maior ou igual a 60 em 5 minutos) e os alarmes do backend por backlog por instância.*

### 📸 Figura 5 – E-mail de alerta enviado pelo SNS

O alerta chegou até mim. Quando a falha de processamento levou mensagens para a DLQ, o alarme mudou de OK para ALARM em 04/12/2026 às 22:19:58 UTC e o tópico `alertas-lucasbarretto` enviou o e-mail. Ele traz a região (US West, N. California), o motivo da mudança de estado, com o valor máximo de 4 mensagens visíveis contra o limite de 1, e a métrica monitorada: `ApproximateNumberOfMessagesVisible` da fila `dlq-registros-lucasbarretto`, com período de 60 segundos e estatística Máximo. O ID da conta e os ARNs do alarme e do tópico aparecem tarjados.

<div align="center"><img src="docs/images/sns-test.png" alt="E-mail do AWS Notifications com o alarme alarm-dlq-lucasbarretto na mudança de estado de OK para ALARM" width="800" /></div>

*Figura 5: E-mail "ALARM: alarm-dlq-lucasbarretto" enviado pelo AWS Notifications, com mudança de estado de OK para ALARM em 22:19:58 UTC, métrica ApproximateNumberOfMessagesVisible da fila dlq-registros-lucasbarretto e ação de alarme no tópico SNS. ID da conta e ARNs tarjados.*

### 💻 Arquivos de código usados na política de escala e nos testes

Os arquivos que usei na política de escala do backend e nos testes ficam versionados na pasta `docs/code/`. Não colo os comandos aqui no corpo do documento; deixo cada arquivo linkado.

| Arquivo | Etapa relacionada | Link |
|---|---|---|
| `SQS-Backlog-Backend- lucasbarretto.json` | Política de escala do backend por backlog por instância, com metric math (mensagens visíveis divididas pelas instâncias em serviço) e valor de destino 5 | [SQS-Backlog-Backend- lucasbarretto.json](docs/code/SQS-Backlog-Backend-%20lucasbarretto.json) |
| `test.txt` | Comandos de apoio aos testes de falha, com a lentidão do worker, o lote de mensagens e a simulação de falha para a DLQ | [test.txt](docs/code/test.txt) |

### 🧪 Testes e ações realizadas

| Teste / Ação Realizada | Resultado Observado | Status |
|---|---|---|
| Habilitei a coleta de métricas de grupo nos dois Auto Scaling Groups e montei o dashboard com seis widgets | Dashboard com as métricas do ALB, dos ASGs e do SQS (Figura 1) | ✅ |
| Troquei a regra HTTP do security group do ALB para usar a prefix list gerenciada do CloudFront, no lugar de qualquer origem | Entrada restrita aos IPs do CloudFront; pelo roteiro, o acesso pelo CloudFront segue normal e o acesso direto ao DNS do ALB deixa de responder | ✅ |
| Criei o tópico SNS `alertas-lucasbarretto` e a assinatura por e-mail | Assinatura confirmada, com o e-mail de alerta recebido (Figura 5) | ✅ |
| Criei o alarme `alarm-cpu-frontend-lucasbarretto` | Alarme em OK, com CPU média maior ou igual a 60 em 5 minutos e ações habilitadas (Figura 4) | ✅ |
| Criei o alarme `alarm-dlq-lucasbarretto` | Alarme que dispara com mensagens visíveis na DLQ, em alarme e com e-mail recebido (Figuras 4 e 5) | ✅ |
| Substituí a política de CPU do backend pela política `SQS-Backlog-Backend- lucasbarretto` | Alarmes de backlog por instância criados, com alvo de 5 mensagens (Figura 4) | ✅ |
| Provoquei a falha de capacidade: worker mais lento e lote de mensagens, com Run Command e CloudShell | Backlog subiu, o grupo do backend passou de 1 para 2 instâncias e depois voltou para 1 (Figuras 1, 2 e 3) | ✅ |
| Provoquei a falha de processamento, com mensagens que o backend não processou até irem para a DLQ | Alarme da DLQ acionado e e-mail recebido (Figuras 4 e 5) | ✅ |
| Habilitei o PITR na tabela `tabela-registros-lucasbarretto` com período de recuperação de 1 dia | PITR ativo na tabela, conforme o roteiro | ✅ |
| Criei o monitor `Anomaly-lab-lucasbarretto` e a assinatura `AnomalyAlerta-lucasbarretto` no Cost Anomaly Detection | Monitor gerenciado pela AWS, por serviços, com resumos diários e limite de 10% acima do esperado, conforme o roteiro | ✅ |

---

## 🔍 Validação

Para fechar a história, estas são as evidências de que a arquitetura passou a ser observável e a reagir como esperado.

| Status | Item Testado | Resultado Observado |
|---|---|---|
| ✅ | Dashboard com as métricas | Seis widgets reunindo ALB, ASGs e SQS em um só painel (Figura 1) |
| ✅ | CPU versus backlog | Backlog chegou a cerca de 25 mensagens enquanto a CPU ficou entre 1,1% e 1,4%, o que confirma que a CPU não enxerga o trabalho da fila (Figura 1) |
| ✅ | Escala do backend por backlog | Capacidade de 1 para 2 por volta de 22:18 UTC e de 2 para 1 por volta de 22:36 UTC (Figuras 1 e 2) |
| ✅ | Instância lançada pela escala | `asg-backend-lucasbarretto` em execução, com 2/2 verificações de status e sem IP público (Figura 3) |
| ✅ | Alarmes do CloudWatch | 6 alarmes com ações habilitadas, incluindo os de CPU do frontend, da DLQ e os de backlog do backend (Figura 4) |
| ✅ | Alerta por e-mail | E-mail do alarme da DLQ recebido pelo tópico `alertas-lucasbarretto` (Figura 5) |

Em conjunto, as evidências mostram que consigo enxergar a arquitetura, que o backend escala pelo trabalho real da fila e que uma falha de processamento chega até mim por e-mail.

---

## 💡 Principais Aprendizados

Se a Fase 01 me ensinou a construir uma aplicação resiliente e a Fase 02 me ensinou a mantê-la com menos esforço manual, a Fase 03 me ensinou a operá-la com confiança. Estes são os principais aprendizados:

- 📊 **Observabilidade primeiro:** Aprendi na prática que um dashboard reúne as métricas de vários serviços em um só lugar, e que métricas com unidades diferentes, como porcentagem e contagem, pedem gráficos separados para não distorcer a leitura.
- 📐 **CPU não é a métrica de um consumidor de fila:** Compreendi, e vi no dashboard, que a CPU ficou perto de 1% enquanto o backlog crescia. Escalar pelo backlog por instância, calculado com metric math, reflete o trabalho que realmente está esperando.
- 💥 **Falhas de propósito ensinam:** Analisei dois tipos diferentes de falha, a de capacidade, que o Auto Scaling resolve sozinho, e a de processamento, que termina na DLQ e exige atenção humana.
- 🔔 **Alertas que pedem atenção certa:** Percebi que o alarme da DLQ reage a poucos pontos de dados porque uma mensagem com falha já merece atenção, enquanto o de CPU olha uma tendência. Também vi que a assinatura por e-mail do SNS precisa ser confirmada para os alertas chegarem.
- 🔒 **Prefix list gerenciada:** Entendi que restringir o load balancer a uma lista de IPs mantida pela AWS fecha a entrada direta sem precisar atualizar endereços à mão.
- 🗄️ **Recuperação de dados:** Vi como o Point-in-Time Recovery permite voltar a tabela do DynamoDB a um ponto anterior no tempo após um erro ou uma exclusão acidental.
- 💰 **Custo também se monitora:** Compreendi que o Cost Anomaly Detection olha o comportamento do gasto e avisa sobre desvios, o que complementa um orçamento com limite fixo.
- 🧠 **Relevância para a prova:** Os conceitos de CloudWatch (métricas, dashboards e alarmes), SNS, Auto Scaling com política de monitoramento do objetivo e métrica personalizada, SQS com Dead-Letter Queue, security groups com prefix lists gerenciadas, DynamoDB com PITR e gerenciamento de custos aparecem com frequência nas questões do SAA-C03, especialmente nos cenários sobre excelência operacional, monitoramento, resiliência e otimização de custos.

Com a plataforma observável, protegida e testada sob falha, fecho a série com ideias de evolução que o material do curso sugere e que não implementei neste projeto:

- 🔐 HTTPS de ponta a ponta, com certificado no ACM e domínio próprio no Route 53.
- 🛡️ AWS WAF no CloudFront, para proteção contra bots e limite de requisições.
- 🧱 Infraestrutura como código (CloudFormation, Terraform ou CDK), para transformar todo o laboratório manual em código versionado.
- 🚀 Pipeline de CI/CD para atualizar a aplicação sem mexer em instâncias.
- 🔎 Logs centralizados no CloudWatch Logs e políticas do IAM de menor privilégio.

---

## ☁️ Serviços Abordados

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

| Serviço | Papel no Laboratório |
|---|---|
| Amazon CloudWatch (dashboard, alarmes e métricas) | Reuniu as métricas da arquitetura em um painel, alimentou as políticas de escala e acionou os alertas |
| Amazon SNS | Enviou os e-mails de alerta quando o alarme da DLQ mudou de estado |
| Amazon EC2 Auto Scaling | Passou a escalar o backend pelo backlog de mensagens por instância, no lugar da CPU |
| Amazon SQS (fila principal e DLQ) | Forneceu as métricas de backlog para a escala e a DLQ observada pelo alarme |
| Amazon VPC (security group e prefix list) | Restringiu a entrada do load balancer aos IPs do CloudFront |
| Amazon CloudFront | Seguiu como a porta de entrada dos usuários, agora a única origem aceita pelo load balancer |
| Amazon DynamoDB | Ganhou o Point-in-Time Recovery para recuperação a um ponto anterior no tempo |
| AWS Systems Manager (Run Command) | Executou comandos nas instâncias sem SSH, usados nos testes de falha |
| AWS Cost Anomaly Detection | Monitorou o gasto por serviço e avisa por e-mail quando foge do padrão |

---

## 👤 Autor

**Lucas Barretto**

<p>
  <a href="https://www.linkedin.com/in/lucaspimentabarretto"><img src="https://img.shields.io/badge/LinkedIn-Lucas%20Barretto-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
  <a href="https://github.com/lbarretto"><img src="https://img.shields.io/badge/GitHub-lbarretto-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>
</p>

---

<p align="center">Laboratório realizado como parte do programa Escola da Nuvem, Turma C10 OUT – DPCN 19 🚀</p>

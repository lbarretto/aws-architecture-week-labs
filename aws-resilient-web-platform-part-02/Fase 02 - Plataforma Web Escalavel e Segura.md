<h1 align="center">🏗️ Fase 02 – Plataforma Web Escalável e Segura</h1>

<div align="center"><img src="docs/images/cover_pt1.png" alt="Capa da Fase 02 – Plataforma Web Escalável e Segura" width="1000" /></div>

<p align="center"><strong>Auto Scaling, CloudFront, Parameter Store, Session Manager e DLQ sobre a arquitetura de 3 camadas da Fase 01</strong></p>

<p align="center">
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2%20Auto%20Scaling-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2 Auto Scaling" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20CloudFront-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon CloudFront" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Management-AWS%20Systems%20Manager-232F3E?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS Systems Manager" />
  <img src="https://img.shields.io/badge/Security-AWS%20IAM-DD344C?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS IAM" />
  <img src="https://img.shields.io/badge/Tema-Escalabilidade%20e%20Seguran%C3%A7a-2E7D32?style=flat-square" alt="Tema" />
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

Este projeto nasceu de um desafio proposto pela Escola da Nuvem durante a Semana de Arquitetura e faz parte da minha preparação para a certificação **AWS Certified Solutions Architect – Associate**. Ele é a continuação direta da Fase 01 e tem um objetivo claro: deixar a infraestrutura mais robusta.

**Recapitulando a Fase 01:** montei uma aplicação web de 3 camadas com uma tabela no DynamoDB, uma fila no Amazon SQS separando o frontend do backend, grupos de segurança, uma role do IAM e quatro instâncias EC2 (duas por camada) em sub-redes privadas de duas Zonas de Disponibilidade, publicadas por meio de um Application Load Balancer. A aplicação funcionava, mas ainda tinha três fragilidades: a URL da fila e o nome da tabela estavam escritos dentro do código, qualquer mudança de recurso exigia ajustar manualmente cada instância e uma instância que ficasse indisponível não se recuperava sozinha.

**O que fiz nesta Fase 02:** centralizei as configurações no Parameter Store, ajustei a role do IAM para ler esses parâmetros e permitir acesso remoto pelo Session Manager (sem abrir SSH), atualizei o código do frontend e do backend, substituí as instâncias fixas por Launch Templates e Auto Scaling Groups, coloquei o CloudFront na frente do load balancer e adicionei uma Dead-Letter Queue à fila principal. Este projeto foi desenvolvido usando a região `us-west-1` (Norte da Califórnia).

Este é o segundo de uma série de três projetos, em que cada fase complementa a anterior.

> 💬 *Aprendi na prática que tirar as configurações do código e deixar a infraestrutura se recuperar e escalar sozinha reduz o trabalho manual e o risco de falha humana, além de deixar a arquitetura pronta para crescer.*

---

## 🎯 Objetivos

- 🧰 Centralizar a região, a URL da fila SQS e o nome da tabela do DynamoDB no Parameter Store, tirando essas informações do código.
- 🔐 Atualizar a role do IAM para permitir a leitura dos parâmetros e o acesso remoto pelo Session Manager, sem abrir a porta SSH.
- 💻 Acessar as instâncias EC2 pelo Session Manager para atualizar o código das aplicações.
- 🛠️ Atualizar o código do frontend e do backend para buscar as configurações no Parameter Store e validar que o fluxo continua funcionando.
- 📐 Criar Launch Templates para o frontend e para o backend, padronizando a criação das instâncias.
- 📈 Configurar Auto Scaling Groups com escala automática por uso de CPU, integrando o do frontend ao grupo de destino do load balancer.
- 🌐 Criar uma distribuição do Amazon CloudFront na frente do Application Load Balancer.
- 📮 Criar uma Dead-Letter Queue e associá-la à fila principal para guardar mensagens que falham no processamento.
- ✅ Validar o funcionamento do ambiente após as mudanças.

---

## 🧩 Cenário

Continuei no papel de responsável pelas decisões de arquitetura em nuvem da empresa. A aplicação da Fase 01 estava no ar, mas ainda não era robusta o suficiente: tinha informações de configuração fixas no código, dependia de instâncias que não se recuperavam sozinhas e não conseguia acompanhar variações de demanda. O desafio desta fase foi resolver esses pontos sem refazer o que já funcionava, apenas evoluindo a arquitetura existente.

| Parâmetro | Valor |
|---|---|
| Região AWS | `us-west-1` (deduzida das AZs `us-west-1a` e `us-west-1c` que aparecem no console) |
| Base herdada da Fase 01 | `projeto-vpc`, ALB `projeto-alb-lucasbarretto`, grupo de destino `grupo-frontend-lucasbarretto`, fila `fila-registros-lucasbarretto` e tabela `tabela-registros-lucasbarretto` |
| Parameter Store | 3 parâmetros do tipo String (nível Padrão): `/projeto/lucasbarretto/region`, `/projeto/lucasbarretto/sqs/queue-url` e `/projeto/lucasbarretto/dynamodb/table-name` |
| Role do IAM | `ec2-role-lucasbarretto`, com as políticas `AmazonSSMManagedInstanceCore` e `AmazonSSMReadOnlyAccess` somadas às da Fase 01 |
| Acesso remoto às instâncias | Session Manager, sem porta SSH aberta e sem par de chaves |
| Modelos de execução | `Frontend-lucasbarretto` e `Backend-lucasbarretto` (`t2.micro`, sem par de chaves, security group das EC2, perfil `ec2-role-lucasbarretto` e dados do usuário com o código atualizado) |
| Auto Scaling Group do frontend | `asg-frontend-lucasbarretto`: sub-redes private1 e private2, anexado ao grupo de destino com verificações de integridade do ELB, capacidade desejada 1 (mínimo 1, máximo 2) e política de escala por CPU média de 60% |
| Auto Scaling Group do backend | `asg-backend-lucasbarretto`: sub-redes private3 e private4, sem load balancer, capacidade desejada 1 (mínimo 1, máximo 2) e política de escala por CPU média de 60% |
| Distribuição CloudFront | `CloudFront-lucasbarretto`: plano Pay-as-you-go, tipo site ou aplicação única, todas as edge locations, origem no ALB via HTTP e sem WAF |
| Dead-Letter Queue | `dlq-registros-lucasbarretto`: retenção de 14 dias, timeout de visibilidade de 30 segundos, associada à fila principal com máximo de 3 recebimentos |

---

## 💼 Impacto para o Negócio

A Fase 01 entregou uma aplicação que funciona. A Fase 02 a transforma em uma aplicação que a empresa consegue manter, escalar e proteger com menos esforço. Para a empresa, isso significa menos intervenção manual quando algo muda ou falha, custo mais alinhado à demanda real e uma porta de entrada mais segura para os usuários.

### Benefícios em relação à Fase 01

| Aspecto | Fase 01 (antes) | Fase 02 (depois) | Benefício para o negócio |
|---|---|---|---|
| Configurações da aplicação | URL da fila e nome da tabela escritos dentro do código | Valores guardados no Parameter Store e lidos pela aplicação quando ela inicia | Trocar um recurso passa a exigir atualizar o parâmetro, e não editar o código de cada instância |
| Recuperação de falhas | Instâncias fixas: se uma ficasse indisponível, não voltava sozinha | Auto Scaling Groups mantêm a capacidade desejada e substituem instâncias com problema | Menor risco de indisponibilidade prolongada e menos intervenção manual |
| Variação de demanda | Capacidade fixa, sujeita a sobrecarga em picos e a instâncias ociosas em baixa demanda | Escala automática por CPU, entre 1 e 2 instâncias por camada | Capacidade mais alinhada à demanda, com custo proporcional ao uso dentro dos limites definidos |
| Criação de instâncias | Configuração manual a cada instância | Launch Templates padronizam as novas instâncias | Instâncias novas nascem iguais, sem retrabalho e com menos chance de erro humano |
| Acesso administrativo | Instâncias sem par de chaves e sem IP público, sem um caminho de administração | Session Manager, autenticado por IAM, sem porta SSH aberta | Acesso controlado por permissões e sem ampliar a superfície de ataque |
| Entrega aos usuários | Acesso direto ao load balancer, em HTTP | CloudFront à frente do ALB, com HTTPS entre usuário e CloudFront | Conexão mais segura para o usuário e conteúdo entregue por pontos de presença mais próximos, o que ajuda a reduzir a latência |
| Mensagens com falha | Uma mensagem que falhava continuava voltando à fila principal, sem um destino para análise | Dead-Letter Queue recebe a mensagem após 3 recebimentos, com retenção de 14 dias | Mensagens problemáticas ficam guardadas para análise e reprocessamento, sem travar o fluxo |

### Por que a empresa deveria adotar estas melhorias

A principal razão é que elas reduzem o trabalho manual e a dependência de pessoas para manter o ambiente de pé. Uma configuração que muda em um único lugar, instâncias que se substituem sozinhas e uma capacidade que acompanha a demanda diminuem o risco de erro humano e o tempo de indisponibilidade. Do ponto de vista de segurança, trocar o acesso por chave e porta aberta pelo Session Manager e colocar o CloudFront na frente da aplicação reduz a exposição. E, do ponto de vista de continuidade, a DLQ garante que uma mensagem com problema não se perca. Todas essas melhorias usam serviços gerenciados da AWS, então a equipe gasta menos tempo operando infraestrutura e mais tempo evoluindo a aplicação.

---

## 🏗️ Arquitetura

### Arquitetura da Fase 01

<div align="center"><img src="../aws-resilient-web-platform-part-01/docs/images/proj1_EN.drawio.png" alt="Diagrama da arquitetura desenvolvida na Fase 01 da plataforma web resiliente de 3 camadas" width="1000" /></div>

*Figura: Diagrama da arquitetura desenvolvida na Fase 01 da plataforma web resiliente de 3 camadas.*

### Arquitetura da Fase 02 (Nova Versão)

<div align="center"><img src="docs/images/proj2_EN.drawio.png" alt="Diagrama da arquitetura desenvolvida na Fase 02, com CloudFront, Application Load Balancer, Auto Scaling Groups de frontend e backend, SQS com Dead-Letter Queue, DynamoDB, Session Manager e Parameter Store" width="1000" /></div>

*Figura: Diagrama da nova versão da arquitetura, desenvolvida na Fase 02 da plataforma web.*

---

## ✅ Pré-requisitos

- Conta ativa na AWS.
- Todos os recursos da Fase 01 em funcionamento (VPC, tabela do DynamoDB, fila SQS, security groups, role do IAM, grupo de destino e Application Load Balancer).
- Navegador atualizado (Firefox ou Chrome, já que vários navegadores bloqueiam acesso via HTTP).
- Permissões no IAM para usar Systems Manager, EC2, Auto Scaling, CloudFront, SQS e DynamoDB.
- Editor de texto para preparar os arquivos de código e os dados do usuário dos modelos de execução (usei o VSCode).
- Familiaridade intermediária com o Console de Gerenciamento da AWS.

> ⚠️ **Nota:** Ambiente de capacitação com permissões IAM restritas.

---

## 📊 Resultado

Registrei os resultados desta fase em figuras, arquivos de código e uma tabela de testes, cobrindo desde a centralização das configurações até a criação dos Auto Scaling Groups e da distribuição do CloudFront.

### 📸 Figura 1 – Parâmetros criados no Parameter Store

Nesta etapa, abri o Parameter Store e filtrei a listagem pelo meu nome para conferir os três parâmetros que criei. Todos são do tipo String, no nível Padrão, e seguem o caminho `/projeto/lucasbarretto/`: `dynamodb/table-name`, `region` e `sqs/queue-url`. A listagem mostra só os nomes e as datas de modificação, então os valores, que incluem a URL da fila, não aparecem.

<div align="center"><img src="docs/images/parameters.png" alt="Parameter Store com três parâmetros do tipo String sob o caminho /projeto/lucasbarretto" width="800" /></div>

*Figura 1: Parameter Store, aba Meus parâmetros, filtrada por "lucasbarretto", listando os parâmetros /projeto/lucasbarretto/dynamodb/table-name, /projeto/lucasbarretto/region e /projeto/lucasbarretto/sqs/queue-url, todos do nível Padrão, tipo String e tipo de dados text, modificados em 04/12/2026 (GMT).*

### 📸 Figura 2 – Aplicação web com o código atualizado

Com o frontend rodando o código atualizado, que busca a região e a URL da fila no Parameter Store, enviei uma requisição pelo formulário. A página respondeu com a mensagem verde de sucesso e o texto mudou em relação à Fase 01: em vez de "Request ID", agora aparece apenas "ID" seguido do identificador, que é o formato do código novo. Isso indica que a versão atualizada do frontend subiu e conseguiu ler os parâmetros.

<div align="center"><img src="docs/images/frontend-test.png" alt="Página Frontend Web Application com mensagem verde de sucesso exibindo o ID da requisição no novo formato" width="800" /></div>

*Figura 2: Página "Frontend Web Application" exibindo a mensagem de sucesso no novo formato, "Request submitted successfully! ID:" seguido do identificador da requisição.*

### 📸 Figura 3 – Registros processados na tabela do DynamoDB

Aqui conferi a tabela `tabela-registros-lucasbarretto` com a opção de explorar itens. A varredura retornou 6 itens, todos com `status` igual a `processed`. Cinco deles são os registros da Fase 01 e o sexto, com o texto "Say My Name" e `processedAt` em 04/12/2026 (UTC), é posterior aos demais, o que mostra que o backend continua gravando novos registros.

<div align="center"><img src="docs/images/dynamodb.png" alt="Tabela tabela-registros-lucasbarretto no DynamoDB com 6 itens processados" width="800" /></div>

*Figura 3: Explorador de itens do DynamoDB para a tabela tabela-registros-lucasbarretto, com varredura concluída e 6 itens retornados, exibindo as colunas requestId, data, processedAt e status com valor "processed".*

### 📸 Figura 4 – Monitoramento da fila SQS

Na aba de monitoramento da fila principal, os gráficos mostram uma mensagem enviada, uma recebida e uma excluída no período, enquanto a idade da mensagem mais antiga e as métricas de mensagens atrasadas, não visíveis e visíveis ficaram em zero. Ou seja, o backend consumiu a mensagem logo depois de ela chegar, sem formar fila de espera. O tamanho da mensagem enviada aparece como 125 bytes, e a métrica de recebimentos vazios oscila pouco, o que é coerente com os workers do backend consultando a fila continuamente.

<div align="center"><img src="docs/images/sqs.png" alt="Gráficos de monitoramento da fila SQS com mensagens enviadas, recebidas e excluídas" width="800" /></div>

*Figura 4: Monitoramento da fila SQS, janela de 3 horas em UTC, com os gráficos de idade da mensagem mais antiga, mensagens atrasadas, não visíveis e visíveis, recebimentos vazios, mensagens excluídas, recebidas, enviadas e tamanho da mensagem enviada.*

### 📸 Figura 5 – Auto Scaling Group do frontend

Nesta etapa, abri o Auto Scaling Group `asg-frontend-lucasbarretto` e conferi a visão geral: capacidade desejada 1, limites de escala de 1 a 2 e status "Na capacidade desejada". O modelo de execução é o `Frontend-lucasbarretto` (versão Default, `t2.micro`) e o grupo cobre duas sub-redes, uma em `us-west-1a` e outra em `us-west-1c`, com distribuição em melhor esforço equilibrado. O ARN do grupo e o campo Proprietário aparecem tarjados.

<div align="center"><img src="docs/images/asg-frontend-lucasbarretto.png" alt="Detalhes do Auto Scaling Group asg-frontend-lucasbarretto com capacidade desejada 1 e limites de 1 a 2" width="800" /></div>

*Figura 5: Detalhes do Auto Scaling Group asg-frontend-lucasbarretto, com capacidade desejada 1, limites de ajuste de escala de 1 a 2, status "Na capacidade desejada", modelo de execução Frontend-lucasbarretto, tipo de instância t2.micro e duas sub-redes nas zonas us-west-1c e us-west-1a. ARN e Proprietário tarjados.*

### 📸 Figura 6 – Auto Scaling Group do backend

Fiz a mesma conferência no Auto Scaling Group `asg-backend-lucasbarretto`. Ele também aparece com capacidade desejada 1, limites de 1 a 2 e status "Na capacidade desejada", usando o modelo de execução `Backend-lucasbarretto` (versão Default, `t2.micro`) e duas sub-redes em `us-west-1a` e `us-west-1c`. O ARN do grupo e o campo Proprietário aparecem tarjados.

<div align="center"><img src="docs/images/asg-backend-lucasbarretto.png" alt="Detalhes do Auto Scaling Group asg-backend-lucasbarretto com capacidade desejada 1 e limites de 1 a 2" width="800" /></div>

*Figura 6: Detalhes do Auto Scaling Group asg-backend-lucasbarretto, com capacidade desejada 1, limites de ajuste de escala de 1 a 2, status "Na capacidade desejada", modelo de execução Backend-lucasbarretto, tipo de instância t2.micro e duas sub-redes nas zonas us-west-1c e us-west-1a. ARN e Proprietário tarjados.*

### 📸 Figura 7 – Distribuição do CloudFront

Aqui validei a distribuição `CloudFront-lucasbarretto`. A tela geral mostra o plano Pay-as-you-go, a descrição "Single website or app", a classe de preço que usa todas as edge locations e o suporte às versões HTTP/2, HTTP/1.1 e HTTP/1.0, com os logs desativados. O nome de domínio da distribuição aparece na parte superior e o ARN está tarjado. A origem no Application Load Balancer vem das opções que escolhi na criação e não aparece nesta tela.

<div align="center"><img src="docs/images/cloudfront.png" alt="Detalhes da distribuição CloudFront-lucasbarretto no plano Pay-as-you-go" width="800" /></div>

*Figura 7: Detalhes da distribuição CloudFront-lucasbarretto (Standard), com plano Pay-as-you-go, descrição "Single website or app", classe de preço "Use all edge locations (best performance)", versões HTTP suportadas HTTP/2, HTTP/1.1 e HTTP/1.0 e registro em log desativado. ARN tarjado.*

### 💻 Comandos executados nas sessões do Session Manager e nos modelos de execução

Os arquivos que usei para atualizar as aplicações e para montar os modelos de execução ficam versionados na pasta `docs/code/`. Não colo os comandos aqui no corpo do documento; deixo cada arquivo linkado.

| Arquivo | Etapa relacionada | Link |
|---|---|---|
| `session-manager-frontend.txt` | Sessão do Session Manager no frontend: atualização do código da aplicação e reinício do serviço | [session-manager-frontend.txt](docs/code/session-manager/session-manager-frontend.txt) |
| `session-manager-backend.txt` | Sessão do Session Manager no backend: atualização do código do worker e reinício do serviço | [session-manager-backend.txt](docs/code/session-manager/session-manager-backend.txt) |
| `frontend-lucasbarretto-code-phase2.sh` | Versão da Fase 02 do código do frontend, que lê a região e a URL da fila no Parameter Store | [frontend-lucasbarretto-code-phase2.sh](docs/code/session-manager/frontend-lucasbarretto-code-phase2.sh) |
| `backend-lucasbarretto-code-phase2.sh` | Versão da Fase 02 do código do backend, que lê a região, a URL da fila e o nome da tabela no Parameter Store | [backend-lucasbarretto-code-phase2.sh](docs/code/session-manager/backend-lucasbarretto-code-phase2.sh) |
| `Frontend-lucasbarretto.txt` | Dados do usuário do modelo de execução do frontend, usado pelo Auto Scaling Group `asg-frontend-lucasbarretto` | [Frontend-lucasbarretto.txt](docs/code/launch-templates/Frontend-lucasbarretto.txt) |
| `Backend-lucasbarretto.txt` | Dados do usuário do modelo de execução do backend, usado pelo Auto Scaling Group `asg-backend-lucasbarretto` | [Backend-lucasbarretto.txt](docs/code/launch-templates/Backend-lucasbarretto.txt) |

### 🧪 Testes e ações realizadas

| Teste / Ação Realizada | Resultado Observado | Status |
|---|---|---|
| Criei os parâmetros de região, URL da fila SQS e nome da tabela no Parameter Store | Três parâmetros String no nível Padrão sob o caminho `/projeto/lucasbarretto/` (Figura 1) | ✅ |
| Anexei `AmazonSSMManagedInstanceCore` e `AmazonSSMReadOnlyAccess` à role `ec2-role-lucasbarretto` | Role habilitada para ler os parâmetros e para o acesso pelo Session Manager; a aplicação atualizada subiu lendo os parâmetros (Figura 2) | ✅ |
| Acessei as instâncias de frontend e de backend pelo Session Manager | Sessões abertas sem porta SSH e sem par de chaves, conforme o roteiro | ✅ |
| Atualizei o código do frontend para buscar as configurações no Parameter Store e reiniciei o serviço | A página respondeu com a mensagem de sucesso no novo formato (Figura 2) | ✅ |
| Atualizei o código do backend para buscar as configurações no Parameter Store e reiniciei o serviço | Novos registros processados na tabela e mensagem consumida logo após o envio (Figuras 3 e 4) | ✅ |
| Criei os modelos de execução `Frontend-lucasbarretto` e `Backend-lucasbarretto` e passei a usar instâncias gerenciadas pelos Auto Scaling Groups no lugar das fixas | Modelos em uso nos dois grupos, versão Default e `t2.micro` (Figuras 5 e 6) | ✅ |
| Criei o Auto Scaling Group `asg-frontend-lucasbarretto` anexado ao grupo de destino | Capacidade desejada 1, limites de 1 a 2 e status "Na capacidade desejada" (Figura 5) | ✅ |
| Criei o Auto Scaling Group `asg-backend-lucasbarretto` | Capacidade desejada 1, limites de 1 a 2 e status "Na capacidade desejada" (Figura 6) | ✅ |
| Criei a distribuição `CloudFront-lucasbarretto` com o Application Load Balancer como origem | Distribuição criada no plano Pay-as-you-go, com todas as edge locations (Figura 7) | ✅ |
| Criei a Dead-Letter Queue `dlq-registros-lucasbarretto` e a associei à fila principal com máximo de 3 recebimentos | DLQ configurada para receber as mensagens que falham após 3 recebimentos, com retenção de 14 dias, conforme o roteiro | ✅ |

---

## 🔍 Validação

| Status | Item Testado | Resultado Observado |
|---|---|---|
| ✅ | Parâmetros no Parameter Store | Três parâmetros String no nível Padrão sob `/projeto/lucasbarretto/` (Figura 1) |
| ✅ | Aplicação com o código atualizado | Página respondendo com a mensagem de sucesso no formato novo, "ID:" (Figura 2) |
| ✅ | Persistência no DynamoDB | 6 itens retornados, todos com `status` igual a `processed`, incluindo um registro novo além dos 5 da Fase 01 (Figura 3) |
| ✅ | Consumo da fila SQS | Mensagem enviada, recebida e excluída, sem mensagens aguardando (Figura 4) |
| ✅ | Auto Scaling Group do frontend | Capacidade desejada 1, limites de 1 a 2, status "Na capacidade desejada" e duas sub-redes (Figura 5) |
| ✅ | Auto Scaling Group do backend | Capacidade desejada 1, limites de 1 a 2, status "Na capacidade desejada" e duas sub-redes (Figura 6) |
| ✅ | Distribuição do CloudFront | Distribuição `CloudFront-lucasbarretto` criada, no plano Pay-as-you-go (Figura 7) |

---

## 💡 Principais Aprendizados

- 🧰 **Configuração fora do código:** Aprendi na prática que o Parameter Store permite guardar região, URL da fila e nome da tabela em um só lugar, o que evita editar o código de cada instância a cada mudança.
- 🔑 **SecureString para o que é sensível:** Compreendi que o tipo String atende bem quando os valores não são segredos, e que dados sensíveis, como senhas, devem usar SecureString com criptografia do KMS.
- 💻 **Acesso sem SSH:** Vi como o Session Manager abre um terminal na instância com autenticação por IAM, sem porta 22, sem par de chaves e sem IP público.
- 📐 **Launch Templates:** Entendi que o modelo de execução guarda a configuração da instância e garante que cada nova máquina nasça igual às demais.
- 📈 **Auto Scaling e recuperação:** Analisei como o Auto Scaling Group mantém a capacidade desejada, substitui instâncias com problema e ajusta o número de instâncias com base em uma meta de uso de CPU.
- 🌐 **CloudFront à frente do ALB:** Percebi que o CloudFront entrega o conteúdo a partir de pontos de presença próximos do usuário, com HTTPS na ponta do usuário e HTTP até o load balancer.
- 📮 **Dead-Letter Queue:** Compreendi que a DLQ guarda as mensagens que o backend não conseguiu processar depois de um número máximo de recebimentos, preservando-as para análise em vez de perdê-las.
- 🧠 **Relevância para a prova:** Os conceitos de Auto Scaling com Launch Templates e políticas de escala, CloudFront como camada de distribuição, SQS com Dead-Letter Queue e visibility timeout, Systems Manager (Parameter Store e Session Manager) e permissões por IAM Roles aparecem com frequência nas questões do SAA-C03, especialmente nos cenários sobre alta disponibilidade, escalabilidade, desacoplamento e segurança.

---

## ☁️ Serviços Abordados

<p>
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2%20Auto%20Scaling-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2 Auto Scaling" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20CloudFront-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon CloudFront" />
  <img src="https://img.shields.io/badge/Networking-Elastic%20Load%20Balancing-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Elastic Load Balancing" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square&logo=amazondynamodb&logoColor=white" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Management-AWS%20Systems%20Manager-232F3E?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS Systems Manager" />
  <img src="https://img.shields.io/badge/Security-AWS%20IAM-DD344C?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS IAM" />
</p>

| Serviço | Papel no Laboratório |
|---|---|
| Amazon EC2 Auto Scaling (Launch Templates e Auto Scaling Groups) | Padronizou a criação das instâncias, manteve a capacidade desejada de frontend e backend e passou a escalar cada camada conforme o uso de CPU |
| Amazon CloudFront | Passou a ficar na frente do Application Load Balancer como porta de entrada dos usuários, com HTTPS entre usuário e CloudFront |
| Elastic Load Balancing (ALB e grupo de destino) | Continuou distribuindo o tráfego entre os frontends, agora integrado ao Auto Scaling Group do frontend |
| Amazon SQS (fila principal e Dead-Letter Queue) | Manteve o desacoplamento entre frontend e backend e passou a guardar na DLQ as mensagens que falham após 3 recebimentos |
| Amazon DynamoDB | Continuou guardando de forma persistente as requisições processadas pelo backend |
| AWS Systems Manager (Parameter Store e Session Manager) | Centralizou as configurações das aplicações e permitiu o acesso remoto às instâncias sem SSH |
| AWS IAM | Ganhou as políticas que permitem às instâncias ler os parâmetros e usar o Session Manager |

---

## 👤 Autor

**Lucas Barretto**

<p>
  <a href="https://www.linkedin.com/in/lucaspimentabarretto"><img src="https://img.shields.io/badge/LinkedIn-Lucas%20Barretto-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
  <a href="https://github.com/lbarretto"><img src="https://img.shields.io/badge/GitHub-lbarretto-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>
</p>

---

<p align="center">Laboratório realizado como parte do programa Escola da Nuvem, Turma C10 OUT – DPCN 19 🚀</p>
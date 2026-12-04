<h1 align="center">🏗️ Fase 01 – Plataforma Web Resiliente de 3 Camadas</h1>

<div align="center"><img src="docs/images/cover_pt1.jpg" alt="Capa da Parte 01 – Plataforma Web Resiliente de 3 Camadas" width="1000" /></div>

<p align="center"><strong>Aplicação web com ALB, EC2, SQS e DynamoDB em múltiplas Zonas de Disponibilidade</strong></p>

<p align="center">
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2" />
  <img src="https://img.shields.io/badge/Networking-Elastic%20Load%20Balancing-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Elastic Load Balancing" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square&logo=amazondynamodb&logoColor=white" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Security-AWS%20IAM-DD344C?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS IAM" />
  <img src="https://img.shields.io/badge/Tema-Arquitetura%20Resiliente%20de%203%20Camadas-2E7D32?style=flat-square" alt="Tema" />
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

Este projeto nasceu de um desafio proposto pela Escola da Nuvem durante a Semana de Arquitetura e faz parte da minha preparação para a certificação **AWS Certified Solutions Architect – Associate**. Nele, montei do zero uma aplicação web de 3 camadas (frontend, backend e banco de dados) pensada para ser escalável, resiliente e segura. Provisionei uma tabela no DynamoDB para guardar os registros, criei uma fila no Amazon SQS para separar o frontend do backend, estruturei os grupos de segurança e a role do IAM e subi quatro instâncias EC2, duas para cada camada, distribuídas em duas Zonas de Disponibilidade. Para fechar, publiquei a aplicação por meio de um Application Load Balancer, que é a única peça exposta à internet. Este projeto foi desenvolvido usando a região `us-west-1` (Norte da Califórnia).

Este é o primeiro de uma série de três projetos, em que cada dia complementa o anterior, e aqui construí a base sobre a qual as próximas etapas vão evoluir.

> 💬 *Aprendi na prática que desacoplar frontend e backend com uma fila faz com que a falha de uma camada não derrube a outra, e que distribuir as instâncias em mais de uma AZ mantém a aplicação no ar mesmo se uma zona ficar indisponível.*

---

## 🎯 Objetivos

- 🗄️ Criar uma tabela no DynamoDB para armazenar, a longo prazo, as requisições processadas.
- 📨 Criar uma fila Amazon SQS padrão para receber as requisições enviadas pelo frontend e desacoplar as camadas.
- 🛡️ Estruturar dois grupos de segurança, um para o Application Load Balancer e outro para as instâncias EC2, restringindo o tráfego das instâncias ao load balancer.
- 🔐 Definir uma role do IAM que dê às instâncias EC2 permissão para consumir o SQS e gravar no DynamoDB, sem armazenar chaves de acesso nas máquinas.
- 🖥️ Instanciar duas EC2 de frontend e duas de backend em sub-redes privadas, em Zonas de Disponibilidade diferentes.
- 🎯 Registrar as instâncias de frontend em um grupo de destino com verificação de integridade.
- ⚖️ Publicar a aplicação por meio de um Application Load Balancer voltado para a internet.
- ✅ Validar o fluxo ponta a ponta, do navegador até o registro gravado no DynamoDB.

---

## 🧩 Cenário

Assumi o papel de responsável pelas decisões de arquitetura em nuvem da empresa. O desafio era hospedar uma aplicação web de 3 camadas que continuasse funcionando mesmo diante de falhas, mantendo a superfície de exposição mínima. Parti de uma VPC já existente, com sub-redes públicas e privadas divididas entre duas Zonas de Disponibilidade, e construí as demais camadas por cima dela.

| Parâmetro | Valor |
|---|---|
| Região AWS | `us-west-1` (deduzida das AZs `us-west-1a` e `us-west-1c` que aparecem no console) |
| VPC | `projeto-vpc` (pré-existente) |
| Sub-redes | 2 públicas e 4 privadas, distribuídas em 2 AZs (blocos CIDR: não informados no roteiro) |
| Tabela DynamoDB | `tabela-registros-lucasbarretto` (chave de partição `requestId`, tipo String) |
| Fila SQS | `fila-registros-lucasbarretto` (tipo Padrão) |
| Security group do ALB | `loadbalancer-sg-lucasbarretto` (entrada HTTP a partir de qualquer origem IPv4) |
| Security group das EC2 | `ec2-sg-lucasbarretto` (entrada HTTP somente a partir do security group do ALB) |
| Role do IAM | `ec2-role-lucasbarretto` (políticas `AmazonDynamoDBFullAccess` e `AmazonSQSFullAccess`) |
| Instâncias | `frontend1`, `frontend2`, `backend1` e `backend2` (sufixo `-lucasbarretto`), AMI Amazon Linux 2023, `t2.micro`, sem par de chaves e sem IP público |
| Grupo de destino | `grupo-frontend-lucasbarretto` (instâncias, HTTP:80, HTTP1, health check no caminho `/` a cada 10 segundos) |
| Application Load Balancer | `projeto-alb-lucasbarretto` (voltado para a internet, IPv4, sub-redes públicas, listener HTTP:80) |

---

## 💼 Impacto para o Negócio

Receber requisições de usuários e processá-las de forma confiável é uma necessidade comum em empresas, principalmente em sistemas legados, em tarefas que levam vários minutos para terminar ou em aplicações que exigem mais controle e customização por parte da equipe. Esta solução é relevante porque ataca três riscos que costumam preocupar o negócio: ficar fora do ar, perder dados quando uma parte falha e expor mais do que o necessário à internet.

| Necessidade do negócio | Como a solução atende | Impacto |
|---|---|---|
| Manter a aplicação disponível mesmo com falhas | Duas instâncias por camada em Zonas de Disponibilidade diferentes, atrás de um load balancer com verificação de integridade | Se uma zona ou instância falhar, o tráfego segue para a instância saudável, reduzindo o risco de indisponibilidade |
| Não perder requisições quando o processamento falha ou atrasa | Fila SQS entre frontend e backend: a mensagem permanece na fila até o backend processá-la e excluí-la | O site continua aceitando envios mesmo com o backend lento ou fora do ar, e o processamento retoma de onde parou |
| Reduzir a superfície de ataque | Instâncias em sub-redes privadas, sem IP público, com apenas o load balancer exposto e security groups encadeados | Menor chance de acesso indevido às instâncias |
| Proteger credenciais da empresa | IAM Role anexada às instâncias, com credenciais temporárias | Não há chaves de acesso guardadas nas máquinas, o que diminui o risco de vazamento |
| Guardar o histórico de requisições | Tabela DynamoDB, serviço gerenciado | Registros persistidos de forma durável, sem a equipe precisar administrar um servidor de banco de dados |
| Poder crescer sem refazer tudo | Camadas independentes e desacopladas | Cada camada pode ser ampliada separadamente conforme a demanda |

> ℹ️ **Nota:** Não medi indicadores de negócio (custo, tempo de resposta ou percentual de disponibilidade) neste laboratório. Os impactos acima são qualitativos e decorrem das decisões de arquitetura. Em um ambiente real, eu também restringiria as políticas do IAM aos recursos específicos em vez de usar as políticas de acesso total do laboratório.

---

## 🏗️ Arquitetura

### Arquitetura Desenvolvida

<div align="center"><img src="docs/images/proj1_EN.drawio.png" alt="Diagrama da arquitetura desenvolvida da plataforma web resiliente de 3 camadas" width="1000" /></div>

*Figura: Diagrama da arquitetura desenvolvida da plataforma web resiliente de 3 camadas.*

---

## ✅ Pré-requisitos

- Conta ativa na AWS.
- Navegador atualizado (Firefox ou Chrome, já que vários navegadores bloqueiam acesso via HTTP).
- Permissões no IAM para usar EC2, ELB, SQS e DynamoDB.
- Editor de texto para ajustar os arquivos `.sh` (usei o VSCode).
- Familiaridade intermediária com o Console de Gerenciamento da AWS.
- VPC previamente criada, com 2 sub-redes públicas e 4 sub-redes privadas em duas Zonas de Disponibilidade.
- Internet Gateway e NAT Gateway já disponíveis na VPC.

> ⚠️ **Nota:** Ambiente de capacitação com permissões IAM restritas.

---

## 📊 Resultado

Registrei os resultados deste projeto em forma de testes e verificações, cobrindo desde o provisionamento de cada recurso até a validação do fluxo ponta a ponta, do navegador ao registro gravado no DynamoDB.

### 📸 Figura 1 – Instâncias EC2 em execução nas duas Zonas de Disponibilidade

Nesta etapa, conferi no painel do EC2 as quatro instâncias que subi para a aplicação, filtradas pelo meu nome. Todas aparecem em execução, do tipo `t2.micro`, com as 2 verificações de status aprovadas, e dá para ver a divisão por zona: `frontend1` e `backend1` em `us-west-1a`, `frontend2` e `backend2` em `us-west-1c`.

<div align="center"><img src="docs/images/ec2-instances.png" alt="Lista de quatro instâncias EC2 em execução, distribuídas entre as zonas us-west-1a e us-west-1c" width="800" /></div>

*Figura 1: Painel de instâncias do EC2 exibindo frontend1, backend1, frontend2 e backend2 com estado "Executando", tipo t2.micro, 2/2 verificações de status aprovadas e zonas us-west-1a e us-west-1c.*

### 📸 Figura 2 – Grupo de destino do frontend com os dois destinos íntegros

Aqui validei a saúde da camada web. Abri o grupo de destino `grupo-frontend-lucasbarretto`, associado ao `projeto-alb-lucasbarretto`, e confirmei que as duas instâncias de frontend estavam registradas na porta 80 e com status Healthy, uma em cada AZ. O contador mostra 2 destinos íntegros e nenhum não íntegro.

<div align="center"><img src="docs/images/grupo-frontend-lucasbarretto.png" alt="Detalhes do grupo de destino grupo-frontend-lucasbarretto com 2 destinos íntegros nas zonas us-west-1a e us-west-1c" width="800" /></div>

*Figura 2: Detalhes do grupo de destino grupo-frontend-lucasbarretto (tipo Instância, HTTP:80, HTTP1) com 2 destinos íntegros e 0 não íntegros. A aba Destinos lista frontend1 em us-west-1a e frontend2 em us-west-1c, ambos Healthy. O ARN do grupo aparece tarjado.*

### 📸 Figura 3 – Aplicação web confirmando o envio da requisição

Nesta etapa, acessei a aplicação pelo nome de DNS do Application Load Balancer, digitei um texto no formulário e enviei. A página respondeu com a mensagem verde de sucesso e exibiu o identificador da requisição, o que mostra que o frontend alcançou o SQS por meio da role do IAM.

<div align="center"><img src="docs/images/Frontend%20Web%20Application.png" alt="Página Frontend Web Application com mensagem verde de requisição enviada com sucesso e Request ID" width="800" /></div>

*Figura 3: Página "Frontend Web Application" exibindo a mensagem de sucesso com o Request ID logo após o envio de uma requisição pelo formulário.*

### 📸 Figura 4 – Monitoramento da fila SQS

Aqui analisei a aba de monitoramento da fila `fila-registros-lucasbarretto`, uma fila do tipo Padrão com criptografia SSE-SQS. Os gráficos mostram a idade da mensagem mais antiga crescendo enquanto havia mensagem aguardando e caindo a zero em seguida, enquanto as métricas de mensagens atrasadas e não visíveis permaneceram em zero. Isso é coerente com a sequência do laboratório: enviei mensagens antes de subir o backend e, depois que as instâncias de backend entraram no ar, elas passaram a consumir a fila. O ARN e a URL da fila aparecem tarjados.

<div align="center"><img src="docs/images/fila-registros-lucasbarretto.png" alt="Detalhes e aba Monitoramento da fila SQS fila-registros-lucasbarretto com gráficos de métricas" width="800" /></div>

*Figura 4: Detalhes da fila fila-registros-lucasbarretto (tipo Padrão, criptografia SSE-SQS) com a aba Monitoramento aberta, exibindo os gráficos de idade da mensagem mais antiga, mensagens atrasadas e não visíveis, mensagens visíveis, recebimentos vazios e mensagens excluídas. ARN e URL tarjados.*

### 📸 Figura 5 – Registros processados na tabela do DynamoDB

Para fechar a validação ponta a ponta, usei a opção de explorar itens da tabela `tabela-registros-lucasbarretto` e rodei uma varredura. Ela retornou 5 itens, todos com o campo `status` igual a `processed`, junto com `requestId`, `data` e `processedAt`. O prefixo do `requestId` do terceiro item coincide com o Request ID exibido na Figura 3, o que liga o envio feito no navegador ao registro gravado pelo backend.

<div align="center"><img src="docs/images/tabela-registros-lucasbarretto.png" alt="Tabela tabela-registros-lucasbarretto no DynamoDB com 5 itens processados" width="800" /></div>

*Figura 5: Explorador de itens do DynamoDB para a tabela tabela-registros-lucasbarretto, com varredura concluída e 5 itens retornados, exibindo as colunas requestId, data, processedAt e status com valor "processed".*

### 💻 Comandos executados na sessão de provisionamento das instâncias

Os dois scripts que usei no campo de dados do usuário das instâncias ficam versionados na pasta `docs/code/`. Não colo os comandos aqui no corpo do documento; deixo cada arquivo linkado.

| Arquivo | Etapa relacionada | Link |
|---|---|---|
| `frontend-lucasbarretto-code.sh` | Dados do usuário das instâncias `frontend1` e `frontend2`: instala as dependências e sobe a aplicação web que envia as requisições para a fila SQS | [frontend-lucasbarretto-code.sh](docs/code/frontend-lucasbarretto-code.sh) |
| `backend-lucasbarretto-code.sh` | Dados do usuário das instâncias `backend1` e `backend2`: instala as dependências e sobe o worker que lê a fila SQS e grava os registros no DynamoDB | [backend-lucasbarretto-code.sh](docs/code/backend-lucasbarretto-code.sh) |

### 🧪 Testes e ações realizadas

| Teste / Ação Realizada | Resultado Observado | Status |
|---|---|---|
| Criei a tabela do DynamoDB com `requestId` (String) como chave de partição | Tabela pronta para receber os registros processados pelo backend | ✅ |
| Criei a fila SQS padrão | Fila disponível para receber as mensagens enviadas pelo frontend | ✅ |
| Criei os security groups do ALB e das EC2 | Entrada do ALB aberta para HTTP e entrada das EC2 restrita ao security group do ALB, conforme o roteiro | ✅ |
| Criei a role do IAM para as EC2 com acesso ao DynamoDB e ao SQS | Role associada às quatro instâncias; o envio ao SQS e a gravação no DynamoDB funcionaram, o que indica permissões efetivas | ✅ |
| Executei as duas instâncias de frontend e as duas de backend em sub-redes privadas, sem IP público atribuído automaticamente | As 4 instâncias ficaram em execução, do tipo `t2.micro`, com 2/2 verificações de status aprovadas (Figura 1) | ✅ |
| Conferi a distribuição das instâncias por Zona de Disponibilidade | `frontend1` e `backend1` em `us-west-1a`; `frontend2` e `backend2` em `us-west-1c` (Figura 1) | ✅ |
| Criei o grupo de destino `grupo-frontend-lucasbarretto` e registrei os dois frontends | 2 destinos íntegros e 0 não íntegros, ambos na porta 80 e com status Healthy, um em cada AZ (Figura 2) | ✅ |
| Criei o Application Load Balancer `projeto-alb-lucasbarretto` voltado para a internet | Aplicação acessível pelo nome de DNS do ALB | ✅ |
| Enviei uma requisição pelo formulário da aplicação web | A página exibiu a mensagem verde de sucesso com o Request ID da requisição (Figura 3) | ✅ |
| Analisei as métricas da fila SQS na aba de monitoramento | A idade da mensagem mais antiga cresceu enquanto havia mensagem aguardando e voltou a zero em seguida; mensagens atrasadas e não visíveis permaneceram em zero, coerente com o backend consumindo a fila (Figura 4) | ✅ |
| Explorei os itens da tabela do DynamoDB | A varredura retornou 5 itens, todos com `status` igual a `processed`, junto de `requestId`, `data` e `processedAt` (Figura 5) | ✅ |
| Comparei o Request ID exibido na página com os itens da tabela | O prefixo do `requestId` de um dos itens coincide com o Request ID mostrado após o envio, ligando o navegador ao registro gravado (Figuras 3 e 5) | ✅ |

---

## 🔍 Validação

| Status | Item Testado | Resultado Observado |
|---|---|---|
| ✅ | Estado das 4 instâncias EC2 | Todas em execução, `t2.micro`, com 2/2 verificações de status aprovadas (Figura 1) |
| ✅ | Distribuição multi-AZ | Frontend e backend com uma instância em `us-west-1a` e outra em `us-west-1c` (Figura 1) |
| ✅ | Saúde do grupo de destino | 2 destinos íntegros e 0 não íntegros, ambos Healthy (Figura 2) |
| ✅ | Acesso à aplicação pelo ALB | Página carregada e envio confirmado com mensagem de sucesso e Request ID (Figura 3) |
| ✅ | Comportamento da fila SQS | Métricas de idade da mensagem e de consumo coerentes com mensagens processadas pelo backend (Figura 4) |
| ✅ | Persistência no DynamoDB | 5 itens retornados, todos com `status` igual a `processed` (Figura 5) |
| ✅ | Fluxo ponta a ponta | Request ID da página corresponde ao prefixo de um dos itens gravados na tabela (Figuras 3 e 5) |
| ✅ | Isolamento de rede das instâncias | Instâncias em sub-redes privadas, sem atribuição automática de IP público, conforme as instruções do roteiro |

---

## 💡 Principais Aprendizados

- 🔗 **Desacoplamento com mensageria:** Aprendi na prática que colocar o SQS entre frontend e backend permite que cada camada falhe ou escale de forma independente, evitando o efeito dominó.
- 🌍 **Resiliência multi-AZ:** Compreendi a importância de distribuir instâncias em Zonas de Disponibilidade diferentes e de deixar o load balancer cuidar do roteamento e da verificação de integridade.
- 🔒 **Menor exposição possível:** Analisei o impacto de manter as instâncias em sub-redes privadas, sem IP público, e deixar somente o ALB acessível pela internet.
- 🛡️ **Encadeamento de security groups:** Vi como liberar o tráfego das EC2 usando o security group do ALB como origem, em vez de abrir para a internet.
- 🔐 **IAM Roles em vez de chaves:** Entendi que a role anexada à instância fornece credenciais temporárias e dispensa guardar Access Key e Secret Key dentro das máquinas.
- 🗄️ **Modelagem simples no DynamoDB:** Percebi que, para este caso, bastou uma chave de partição única (`requestId`) para guardar cada requisição de forma independente.
- 🧠 **Relevância para a prova:** Os conceitos de arquitetura multi-AZ, desacoplamento com SQS, Application Load Balancer com grupos de destino, sub-redes públicas e privadas, security groups encadeados e IAM Roles para EC2 aparecem com frequência nas questões do SAA-C03, especialmente nos cenários sobre alta disponibilidade, resiliência e segurança.

---

## ☁️ Serviços Abordados

<p>
  <img src="https://img.shields.io/badge/Compute-Amazon%20EC2-FF9900?style=flat-square&logo=amazonec2&logoColor=white" alt="Amazon EC2" />
  <img src="https://img.shields.io/badge/Networking-Elastic%20Load%20Balancing-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Elastic Load Balancing" />
  <img src="https://img.shields.io/badge/Networking-Amazon%20VPC-8C4FFF?style=flat-square&logo=amazonaws&logoColor=white" alt="Amazon VPC" />
  <img src="https://img.shields.io/badge/Messaging-Amazon%20SQS-E7157B?style=flat-square&logo=amazonsqs&logoColor=white" alt="Amazon SQS" />
  <img src="https://img.shields.io/badge/Database-Amazon%20DynamoDB-3B48CC?style=flat-square&logo=amazondynamodb&logoColor=white" alt="Amazon DynamoDB" />
  <img src="https://img.shields.io/badge/Security-AWS%20IAM-DD344C?style=flat-square&logo=amazonaws&logoColor=white" alt="AWS IAM" />
</p>

| Serviço | Papel no Laboratório |
|---|---|
| Amazon EC2 | Hospedou as quatro instâncias, duas executando a aplicação web (frontend) e duas executando o worker (backend) |
| Elastic Load Balancing (ALB e grupo de destino) | Recebeu o tráfego da internet e o distribuiu entre os frontends saudáveis nas duas AZs |
| Amazon VPC | Forneceu a rede pré-existente, com sub-redes públicas e privadas, Internet Gateway e NAT Gateway, onde implantei os recursos |
| Amazon SQS | Serviu de ponte assíncrona entre frontend e backend, desacoplando as camadas |
| Amazon DynamoDB | Guardou de forma persistente as requisições processadas pelo backend |
| AWS IAM | Forneceu a role que deu às instâncias permissão para usar o SQS e o DynamoDB sem chaves de acesso |

---

## 👤 Autor

**Lucas Barretto**

<p>
  <a href="https://www.linkedin.com/in/lucaspimentabarretto"><img src="https://img.shields.io/badge/LinkedIn-Lucas%20Barretto-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
  <a href="https://github.com/lbarretto"><img src="https://img.shields.io/badge/GitHub-lbarretto-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>
</p>

---

<p align="center">Laboratório realizado como parte do programa Escola da Nuvem, Turma C10 OUT – DPCN 19 🚀</p>

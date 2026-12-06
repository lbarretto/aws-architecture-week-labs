<h1 align="center">🏗️ Fase 02 – Plataforma Web Escalável e Segura</h1>

<div align="center"><img src="docs/images/cover_pt2.png" alt="Capa da Fase 02 – Plataforma Web Escalável e Segura" width="1000" /></div>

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

Este projeto nasceu de um desafio proposto pela Escola da Nuvem durante a Semana de Arquitetura e faz parte da minha preparação para a certificação **AWS Certified Solutions Architect – Associate**. Ele é a continuação direta da Fase 01 e conta uma história de evolução: sair de uma aplicação que funciona para uma plataforma que se sustenta com menos esforço manual.

**De onde parti (Fase 01):** montei uma aplicação web de 3 camadas com uma tabela no DynamoDB, uma fila no Amazon SQS separando o frontend do backend, grupos de segurança, uma role do IAM e quatro instâncias EC2 (duas por camada) em sub-redes privadas de duas Zonas de Disponibilidade, publicadas por meio de um Application Load Balancer. Ela já entregava o essencial e, ao revisá-la, enxerguei três pontos de evolução: a URL da fila e o nome da tabela estavam escritos dentro do código, qualquer mudança de recurso exigia ajustar manualmente cada instância e uma instância que ficasse indisponível não se recuperava sozinha.

**Para onde fui (Fase 02):** centralizei as configurações no Parameter Store, ajustei a role do IAM para ler esses parâmetros e permitir acesso remoto pelo Session Manager (sem abrir SSH), atualizei o código do frontend e do backend, substituí as instâncias fixas por Launch Templates e Auto Scaling Groups, coloquei o CloudFront na frente do load balancer e adicionei uma Dead-Letter Queue à fila principal. Este projeto foi desenvolvido usando a região `us-west-1` (Norte da Califórnia).

Este é o segundo de uma série de três projetos, em que cada fase complementa a anterior, e a Fase 03 dá continuidade a essa evolução.

> 💬 *Aprendi na prática que uma arquitetura madura não é a que nunca falha, e sim a que permite mudar a configuração, se recuperar de falhas e acompanhar a demanda sem depender de trabalho manual.*

---

## 🎯 Objetivos

Organizei os objetivos na ordem em que a história se desenrola: primeiro tirar a configuração do código e proteger o acesso, depois dar elasticidade e capacidade de recuperação à aplicação e, por fim, melhorar a entrega aos usuários e o tratamento de falhas.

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

Continuei no papel de responsável pelas decisões de arquitetura em nuvem da empresa. A aplicação da Fase 01 estava no ar e cumprindo o seu papel. A ideia desta segunda fase é ampliar o escopo do projeto, adicionando novas ferramentas da AWS (Parameter Store, Session Manager, Launch Templates, Auto Scaling, CloudFront e Dead-Letter Queue) a fim de deixar a plataforma mais segura, escalável e fácil de manter: tirar as configurações fixas do código, permitir que a infraestrutura se recupere e acompanhe a demanda e melhorar a forma como os usuários chegam à aplicação. Em vez de refazer o que já funcionava, evoluí a arquitetura existente.

A tabela abaixo resume como ficou o ambiente ao final desta fase.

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

A Fase 01 entregou uma aplicação que funciona. A Fase 02 a transforma em uma aplicação que a empresa consegue manter, escalar e proteger com menos esforço. Para a empresa, isso significa menos intervenção manual quando algo muda ou falha, custo mais alinhado à demanda real e uma porta de entrada mais segura para os usuários. Aqui olho essas melhorias pela lente do negócio; na seção de Arquitetura, volto a elas pela lente técnica do AWS Well-Architected Framework.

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

Colocar as duas versões lado a lado conta bem a história desta fase: o fluxo principal continua o mesmo, e o que muda são as camadas que acrescentei ao redor dele.

### Arquitetura da Fase 01

<div align="center"><img src="../aws-resilient-web-platform-part-01/docs/images/proj1_EN.drawio.png" alt="Diagrama da arquitetura desenvolvida na Fase 01 da plataforma web resiliente de 3 camadas" width="1000" /></div>

*Figura: Diagrama da arquitetura desenvolvida na Fase 01 da plataforma web resiliente de 3 camadas.*

**Revisão da proposta:** a Fase 01 propunha hospedar uma aplicação web de 3 camadas (frontend, backend e banco de dados) de forma escalável, resiliente e segura, aplicando boas práticas de banco de dados, mensageria e computação. Para isso, dividi a aplicação em camadas independentes, liguei frontend e backend por uma fila em vez de uma chamada direta e deixei apenas o load balancer exposto à internet. É um desenho comum em aplicações legadas, em processamentos que levam vários minutos e em casos que exigem mais controle e customização por parte da empresa.

As decisões que sustentam essa proposta:

- 🔗 **Desacoplamento:** a fila SQS separa frontend e backend, então um atraso ou uma falha em uma camada não derruba a outra.
- 🌍 **Resiliência:** instâncias distribuídas em duas Zonas de Disponibilidade mantêm a aplicação no ar se uma delas ficar indisponível.
- 🔒 **Segurança:** instâncias em sub-redes privadas, com apenas o load balancer exposto e permissões dadas por uma role do IAM, sem chaves guardadas nas máquinas.
- 🗄️ **Persistência:** o DynamoDB guarda os registros processados de forma durável.

**Como funciona o fluxo:**

1. O usuário acessa a aplicação pelo **Application Load Balancer**, o único componente exposto à internet.
2. O ALB distribui as requisições entre as instâncias EC2 de **frontend**, que ficam em sub-redes privadas de duas Zonas de Disponibilidade.
3. Quando o usuário envia um dado, o frontend não chama o backend diretamente: ele publica uma mensagem na fila **SQS** (*Send Message* no diagrama).
4. As instâncias EC2 de **backend**, também privadas e em Zonas de Disponibilidade diferentes, consultam a fila (*Receives Message*), processam cada mensagem e a retiram da fila.
5. O backend grava o resultado no **DynamoDB**.
6. Os **NAT Gateways**, nas sub-redes públicas e ligados ao **Internet Gateway**, dão às instâncias privadas uma saída para a internet sem permitir conexões de entrada.

**Onde a evolução começa:** essa base funcionava e é a partir dela que enxergo as oportunidades da Fase 02: tirar as configurações fixas do código, deixar a infraestrutura se recuperar e acompanhar a demanda e melhorar a forma como os usuários chegam à aplicação.

### Arquitetura da Fase 02 (Nova Versão)

<div align="center"><img src="docs/images/proj2_EN.drawio.png" alt="Diagrama da arquitetura desenvolvida na Fase 02, com CloudFront, Application Load Balancer, Auto Scaling Groups de frontend e backend, SQS com Dead-Letter Queue, DynamoDB, Session Manager e Parameter Store" width="1000" /></div>

*Figura: Diagrama da nova versão da arquitetura, desenvolvida na Fase 02 da plataforma web.*

**A ideia por trás:** manter o fluxo principal da Fase 01 intacto e acrescentar camadas ao redor dele, cada uma respondendo a um dos pontos de evolução identificados.

**O que acrescentei em relação à Fase 01:**

| Novo componente | Onde aparece no diagrama | O que ele acrescenta |
|---|---|---|
| **CloudFront** | À esquerda do ALB, entre os usuários e o load balancer | Nova porta de entrada, com HTTPS entre o usuário e o CloudFront |
| **Launch Templates e Auto Scaling Groups** | Caixas laranja tracejadas ao redor do frontend e do backend | Instâncias padronizadas, substituição automática e escala por CPU entre 1 e 2 instâncias por camada |
| **Dead-Letter Queue** | Acima da fila SQS | Destino das mensagens que falham após 3 recebimentos, com retenção de 14 dias |
| **Parameter Store** | Parte de baixo do diagrama | Região, URL da fila e nome da tabela guardados fora do código |
| **Session Manager** | Parte de baixo do diagrama | Acesso às instâncias sem SSH, autenticado por IAM |

**Como o fluxo funciona agora** (as novidades estão em negrito):

1. O usuário acessa a aplicação pelo **CloudFront**, que encaminha as requisições ao Application Load Balancer. A seta de duas pontas no diagrama representa a ida do pedido e a volta da resposta.
2. O ALB distribui o tráfego entre as instâncias de frontend, agora gerenciadas por um **Auto Scaling Group** que atravessa as duas Zonas de Disponibilidade.
3. O frontend publica a mensagem na fila SQS, como na Fase 01.
4. As instâncias de backend, também em um **Auto Scaling Group**, consultam a fila, processam as mensagens e gravam o resultado no DynamoDB.
5. Se uma mensagem falha repetidamente (após 3 recebimentos), a SQS a envia para a **Dead-Letter Queue** em vez de deixá-la voltando à fila principal.
6. As aplicações leem a região, a URL da fila e o nome da tabela no **Parameter Store**, e o **Session Manager** permite administrar as instâncias sem abrir SSH.

O que não mudou: a fila SQS, o DynamoDB, as sub-redes públicas e privadas, os NAT Gateways e o Internet Gateway continuam como na Fase 01.

**Benefícios esperados pelos pilares do AWS Well-Architected Framework:**

| Pilar | O que acrescentei | Benefício esperado em relação à Fase 01 |
|---|---|---|
| 🛠️ Excelência Operacional | Parameter Store, Launch Templates e Session Manager | Configuração alterada em um só lugar, instâncias sempre criadas do mesmo jeito e administração sem SSH, com menos trabalho manual e menos chance de erro humano |
| 🔒 Segurança | Session Manager e CloudFront com HTTPS | Administração sem porta 22 aberta nem chaves, com acesso controlado por IAM, e conexão cifrada entre o usuário e o CloudFront |
| 🛡️ Confiabilidade | Auto Scaling Groups em duas Zonas de Disponibilidade e Dead-Letter Queue | Instâncias com problema são substituídas automaticamente e as mensagens que falham ficam guardadas em vez de se perderem |
| ⚡ Eficiência de Performance | CloudFront e escala automática por CPU | Conteúdo entregue por pontos de presença mais próximos do usuário e capacidade que acompanha o uso de CPU |
| 💰 Otimização de Custos | Escala automática entre 1 e 2 instâncias por camada | Em vez de duas instâncias fixas por camada, a base passa a ser uma instância, com a segunda entrando só quando a carga pede |
| 🌱 Sustentabilidade | Escala automática | Menos recursos ociosos quando a demanda cai, uma contribuição indireta desta fase |

Esses benefícios são esperados e decorrem das decisões de arquitetura. A leitura pela ótica do negócio está em [💼 Impacto para o Negócio](#-impacto-para-o-negócio).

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

Organizei os resultados na ordem em que a fase aconteceu: primeiro a configuração saiu do código (Figuras 1 e 2), depois confirmei que o fluxo continuava funcionando (Figuras 3 e 4), em seguida deixei as camadas elásticas e capazes de se recuperar (Figuras 5 e 6) e, por fim, coloquei o CloudFront na entrada (Figura 7). Os arquivos de código e a tabela de testes completam o registro.

### 📸 Figura 1 – Parâmetros criados no Parameter Store

Tudo começa pela configuração. Nesta etapa, abri o Parameter Store e filtrei a listagem pelo meu nome para conferir os três parâmetros que criei. Todos são do tipo String, no nível Padrão, e seguem o caminho `/projeto/lucasbarretto/`: `dynamodb/table-name`, `region` e `sqs/queue-url`. A listagem mostra só os nomes e as datas de modificação, então os valores, que incluem a URL da fila, não aparecem.

<div align="center"><img src="docs/images/parameters.png" alt="Parameter Store com três parâmetros do tipo String sob o caminho /projeto/lucasbarretto" width="800" /></div>

*Figura 1: Parameter Store, aba Meus parâmetros, filtrada por "lucasbarretto", listando os parâmetros /projeto/lucasbarretto/dynamodb/table-name, /projeto/lucasbarretto/region e /projeto/lucasbarretto/sqs/queue-url, todos do nível Padrão, tipo String e tipo de dados text, modificados em 04/12/2026 (GMT).*

### 📸 Figura 2 – Aplicação web com o código atualizado

Com os parâmetros no lugar, a pergunta seguinte era se a aplicação os usava. Com o frontend rodando o código atualizado, que busca a região e a URL da fila no Parameter Store, enviei uma requisição pelo formulário. A página respondeu com a mensagem verde de sucesso e o texto mudou em relação à Fase 01: em vez de "Request ID", agora aparece apenas "ID" seguido do identificador, que é o formato do código novo. Isso indica que a versão atualizada do frontend subiu e conseguiu ler os parâmetros.

<div align="center"><img src="docs/images/frontend-test.png" alt="Página Frontend Web Application com mensagem verde de sucesso exibindo o ID da requisição no novo formato" width="800" /></div>

*Figura 2: Página "Frontend Web Application" exibindo a mensagem de sucesso no novo formato, "Request submitted successfully! ID:" seguido do identificador da requisição.*

### 📸 Figura 3 – Registros processados na tabela do DynamoDB

O fluxo precisava chegar até o banco, então conferi a tabela `tabela-registros-lucasbarretto` com a opção de explorar itens. A varredura retornou 6 itens, todos com `status` igual a `processed`. Cinco deles são os registros da Fase 01 e o sexto, com o texto "Say My Name" e `processedAt` em 04/12/2026 (UTC), é posterior aos demais, o que mostra que o backend continua gravando novos registros.

<div align="center"><img src="docs/images/dynamodb.png" alt="Tabela tabela-registros-lucasbarretto no DynamoDB com 6 itens processados" width="800" /></div>

*Figura 3: Explorador de itens do DynamoDB para a tabela tabela-registros-lucasbarretto, com varredura concluída e 6 itens retornados, exibindo as colunas requestId, data, processedAt e status com valor "processed".*

### 📸 Figura 4 – Monitoramento da fila SQS

A fila conta a outra metade do caminho. Na aba de monitoramento da fila principal, os gráficos mostram uma mensagem enviada, uma recebida e uma excluída no período, enquanto a idade da mensagem mais antiga e as métricas de mensagens atrasadas, não visíveis e visíveis ficaram em zero. Ou seja, o backend consumiu a mensagem logo depois de ela chegar, sem formar fila de espera. O tamanho da mensagem enviada aparece como 125 bytes, e a métrica de recebimentos vazios oscila pouco, o que é coerente com os workers do backend consultando a fila continuamente.

<div align="center"><img src="docs/images/sqs.png" alt="Gráficos de monitoramento da fila SQS com mensagens enviadas, recebidas e excluídas" width="800" /></div>

*Figura 4: Monitoramento da fila SQS, janela de 3 horas em UTC, com os gráficos de idade da mensagem mais antiga, mensagens atrasadas, não visíveis e visíveis, recebimentos vazios, mensagens excluídas, recebidas, enviadas e tamanho da mensagem enviada.*

### 📸 Figura 5 – Auto Scaling Group do frontend

Com o fluxo validado, passei para a elasticidade. Nesta etapa, abri o Auto Scaling Group `asg-frontend-lucasbarretto` e conferi a visão geral: capacidade desejada 1, limites de escala de 1 a 2 e status "Na capacidade desejada". O modelo de execução é o `Frontend-lucasbarretto` (versão Default, `t2.micro`) e o grupo cobre duas sub-redes, uma em `us-west-1a` e outra em `us-west-1c`, com distribuição em melhor esforço equilibrado. O ARN do grupo e o campo Proprietário aparecem tarjados.

<div align="center"><img src="docs/images/asg-frontend-lucasbarretto.png" alt="Detalhes do Auto Scaling Group asg-frontend-lucasbarretto com capacidade desejada 1 e limites de 1 a 2" width="800" /></div>

*Figura 5: Detalhes do Auto Scaling Group asg-frontend-lucasbarretto, com capacidade desejada 1, limites de ajuste de escala de 1 a 2, status "Na capacidade desejada", modelo de execução Frontend-lucasbarretto, tipo de instância t2.micro e duas sub-redes nas zonas us-west-1c e us-west-1a. ARN e Proprietário tarjados.*

### 📸 Figura 6 – Auto Scaling Group do backend

Fiz a mesma conferência no Auto Scaling Group `asg-backend-lucasbarretto`. Ele também aparece com capacidade desejada 1, limites de 1 a 2 e status "Na capacidade desejada", usando o modelo de execução `Backend-lucasbarretto` (versão Default, `t2.micro`) e duas sub-redes em `us-west-1a` e `us-west-1c`. O ARN do grupo e o campo Proprietário aparecem tarjados.

<div align="center"><img src="docs/images/asg-backend-lucasbarretto.png" alt="Detalhes do Auto Scaling Group asg-backend-lucasbarretto com capacidade desejada 1 e limites de 1 a 2" width="800" /></div>

*Figura 6: Detalhes do Auto Scaling Group asg-backend-lucasbarretto, com capacidade desejada 1, limites de ajuste de escala de 1 a 2, status "Na capacidade desejada", modelo de execução Backend-lucasbarretto, tipo de instância t2.micro e duas sub-redes nas zonas us-west-1c e us-west-1a. ARN e Proprietário tarjados.*

### 📸 Figura 7 – Distribuição do CloudFront

Por fim, a porta de entrada. Aqui validei a distribuição `CloudFront-lucasbarretto`. A tela geral mostra o plano Pay-as-you-go, a descrição "Single website or app", a classe de preço que usa todas as edge locations e o suporte às versões HTTP/2, HTTP/1.1 e HTTP/1.0, com os logs desativados. O nome de domínio da distribuição aparece na parte superior e o ARN está tarjado. A origem no Application Load Balancer vem das opções que escolhi na criação e não aparece nesta tela.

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

Para fechar a história, estas são as evidências de que as novas camadas funcionam e de que o fluxo da Fase 01 continua intacto.

| Status | Item Testado | Resultado Observado |
|---|---|---|
| ✅ | Parâmetros no Parameter Store | Três parâmetros String no nível Padrão sob `/projeto/lucasbarretto/` (Figura 1) |
| ✅ | Aplicação com o código atualizado | Página respondendo com a mensagem de sucesso no formato novo, "ID:" (Figura 2) |
| ✅ | Persistência no DynamoDB | 6 itens retornados, todos com `status` igual a `processed`, incluindo um registro novo além dos 5 da Fase 01 (Figura 3) |
| ✅ | Consumo da fila SQS | Mensagem enviada, recebida e excluída, sem mensagens aguardando (Figura 4) |
| ✅ | Auto Scaling Group do frontend | Capacidade desejada 1, limites de 1 a 2, status "Na capacidade desejada" e duas sub-redes (Figura 5) |
| ✅ | Auto Scaling Group do backend | Capacidade desejada 1, limites de 1 a 2, status "Na capacidade desejada" e duas sub-redes (Figura 6) |
| ✅ | Distribuição do CloudFront | Distribuição `CloudFront-lucasbarretto` criada, no plano Pay-as-you-go (Figura 7) |

Em conjunto, as evidências mostram que acrescentei as novas camadas sem quebrar o que já funcionava: a aplicação segue recebendo requisições, a fila segue desacoplando frontend e backend e o banco segue recebendo os registros.

---

## 💡 Principais Aprendizados

Se a Fase 01 me ensinou a construir uma aplicação resiliente, a Fase 02 me ensinou a mantê-la com menos esforço manual. Estes são os principais aprendizados:

- 🧰 **Configuração fora do código:** Aprendi na prática que o Parameter Store permite guardar região, URL da fila e nome da tabela em um só lugar, o que evita editar o código de cada instância a cada mudança.
- 🔑 **SecureString para o que é sensível:** Compreendi que o tipo String atende bem quando os valores não são segredos, e que dados sensíveis, como senhas, devem usar SecureString com criptografia do KMS.
- 💻 **Acesso sem SSH:** Vi como o Session Manager abre um terminal na instância com autenticação por IAM, sem porta 22, sem par de chaves e sem IP público.
- 📐 **Launch Templates:** Entendi que o modelo de execução guarda a configuração da instância e garante que cada nova máquina nasça igual às demais.
- 📈 **Auto Scaling e recuperação:** Analisei como o Auto Scaling Group mantém a capacidade desejada, substitui instâncias com problema e ajusta o número de instâncias com base em uma meta de uso de CPU.
- 🌐 **CloudFront à frente do ALB:** Percebi que o CloudFront entrega o conteúdo a partir de pontos de presença próximos do usuário, com HTTPS na ponta do usuário e HTTP até o load balancer.
- 📮 **Dead-Letter Queue:** Compreendi que a DLQ guarda as mensagens que o backend não conseguiu processar depois de um número máximo de recebimentos, preservando-as para análise em vez de perdê-las.
- 🧠 **Relevância para a prova:** Os conceitos de Auto Scaling com Launch Templates e políticas de escala, CloudFront como camada de distribuição, SQS com Dead-Letter Queue e visibility timeout, Systems Manager (Parameter Store e Session Manager) e permissões por IAM Roles aparecem com frequência nas questões do SAA-C03, especialmente nos cenários sobre alta disponibilidade, escalabilidade, desacoplamento e segurança.

Com a configuração fora do código, a infraestrutura capaz de se recuperar e uma entrada mais próxima do usuário, a plataforma está pronta para a próxima etapa da série.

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
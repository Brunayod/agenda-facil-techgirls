# Agenda Fácil — 1º Hackathon Tech Girls (Saúde Pública)

> Agendamento de consultas, exames e vacinas do SUS que ajuda o cidadão a **não faltar** e a **escolher a UBS mais conveniente**, considerando distância e lotação estimada.

🔗 **Demo ao vivo:** https://brunaferreira1797008721784.1650157.meusitehostgator.com.br
💻 **Código:** https://github.com/Brunayod/agenda-facil-techgirls

> ⚠️ **Aviso:** todos os dados são **100% fictícios** e o aplicativo tem caráter demonstrativo. Ele **não substitui a avaliação ou a orientação de um profissional de saúde.**

---

## 🎯 O problema

Na atenção básica, o **absenteísmo** (faltar a consultas e exames agendados) desperdiça vagas que outras pessoas poderiam usar e aumenta as filas. Além disso, o cidadão costuma escolher a UBS só pela proximidade, sem saber se ela está cheia naquele horário, o que concentra gente em algumas unidades enquanto outras ficam ociosas.

## 💡 A solução

O **Agenda Fácil** ataca os dois pontos:

1. **Ranking inteligente de UBS** — uma função serverless na AWS combina a **distância** (fórmula de Haversine) com a **lotação estimada por horário** e sugere as unidades mais convenientes.
2. **Cartão de resumo pré-consulta** — logo após agendar, o paciente vê data, horário, unidade e um **checklist do que levar** (documento com foto e Cartão SUS), para reduzir esquecimentos e faltas.
3. **Modo SUS Inclusivo** — botões A− / A+ aumentam a fonte em todo o app, pensando em idosos e pessoas com baixa visão.
4. **Privacidade (LGPD) em primeiro lugar** — banner fixo em todas as telas informando que os dados são fictícios e que o app não substitui um profissional de saúde.

## 📸 Telas

<!-- Adicione prints em docs/ e referencie aqui, por exemplo:
![Login](docs/login.png)
![Ranking de UBS](docs/ranking.png)
![Resumo pré-consulta](docs/resumo.png)
-->

## 🧪 Como testar (1 minuto)

1. Abra a [demo](https://brunaferreira1797008721784.1650157.meusitehostgator.com.br).
2. Toque em **Acesso Rápido (Demo Banca)** — não precisa criar conta.
3. Vá em **Novo agendamento**, escolha tipo, serviço e uma unidade (veja a lotação estimada).
4. Escolha data e horário e confirme.
5. Será exibido **Agendamento confirmado!** com o protocolo e o **resumo pré-consulta** com o checklist.
6. Teste também o botão **A+** no topo (Modo SUS Inclusivo), a aba **Rede** e o cancelamento/reagendamento.

> Recuperação de senha de demonstração: o código aceito é sempre `123456`.

## 🏗️ Arquitetura

```mermaid
flowchart LR
    U[Usuário] --> F[Flutter Web<br/>build estático na HostGator]
    F -->|GET lat, lon| L[AWS Lambda Python<br/>Function URL]
    L -->|ranking: distância + lotação| F
    F -. se a Lambda falhar .-> D[Fallback local<br/>distâncias de exemplo]
    F --> M[(Dados fictícios<br/>em memória)]
```

| Camada | Tecnologia |
|---|---|
| Frontend | Flutter Web (Dart) |
| Backend | AWS Lambda (Python 3.12) via Function URL |
| Hospedagem | HostGator (arquivos estáticos em `public_html`) |
| Dados | 100% fictícios, em memória (sem banco externo) |

### Como funciona o ranking

A Lambda (`backend/lambda_function.py`) recebe a localização e calcula, para cada UBS:

- **Distância** pela fórmula de Haversine;
- **Lotação estimada** por uma curva horária (picos pela manhã e à tarde), ajustada por unidade;
- **Score** = 60% distância + 40% lotação (menor é melhor).

A localização do usuário na demonstração é **fictícia** (centro de São Paulo).

### Resiliência

Se a chamada à Lambda falhar (timeout, indisponibilidade da API ou do AWS Learner Lab), o app **continua funcionando** com as distâncias de exemplo, sem travar o fluxo de agendamento.

## ⚙️ Como rodar o projeto

**Pré-requisitos:** Flutter 3.19+ (Dart 3.3+) e um navegador.

```bash
flutter pub get
flutter run -d chrome --dart-define=API_UBS_URL=<URL-da-Function-URL>
```

A variável `API_UBS_URL` é opcional: sem ela, o app roda normalmente com as distâncias de exemplo.

**Build de produção** (versão publicada na HostGator):

```bash
flutter build web --release --dart-define=API_UBS_URL=<URL-da-Function-URL>
```

O conteúdo de `build/web` é publicado em `public_html`.

**Backend:** `backend/lambda_function.py` (Python 3.12), exposto por uma Lambda Function URL (método `GET`, com CORS liberado para o domínio da aplicação). Parâmetros: `lat`, `lon` e `limite`.

## 🔒 Privacidade, LGPD e aviso médico

- Unidades, endereços, telefones, profissionais, pacientes e protocolos são **fictícios**, criados só para demonstração. Os bairros de São Paulo servem apenas de inspiração.
- Nenhum nome, CPF ou dado de saúde real é coletado ou armazenado; os dados ficam apenas na memória do navegador e somem ao recarregar.
- **Este aplicativo não substitui a avaliação ou a orientação de um profissional de saúde.**

## 🚧 Limitações e próximos passos

- Dados em memória (recarregar a página reinicia a demo); próximo passo: persistência segura.
- Lotação **estimada** por curva horária; próximo passo: alimentar com dados reais de atendimento da rede.
- Localização fictícia; próximo passo: geolocalização real com consentimento.
- Integração real com sistemas do SUS (e-SUS, Cartão SUS digital) e lembretes por SMS/WhatsApp.

## 👩‍💻 Origem do projeto e autoria

O Agenda Fácil nasceu como Trabalho de Conclusão de Curso (TCC) de Ciência da Computação na UniBTA, desenvolvido em **grupo de 4 integrantes** (por isso o histórico inicial de commits inclui contribuições dos demais, como a Letícia, na concepção e na base do aplicativo).

Para o **1º Hackathon Tech Girls**, o projeto foi evoluído de forma **independente por Bruna Ferreira Botelho**, com este escopo:

- Backend serverless em **AWS Lambda (Python)** com ranking de UBS por distância e lotação;
- **Cartão de resumo pré-consulta** com checklist de documentos;
- **Banner fixo de aviso LGPD** e **Modo SUS Inclusivo** (fonte ajustável);
- Remoção da dependência de banco externo, com **dados fictícios em memória** para qualquer pessoa testar sem criar conta;
- **Fallback automático** e build otimizado com **deploy em produção na HostGator**.

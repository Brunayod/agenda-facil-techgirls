# Agenda Fácil — 1º Hackathon Tech Girls

Aplicação web desenvolvida em **Flutter Web** com backend serverless em **AWS Lambda (Python)** para facilitar o agendamento e a visualização de unidades básicas de saúde (UBSs), reduzindo filas e melhorando a experiência de acesso à saúde pública.

🔗 **Demo ao vivo (produção):** [https://brunaferreira1797008721784.1650157.meusitehostgator.com.br](https://brunaferreira1797008721784.1650157.meusitehostgator.com.br)

---

## ⚠️ Transparência e Origem do Projeto

Este repositório tem como base o projeto **Agenda Fácil**, desenvolvido originalmente como Trabalho de Conclusão de Curso (TCC) de Ciência da Computação na UniBTA, em **grupo de 4 integrantes** (por isso, o histórico inicial de commits inclui contribuições dos demais integrantes do grupo, como a Letícia, na concepção e na base do aplicativo).

Para o **1º Hackathon Tech Girls (Saúde Pública)**, o projeto foi evoluído e refatorado de forma independente por **Bruna Ferreira Botelho** com foco em arquitetura em nuvem, resiliência e deploy em produção:
- Criação de backend serverless em **AWS Lambda (Python)** via Function URL.
- Implementação de ranking de unidades por proximidade geográfica (**fórmula de Haversine**) e estimativa de **curva horária de lotação**.
- Desenvolvimento de **fallback local automático** para garantir alta disponibilidade e funcionamento contínuo mesmo em caso de indisponibilidade da API/AWS Learner Lab.
- Build web otimizado e **deploy em produção na HostGator**.
- Adequação às regras de privacidade (**LGPD**) com uso exclusivo de **dados fictícios** e aviso de isenção de responsabilidade médica.

---

## 🛠️ Arquitetura e Tecnologias

- **Frontend:** Flutter Web (Dart)
- **Backend:** AWS Lambda (Python 3.x) exposta via Lambda Function URL
- **Resiliência:** Fallback local automático no cliente caso a chamada à Lambda falhe
- **Hospedagem:** HostGator (arquivos estáticos em `public_html`)

---

## 🔒 Privacidade, LGPD e Aviso Médico

- Todos os dados de unidades, endereços, horários e protocolos exibidos na aplicação são **100% fictícios**, criados exclusivamente para fins de demonstração.
- **Aviso importante:** Este aplicativo tem caráter exclusivamente demonstrativo/organizacional e **não substitui a orientação de um profissional de saúde**.

---

## 🚀 Como testar a aplicação

1. Acesse o link de produção: [Agenda Fácil](https://brunaferreira1797008721784.1650157.meusitehostgator.com.br).
2. Vá em **Acesso Rápido → Novo agendamento**.
3. Selecione uma unidade fictícia, escolha data/horário e confirme o agendamento.
4. Será exibida a tela **Agendamento confirmado!** com o número de protocolo e o resumo de pré-consulta.

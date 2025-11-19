# Lead Scraper - Documentação

## Visão Geral

O **Lead Scraper** é uma aplicação Ruby on Rails projetada para automatizar a prospecção de clientes (leads) através de scraping de dados de empresas na internet. O sistema foca em extrair informações do Google Maps para encontrar empresas, seus contatos (incluindo números de WhatsApp), e permite filtrar os resultados por área de atuação e região geográfica.

Este projeto foi desenvolvido para otimizar o processo de geração de leads B2B, fornecendo uma base de dados qualificada para equipes de vendas e marketing.

## Funcionalidades Principais

- **Scraping Automatizado**: Executa buscas no Google Maps para extrair dados de empresas.
- **Extração de Contatos**: Captura nomes, endereços, telefones, websites e e-mails.
- **Identificação de WhatsApp**: Valida e identifica números de telefone que possuem WhatsApp.
- **Filtros Avançados**: Permite filtrar empresas por nome, categoria, cidade e estado.
- **Buscas em Background**: Todas as operações de scraping são executadas em background para não travar a interface.
- **Exportação de Dados**: Exporta a lista de leads para CSV, facilitando a integração com outras ferramentas.
- **Interface Web Intuitiva**: Gerencia buscas e visualiza resultados de forma simples e organizada.

## Arquitetura do Sistema

O sistema foi construído com uma arquitetura robusta e escalável, utilizando as seguintes tecnologias:

| Componente      | Tecnologia        | Descrição                                        |
|-----------------|-------------------|--------------------------------------------------|
| **Backend**       | Ruby on Rails 7.x | Framework principal da aplicação.                |
| **Banco de Dados**| PostgreSQL        | Armazenamento de dados relacionais.              |
| **Jobs**          | Sidekiq           | Processamento de tarefas em background.          |
| **Cache/Queue**   | Redis             | Fila para Sidekiq e cache da aplicação.          |
| **Frontend**      | Hotwire, Tailwind | Interface reativa e estilizada.                  |
| **Scraping**      | Selenium, Nokogiri| Automação de navegador e parsing de HTML.        |

### Estrutura de Dados

- **Companies**: Armazena os dados de cada empresa encontrada.
- **Phones**: Guarda os números de telefone associados a cada empresa.
- **Searches**: Mantém o histórico e o status de cada busca realizada.
- **Categories**: Gerencia as categorias de negócio.
- **ScrapingLogs**: Registra logs detalhados de cada operação de scraping.

## Como Usar a Aplicação

### 1. Iniciando uma Nova Busca

- Acesse a página inicial ("Minhas Buscas") e clique em **"Nova Busca"**.
- Preencha o formulário com:
  - **O que você está procurando?**: O tipo de negócio (ex: "restaurantes", "academias").
  - **Localização**: A cidade e estado (ex: "São Paulo, SP").
  - **Categoria (opcional)**: Uma categoria mais específica para refinar a busca.
- Clique em **"Iniciar Busca"**. A busca será enfileirada e processada em background.

### 2. Acompanhando os Resultados

- Na página "Minhas Buscas", você pode ver o status de cada busca (pendente, processando, concluída, falha).
- Ao clicar em **"Ver Resultados"**, você será direcionado para a página de detalhes da busca, onde as empresas encontradas serão listadas.

### 3. Filtrando e Exportando Empresas

- Na página "Empresas Encontradas", utilize os filtros para refinar a lista por nome, cidade, categoria ou se possui WhatsApp.
- Clique em **"Exportar CSV"** para baixar a lista de contatos filtrada.

### 4. Detalhes da Empresa

- Clique em **"Detalhes"** em qualquer empresa para ver todas as informações coletadas, incluindo todos os telefones e um link direto para o WhatsApp, se disponível.

## Instalação e Configuração

### Pré-requisitos

- Ruby 3.2.2
- Rails 7.x
- PostgreSQL
- Redis
- Node.js e Yarn

### Passos de Instalação

1. **Clone o repositório:**
   ```bash
   git clone <URL_DO_REPOSITORIO>
   cd lead_scraper
   ```

2. **Instale as dependências:**
   ```bash
   bundle install
   ```

3. **Configure o banco de dados:**
   - Certifique-se de que o PostgreSQL está rodando.
   - Edite `config/database.yml` com suas credenciais.
   - Crie e migre o banco de dados:
     ```bash
     bin/rails db:create
     bin/rails db:migrate
     ```

4. **Inicie os serviços:**
   - Em um terminal, inicie o servidor Rails:
     ```bash
     bin/dev
     ```
   - Em outro terminal, inicie o Sidekiq para processar os jobs:
     ```bash
     bundle exec sidekiq
     ```

5. **Acesse a aplicação:**
   - Abra seu navegador e acesse `http://localhost:3000`.

## Considerações Importantes

- **Legalidade e Ética**: O web scraping deve ser feito de forma responsável. Respeite os Termos de Serviço das plataformas e a LGPD. Não utilize os dados para spam.
- **Performance**: O scraping com Selenium pode ser lento. Para uso em larga escala, considere integrar com uma API de scraping paga como Outscraper ou ScraperAPI.
- **Validação de WhatsApp**: A validação de números de WhatsApp neste projeto é baseada em heurísticas (números móveis brasileiros). Uma validação 100% precisa requer APIs específicas que podem ter custo ou violar os termos do WhatsApp.

## Próximos Passos e Melhorias

- [ ] Implementar autenticação de usuários (Devise).
- [ ] Criar um sistema de créditos para limitar o número de buscas por usuário.
- [ ] Agendar buscas recorrentes.
- [ ] Melhorar a extração de dados de sites de empresas.
- [ ] Integrar com CRMs populares (Salesforce, HubSpot).
- [ ] Adicionar um dashboard com estatísticas e gráficos.

---
*Documentação gerada por Manus AI em 15 de Novembro de 2025.*

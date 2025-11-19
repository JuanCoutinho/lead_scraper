# Guia de Início Rápido - Lead Scraper

## 🚀 Como Começar a Usar

Este guia vai ajudá-lo a colocar o Lead Scraper em funcionamento rapidamente.

## Pré-requisitos Instalados

O projeto já está configurado com:
- ✅ Ruby 3.2.2
- ✅ Rails 8.1.1
- ✅ PostgreSQL
- ✅ Todas as gems necessárias

## Passos para Iniciar

### 1. Instalar ChromeDriver (necessário para scraping)

```bash
# Instalar Google Chrome
wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo dpkg -i google-chrome-stable_current_amd64.deb
sudo apt-get install -f -y

# Instalar ChromeDriver
wget https://chromedriver.storage.googleapis.com/114.0.5735.90/chromedriver_linux64.zip
unzip chromedriver_linux64.zip
sudo mv chromedriver /usr/local/bin/
sudo chmod +x /usr/local/bin/chromedriver
```

### 2. Instalar e Configurar Redis (para Sidekiq)

```bash
sudo apt-get install -y redis-server
sudo service redis-server start
```

### 3. Iniciar a Aplicação

Abra **dois terminais** separados:

**Terminal 1 - Servidor Rails:**
```bash
cd /home/ubuntu/lead_scraper
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init -)"
bin/dev
```

**Terminal 2 - Sidekiq (processamento de jobs):**
```bash
cd /home/ubuntu/lead_scraper
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init -)"
bundle exec sidekiq
```

### 4. Acessar a Aplicação

Abra seu navegador e acesse:
```
http://localhost:3000
```

## 📝 Primeiro Uso

### Criando sua Primeira Busca

1. Na página inicial, clique em **"Nova Busca"**
2. Preencha o formulário:
   - **O que você está procurando?**: `restaurantes`
   - **Localização**: `São Paulo, SP`
   - **Categoria (opcional)**: `Alimentação`
3. Clique em **"Iniciar Busca"**
4. Aguarde alguns minutos enquanto o sistema faz o scraping
5. Veja os resultados com empresas e seus contatos de WhatsApp!

## 🔧 Comandos Úteis

### Verificar Status do Banco de Dados
```bash
cd /home/ubuntu/lead_scraper
bin/rails db:migrate:status
```

### Abrir Console do Rails
```bash
bin/rails console
```

### Ver Logs em Tempo Real
```bash
tail -f log/development.log
```

### Resetar Banco de Dados (CUIDADO: apaga todos os dados)
```bash
bin/rails db:reset
```

## 🐛 Solução de Problemas

### Erro de Conexão com PostgreSQL
```bash
sudo service postgresql start
```

### Erro de Conexão com Redis
```bash
sudo service redis-server start
```

### Sidekiq não está processando jobs
- Certifique-se de que o Redis está rodando
- Verifique se o Sidekiq está iniciado no Terminal 2

### Selenium não consegue abrir o navegador
- Verifique se o Chrome e ChromeDriver estão instalados
- Execute: `google-chrome --version` e `chromedriver --version`

## 📊 Estrutura de Arquivos Importantes

```
lead_scraper/
├── app/
│   ├── models/              # Modelos (Company, Phone, Search, etc.)
│   ├── controllers/         # Controladores (Searches, Companies)
│   ├── services/            # Serviços de scraping
│   ├── jobs/                # Jobs do Sidekiq
│   └── views/               # Views HTML
├── config/
│   ├── routes.rb            # Rotas da aplicação
│   └── database.yml         # Configuração do banco
├── db/
│   ├── migrate/             # Migrations do banco
│   └── schema.rb            # Schema atual
└── README.md                # Documentação completa
```

## 💡 Dicas

- **Comece com buscas pequenas**: Teste com uma cidade pequena primeiro
- **Monitore os logs**: Use `tail -f log/development.log` para ver o que está acontecendo
- **Seja paciente**: O scraping pode levar alguns minutos dependendo da quantidade de resultados
- **Respeite os limites**: Não faça muitas buscas simultâneas para evitar bloqueios do Google

## 🎯 Próximos Passos

Depois de testar o sistema básico, você pode:

1. Personalizar os filtros de busca
2. Exportar os dados para CSV
3. Integrar com seu CRM
4. Melhorar o scraper para extrair mais informações
5. Adicionar autenticação de usuários

---

**Precisa de ajuda?** Consulte o README.md para documentação completa.

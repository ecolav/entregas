# 🚀 Instruções de Deploy - Ecolav 360

## 📋 Visão Geral

Este documento contém as instruções completas para fazer deploy do sistema Ecolav 360 no servidor de produção.

**Servidor:** `root@162.240.227.159`  
**Domínio:** https://rouparia.textilecolav.com  
**Diretório:** `/home/rouparia/public_html/`

---

## 🎯 Opção 1: Deploy Completo Automático (RECOMENDADO)

Use o script `deploy.sh` para fazer deploy completo do frontend e backend:

```bash
./deploy.sh
```

**O que o script faz:**
1. ✅ Faz upload do frontend (project/dist)
2. ✅ Faz upload do backend (código e configurações)
3. ✅ Instala dependências no servidor
4. ✅ Gera Prisma Client
5. ✅ Reinicia PM2
6. ✅ Recarrega Nginx

**Tempo estimado:** 2-3 minutos

---

## 🔄 Opção 2: Apenas Reiniciar Serviços

Se você só quer reiniciar PM2 e Nginx (sem fazer deploy):

```bash
./restart-services.sh
```

**Tempo estimado:** 10-20 segundos

---

## 🛠️ Opção 3: Deploy Manual Passo a Passo

### 1️⃣ Build Local

**Frontend:**
```bash
cd project
npm install
npm run build
```

**Backend:**
```bash
cd backend
npm install
npm run build
```

### 2️⃣ Upload dos Arquivos

**Frontend:**
```bash
rsync -avz --progress \
  --exclude 'node_modules' \
  --exclude '.git' \
  --delete \
  project/dist/ \
  root@162.240.227.159:/home/rouparia/public_html/project/dist/
```

**Backend:**
```bash
rsync -avz --progress \
  --exclude 'node_modules' \
  --exclude '.git' \
  --exclude 'uploads' \
  --exclude 'dev.db' \
  --delete \
  backend/ \
  root@162.240.227.159:/home/rouparia/public_html/backend/
```

### 3️⃣ Conectar ao Servidor

```bash
ssh root@162.240.227.159
```

### 4️⃣ Instalar Dependências

```bash
cd /home/rouparia/public_html/backend
npm install --production
```

### 5️⃣ Gerar Prisma Client

```bash
cd /home/rouparia/public_html/backend
npx prisma generate
```

### 6️⃣ Reiniciar PM2

```bash
# Reiniciar aplicação existente
pm2 restart ecolav-backend

# OU iniciar pela primeira vez
pm2 start /home/rouparia/public_html/backend/dist/index.js --name ecolav-backend

# Salvar configuração
pm2 save
```

### 7️⃣ Recarregar Nginx

```bash
systemctl reload nginx
```

### 8️⃣ Verificar Status

```bash
pm2 status
systemctl status nginx
```

---

## 🔍 Comandos Úteis

### Verificar Logs do PM2

```bash
ssh root@162.240.227.159 "pm2 logs ecolav-backend --lines 50"
```

### Verificar Logs do Nginx

```bash
ssh root@162.240.227.159 "tail -f /var/log/nginx/error.log"
```

### Verificar Status dos Serviços

```bash
ssh root@162.240.227.159 "pm2 status && systemctl status nginx"
```

### Acessar Banco de Dados

```bash
ssh root@162.240.227.159
cd /home/rouparia/public_html/backend
npx prisma studio
```

### Ver Variáveis de Ambiente

```bash
ssh root@162.240.227.159 "cat /home/rouparia/public_html/backend/.env"
```

---

## 🚨 Troubleshooting

### Problema: PM2 não está rodando

**Solução:**
```bash
ssh root@162.240.227.159
pm2 start /home/rouparia/public_html/backend/dist/index.js --name ecolav-backend
pm2 save
pm2 startup
```

### Problema: Erro no Prisma

**Solução:**
```bash
ssh root@162.240.227.159
cd /home/rouparia/public_html/backend
npx prisma generate
npx prisma migrate deploy
pm2 restart ecolav-backend
```

### Problema: Nginx retorna 502 Bad Gateway

**Solução:**
```bash
# Verificar se o backend está rodando
ssh root@162.240.227.159 "pm2 status"

# Verificar se a porta 4000 está escutando
ssh root@162.240.227.159 "netstat -tlnp | grep 4000"

# Reiniciar tudo
ssh root@162.240.227.159 "pm2 restart ecolav-backend && systemctl reload nginx"
```

### Problema: Frontend não atualiza

**Solução:**
```bash
# Limpar cache do navegador
# Ctrl + Shift + R (ou Cmd + Shift + R no Mac)

# OU fazer hard refresh no deploy
./deploy.sh
```

---

## 📁 Estrutura de Diretórios no Servidor

```
/home/rouparia/public_html/
├── backend/
│   ├── dist/              # Código compilado
│   │   ├── index.js       # Arquivo principal
│   │   ├── init.js
│   │   └── dump.js
│   ├── prisma/
│   │   └── schema.prisma
│   ├── uploads/           # Fotos enviadas (NÃO deletar no deploy)
│   ├── node_modules/
│   ├── package.json
│   └── .env              # Variáveis de ambiente
│
└── project/
    └── dist/             # Frontend buildado
        ├── index.html
        └── assets/
            ├── index-*.js
            └── index-*.css
```

---

## ⚙️ Configuração do PM2

### Ver configuração atual

```bash
ssh root@162.240.227.159 "pm2 describe ecolav-backend"
```

### Configurar PM2 para iniciar no boot

```bash
ssh root@162.240.227.159
pm2 startup
pm2 save
```

### Limpar logs antigos

```bash
ssh root@162.240.227.159 "pm2 flush"
```

---

## 🔐 Segurança

### Backup antes do Deploy

```bash
ssh root@162.240.227.159
cd /home/rouparia/public_html/backend
node dist/dump.js

# Backup do banco
mysqldump -u usuario -p ecolav360 > backup_$(date +%Y%m%d).sql
```

### Variáveis de Ambiente Sensíveis

**Nunca commitar no Git:**
- DATABASE_URL
- JWT_SECRET
- VAPID_PUBLIC_KEY
- VAPID_PRIVATE_KEY

---

## 📊 Monitoramento

### Verificar uso de recursos

```bash
ssh root@162.240.227.159 "pm2 monit"
```

### Verificar conexões ativas

```bash
ssh root@162.240.227.159 "netstat -an | grep :4000 | wc -l"
```

### Verificar espaço em disco

```bash
ssh root@162.240.227.159 "df -h"
```

---

## 📞 Suporte

**Email:** ti@textilecolav.com.br  
**Website:** https://rouparia.textilecolav.com

---

**Última atualização:** 2025-11-10

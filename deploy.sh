#!/bin/bash

# Script de Deploy Automático - Ecolav 360
# Faz deploy do frontend e backend para o servidor de produção

set -e  # Para no primeiro erro

echo "🚀 Iniciando deploy do Ecolav 360..."

SERVER="root@162.240.227.159"
REMOTE_PATH="/home/rouparia/public_html"

# Cores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}📦 Passo 1/6: Fazendo upload do frontend...${NC}"
rsync -avz --progress \
  --exclude 'node_modules' \
  --exclude '.git' \
  --delete \
  project/dist/ \
  $SERVER:$REMOTE_PATH/project/dist/

echo -e "${GREEN}✓ Frontend enviado com sucesso!${NC}"

echo -e "${BLUE}📦 Passo 2/6: Fazendo upload do backend...${NC}"
rsync -avz --progress \
  --exclude 'node_modules' \
  --exclude '.git' \
  --exclude 'uploads' \
  --exclude 'dev.db' \
  --delete \
  backend/ \
  $SERVER:$REMOTE_PATH/backend/

echo -e "${GREEN}✓ Backend enviado com sucesso!${NC}"

echo -e "${BLUE}🔧 Passo 3/6: Instalando dependências do backend no servidor...${NC}"
ssh $SERVER "cd $REMOTE_PATH/backend && npm install --production"

echo -e "${BLUE}🔧 Passo 4/6: Gerando Prisma Client no servidor...${NC}"
ssh $SERVER "cd $REMOTE_PATH/backend && npx prisma generate"

echo -e "${BLUE}🔄 Passo 5/6: Reiniciando PM2...${NC}"
ssh $SERVER "pm2 restart ecolav-backend || pm2 start $REMOTE_PATH/backend/dist/index.js --name ecolav-backend"
ssh $SERVER "pm2 save"

echo -e "${GREEN}✓ PM2 reiniciado com sucesso!${NC}"

echo -e "${BLUE}🔄 Passo 6/6: Recarregando Nginx...${NC}"
ssh $SERVER "systemctl reload nginx"

echo -e "${GREEN}✓ Nginx recarregado com sucesso!${NC}"

echo ""
echo -e "${GREEN}🎉 Deploy concluído com sucesso!${NC}"
echo -e "${BLUE}🌐 Aplicação disponível em: https://rouparia.textilecolav.com${NC}"
echo ""
echo "📊 Status dos serviços:"
ssh $SERVER "pm2 status"

echo ""
echo -e "${GREEN}✅ Tudo pronto!${NC}"

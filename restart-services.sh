#!/bin/bash

# Script para reiniciar apenas os serviços (sem deploy)
# Útil quando precisa apenas reiniciar PM2 e Nginx

set -e

SERVER="root@162.240.227.159"
REMOTE_PATH="/home/rouparia/public_html"

# Cores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "🔄 Reiniciando serviços do Ecolav 360..."

echo -e "${BLUE}🔄 Passo 1/2: Reiniciando PM2...${NC}"
ssh $SERVER "pm2 restart ecolav-backend || pm2 start $REMOTE_PATH/backend/dist/index.js --name ecolav-backend"
ssh $SERVER "pm2 save"

echo -e "${GREEN}✓ PM2 reiniciado com sucesso!${NC}"

echo -e "${BLUE}🔄 Passo 2/2: Recarregando Nginx...${NC}"
ssh $SERVER "systemctl reload nginx"

echo -e "${GREEN}✓ Nginx recarregado com sucesso!${NC}"

echo ""
echo -e "${GREEN}🎉 Serviços reiniciados!${NC}"
echo ""
echo "📊 Status dos serviços:"
ssh $SERVER "pm2 status"

echo ""
echo -e "${GREEN}✅ Tudo pronto!${NC}"

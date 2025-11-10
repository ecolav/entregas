# 🚀 Comandos para Deploy Manual - Ecolav 360

## ✅ Builds já estão prontos!

- ✅ Frontend buildado em: `/workspace/project/dist/`
- ✅ Backend buildado em: `/workspace/backend/dist/`

---

## 📤 Passo 1: Upload do Frontend

✅ **Arquivo já compactado:** `/workspace/project/frontend.tar.gz`

```bash
scp /workspace/project/frontend.tar.gz root@162.240.227.159:/tmp/
```

```bash
ssh root@162.240.227.159
cd /home/rouparia/public_html/project/dist
rm -rf *
tar -xzf /tmp/frontend.tar.gz
rm /tmp/frontend.tar.gz
exit
```

---

## 📤 Passo 2: Upload do Backend

✅ **Arquivo já compactado:** `/workspace/backend.tar.gz`

```bash
scp /workspace/backend.tar.gz root@162.240.227.159:/tmp/
```

```bash
ssh root@162.240.227.159
cd /home/rouparia/public_html/backend
tar -xzf /tmp/backend.tar.gz
rm /tmp/backend.tar.gz
exit
```

---

## 🔧 Passo 3: Instalar Dependências e Gerar Prisma

```bash
ssh root@162.240.227.159
```

```bash
cd /home/rouparia/public_html/backend
npm install --production
npx prisma generate
```

---

## 🔄 Passo 4: Reiniciar PM2

```bash
pm2 restart ecolav-backend
pm2 save
```

---

## 🔄 Passo 5: Recarregar Nginx

```bash
systemctl reload nginx
```

---

## ✅ Passo 6: Verificar Status

```bash
pm2 status
pm2 logs ecolav-backend --lines 20
```

```bash
curl -I https://rouparia.textilecolav.com
```

---

## 🎉 Pronto!

Aplicação disponível em: **https://rouparia.textilecolav.com**

---

## 🆘 Se der erro no PM2

Se o PM2 não encontrar a aplicação:

```bash
pm2 delete ecolav-backend
pm2 start /home/rouparia/public_html/backend/dist/index.js --name ecolav-backend
pm2 save
pm2 startup
```

---

## 📊 Logs úteis

```bash
# Logs do PM2
pm2 logs ecolav-backend

# Logs do Nginx
tail -f /var/log/nginx/error.log

# Status de todos os serviços
pm2 status && systemctl status nginx
```

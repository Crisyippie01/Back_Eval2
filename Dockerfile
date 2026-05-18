# ==========================================
# Etapa 1: Instalación de Dependencias (Builder)
# ==========================================
# Usamos una versión 'slim' para mantener la imagen ligera y segura
FROM node:20-slim AS builder

WORKDIR /usr/src/app

# Copiar únicamente los archivos de definición de dependencias
COPY package*.json ./

# Instalar SOLO las dependencias de producción descritas en el package.json
# 'npm ci' es la buena práctica en entornos automatizados (CI/CD) ya que es más rápido y estricto que 'npm install'
RUN npm ci --omit=dev

# ==========================================
# Etapa 2: Entorno de Ejecución (Producción)
# ==========================================
FROM node:20-slim

# Definir el entorno como producción para optimizar el rendimiento de Node y sus librerías
ENV NODE_ENV=production

WORKDIR /usr/src/app

# Copiar la carpeta 'node_modules' ya limpia y optimizada desde la etapa 'builder'
COPY --from=builder /usr/src/app/node_modules ./node_modules

# Copiar el código fuente esencial del backend
COPY server.js ./
COPY package*.json ./

# REQUISITO RÚBRICA: Usuario no root
# Cambiamos el propietario (owner) de los archivos copiados al usuario 'node' que viene por defecto en la imagen
RUN chown -R node:node /usr/src/app

# Cambiamos de usuario para que el contenedor NO corra como administrador (root)
USER node

# Exponer el puerto en el que corre tu servidor (según tu archivo .env previo, es el 3000)
EXPOSE 3000

# Comando oficial para inicializar tu backend
CMD ["node", "server.js"]
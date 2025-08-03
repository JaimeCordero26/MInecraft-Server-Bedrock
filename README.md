\# 🎮 Servidor Minecraft Bedrock en Azure

\*\*Universidad Técnica Nacional - Computación en la Nube II Cuatrimestre 2025\*\*



\## 📋 Descripción del Proyecto

Implementación completa de un servidor Minecraft Bedrock Edition en Microsoft Azure con arquitectura Zero-Trust, pruebas de carga automatizadas y documentación técnica profesional.



\## 🏗️ Arquitectura Técnica

\- \*\*☁️ Plataforma:\*\* Microsoft Azure VM Standard B2s (2 vCPUs, 4GB RAM)

\- \*\*🐧 Sistema Operativo:\*\* Ubuntu Server 22.04 LTS

\- \*\*🎮 Minecraft:\*\* Bedrock Edition v1.21.95.1

\- \*\*🛡️ Seguridad:\*\* Arquitectura Zero-Trust completa

\- \*\*🌍 Región:\*\* East US (Zona 3)

\- \*\*🌐 IP Pública:\*\* 20.119.75.106



\## 📊 Resultados de Pruebas de Carga

\- ✅ \*\*351 requests\*\* procesados exitosamente

\- ✅ \*\*Latencia ultra-baja:\*\* 1.0-1.8ms promedio

\- ✅ \*\*Escalabilidad probada:\*\* 3-15 usuarios concurrentes

\- ✅ \*\*100% disponibilidad\*\* durante todas las pruebas

\- ✅ \*\*Throughput máximo:\*\* 3.67 req/s



\## 🛡️ Seguridad Zero-Trust Implementada

\- \*\*🔍 Verificación Explícita:\*\* NSG + UFW + Allowlist

\- \*\*🔐 Menor Privilegio:\*\* Deny-by-default + permisos restrictivos

\- \*\*🚨 Asumir Brecha:\*\* Monitoreo 24/7 + backups automáticos



\## 📁 Estructura del Proyecto

minecraft-bedrock-azure/

├── 📄 README.md                    # Este archivo

├── 📁 docs/                        # Documentación completa

│   ├── 📋 security\_logbook.md      # Bitácora de seguridad

│   └── 📊 load\_testing\_report.md   # Reporte de pruebas de carga

├── 📁 scripts/                     # Scripts de automatización

│   ├── 🚀 minecraft\_provisioning.sh # Script de despliegue completo

│   └── 📈 monitoring\_scripts.sh    # Scripts de monitoreo

├── 📁 results/                     # Resultados y métricas

│   ├── 📊 consolidated\_results.csv # Datos de pruebas de carga

│   └── 📈 performance\_metrics.csv  # Métricas del sistema

├── 📁 diagrams/                    # Arquitectura visual

│   └── 🏗️ zero\_trust\_architecture.svg # Diagrama Zero-Trust

└── 📁 config/                      # Configuraciones

├── ⚙️ server.properties        # Config del servidor

├── 👥 allowlist.json           # Lista de usuarios permitidos

└── 🔒 ufw\_rules.conf           # Reglas de firewall





\## 🚀 Guía de Deployment



\### Prerequisitos

\- Suscripción Azure activa

\- Cliente SSH (PuTTY o terminal)

\- Minecraft Education Edition



\### Instalación Rápida

```bash

\# 1. Clonar repositorio

git clone https://github.com/TU\_USUARIO/minecraft-bedrock-azure.git

cd minecraft-bedrock-azure



\# 2. Ejecutar script de aprovisionamiento

chmod +x scripts/minecraft\_provisioning.sh

./scripts/minecraft\_provisioning.sh



\# 3. Conectar al servidor

ssh azureuser@20.119.75.106





\# Verificar estado del servidor

sudo systemctl status bedrock-lab



\# Ver logs en tiempo real

tail -f logs/bedrock-lab.\*.log



\# Verificar conexiones

netstat -an | grep :19132



Gestión del Servidor

\# Iniciar servidor

cd /home/azureuser/minecraftbe/bedrock-lab

./start.sh



\# Conectar a consola

screen -r bedrock-lab



\# Detener servidor

./stop.sh



\# Reiniciar servidor

./restart.sh





Monitoreo y Logs

\# Monitoreo del sistema

htop



\# Logs del servidor

tail -f logs/bedrock-lab.$(date +%Y.%m.%d)\*.log



\# Verificar backups

ls -la backups/



\# Estado de seguridad

sudo ufw status verbose








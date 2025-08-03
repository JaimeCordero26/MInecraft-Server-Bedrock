#!/bin/bash

# =============================================================================
# Minecraft Bedrock Server - Script de Aprovisionamiento Completo
# Universidad Técnica Nacional - Computación en la Nube
# Proyecto: Servidor Linux para Minecraft Education
# =============================================================================

# Configuración de variables
SERVER_LABEL="bedrock-lab"
SERVER_PORT_IPV4="19132"
SERVER_PORT_IPV6="19133"
MINECRAFT_USER="azureuser"
MINECRAFT_DIR="/home/$MINECRAFT_USER/minecraftbe/$SERVER_LABEL"
BACKUP_DIR="$MINECRAFT_DIR/backups"
LOG_FILE="/var/log/minecraft-setup.log"

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función de logging
log() {
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[ERROR $(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

warning() {
    echo -e "${YELLOW}[WARNING $(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

info() {
    echo -e "${BLUE}[INFO $(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

# Verificar si se ejecuta como root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        error "Este script no debe ejecutarse como root. Usa sudo cuando sea necesario."
        exit 1
    fi
}

# Verificar conectividad de red
check_network() {
    log "Verificando conectividad de red..."
    if ! ping -c 1 google.com &> /dev/null; then
        error "No hay conectividad a internet. Verifica tu conexión de red."
        exit 1
    fi
    log "Conectividad de red confirmada ✓"
}

# Actualizar sistema
update_system() {
    log "Actualizando sistema..."
    sudo apt update && sudo apt upgrade -y
    sudo apt install -y curl wget unzip screen htop net-tools pigz
    log "Sistema actualizado ✓"
}

# Configurar firewall UFW (Zero-Trust)
configure_firewall() {
    log "Configurando firewall UFW (principios Zero-Trust)..."
    
    # Habilitar UFW si no está activo
    sudo ufw --force enable
    
    # Política por defecto: denegar todo
    sudo ufw default deny incoming
    sudo ufw default allow outgoing
    
    # Permitir SSH (puerto 22)
    sudo ufw allow 22/tcp comment "SSH Access"
    
    # Permitir Minecraft Bedrock (puertos 19132 y 19133)
    sudo ufw allow $SERVER_PORT_IPV4/tcp comment "Minecraft Bedrock IPv4"
    sudo ufw allow $SERVER_PORT_IPV4/udp comment "Minecraft Bedrock IPv4"
    sudo ufw allow $SERVER_PORT_IPV6/tcp comment "Minecraft Bedrock IPv6"
    sudo ufw allow $SERVER_PORT_IPV6/udp comment "Minecraft Bedrock IPv6"
    
    # Mostrar estado del firewall
    sudo ufw status verbose
    
    log "Firewall UFW configurado con principios Zero-Trust ✓"
}

# Crear estructura de directorios
create_directories() {
    log "Creando estructura de directorios..."
    
    sudo mkdir -p "$MINECRAFT_DIR"
    sudo mkdir -p "$BACKUP_DIR"
    sudo mkdir -p "$MINECRAFT_DIR/logs"
    sudo mkdir -p "$MINECRAFT_DIR/worlds"
    
    # Cambiar ownership a usuario minecraft
    sudo chown -R $MINECRAFT_USER:$MINECRAFT_USER "/home/$MINECRAFT_USER/minecraftbe"
    
    log "Estructura de directorios creada ✓"
}

# Descargar e instalar Minecraft Bedrock Server
install_minecraft_server() {
    log "Descargando Minecraft Bedrock Server..."
    
    cd "$MINECRAFT_DIR"
    
    # Usar el script de TheRemote que funcionó
    curl https://raw.githubusercontent.com/TheRemote/MinecraftBedrockServer/master/SetupMinecraft.sh > setup_temp.sh
    
    # Ejecutar setup con respuestas automáticas
    echo -e "$SERVER_LABEL\ny\n$SERVER_PORT_IPV4\ny\n$SERVER_PORT_IPV6\ny\ny\ny" | bash setup_temp.sh
    
    # Limpiar archivo temporal
    rm -f setup_temp.sh
    
    log "Minecraft Bedrock Server instalado ✓"
}

# Configurar systemd service
configure_systemd_service() {
    log "Configurando servicio systemd..."
    
    sudo tee /etc/systemd/system/$SERVER_LABEL.service > /dev/null << EOF
[Unit]
Description=$SERVER_LABEL Minecraft Bedrock Server
After=network.target

[Service]
Type=forking
User=$MINECRAFT_USER
WorkingDirectory=$MINECRAFT_DIR
ExecStart=$MINECRAFT_DIR/start.sh
ExecStop=$MINECRAFT_DIR/stop.sh
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

    # Recargar systemd y habilitar servicio
    sudo systemctl daemon-reload
    sudo systemctl enable $SERVER_LABEL.service
    
    log "Servicio systemd configurado ✓"
}

# Configurar backups automáticos
configure_backups() {
    log "Configurando backups automáticos..."
    
    # Crear script de backup
    tee "$MINECRAFT_DIR/backup_script.sh" > /dev/null << 'EOF'
#!/bin/bash
BACKUP_DIR="/home/azureuser/minecraftbe/bedrock-lab/backups"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="minecraft_backup_$DATE.tar.gz"

# Crear backup del mundo
cd /home/azureuser/minecraftbe/bedrock-lab
tar -czf "$BACKUP_DIR/$BACKUP_NAME" worlds/ server.properties allowlist.json permissions.json

# Mantener solo los últimos 7 backups
cd "$BACKUP_DIR"
ls -t minecraft_backup_*.tar.gz | tail -n +8 | xargs -r rm

echo "[$(date)] Backup creado: $BACKUP_NAME"
EOF

    chmod +x "$MINECRAFT_DIR/backup_script.sh"
    
    # Agregar cron job para backup diario a las 4 AM
    (crontab -l 2>/dev/null || true; echo "0 4 * * * $MINECRAFT_DIR/backup_script.sh >> $MINECRAFT_DIR/logs/backup.log 2>&1") | crontab -
    
    log "Backups automáticos configurados (4 AM diario) ✓"
}

# Configurar monitoreo básico
configure_monitoring() {
    log "Configurando monitoreo básico..."
    
    # Script de monitoreo de recursos
    tee "$MINECRAFT_DIR/monitor.sh" > /dev/null << 'EOF'
#!/bin/bash
LOG_FILE="/home/azureuser/minecraftbe/bedrock-lab/logs/monitor.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Obtener métricas del sistema
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | awk -F'%' '{print $1}')
MEM_USAGE=$(free | grep Mem | awk '{printf "%.2f", $3/$2 * 100.0}')
DISK_USAGE=$(df -h / | awk 'NR==2{print $5}' | sed 's/%//')

# Verificar si el servidor está corriendo
if pgrep -f "bedrock_server" > /dev/null; then
    SERVER_STATUS="RUNNING"
    PLAYER_COUNT=$(netstat -an | grep :19132 | grep ESTABLISHED | wc -l)
else
    SERVER_STATUS="STOPPED"
    PLAYER_COUNT=0
fi

# Log métricas
echo "[$DATE] CPU: ${CPU_USAGE}% | MEM: ${MEM_USAGE}% | DISK: ${DISK_USAGE}% | SERVER: $SERVER_STATUS | PLAYERS: $PLAYER_COUNT" >> "$LOG_FILE"
EOF

    chmod +x "$MINECRAFT_DIR/monitor.sh"
    
    # Agregar cron job para monitoreo cada 5 minutos
    (crontab -l 2>/dev/null || true; echo "*/5 * * * * $MINECRAFT_DIR/monitor.sh") | crontab -
    
    log "Monitoreo básico configurado (cada 5 minutos) ✓"
}

# Configurar allowlist (whitelist) para seguridad
configure_allowlist() {
    log "Configurando allowlist para seguridad..."
    
    # Crear allowlist básica
    tee "$MINECRAFT_DIR/allowlist.json" > /dev/null << 'EOF'
[
    {
        "ignoresPlayerLimit": false,
        "name": "AdminPlayer",
        "xuid": "",
        "uuid": ""
    }
]
EOF

    # Configurar server.properties para usar allowlist
    sed -i 's/allow-list=false/allow-list=true/' "$MINECRAFT_DIR/server.properties"
    
    log "Allowlist configurada ✓"
}

# Función principal de instalación
main() {
    log "=== Iniciando instalación de Minecraft Bedrock Server ==="
    log "Proyecto: Universidad Técnica Nacional - Computación en la Nube"
    
    check_root
    check_network
    update_system
    configure_firewall
    create_directories
    install_minecraft_server
    configure_systemd_service
    configure_backups
    configure_monitoring
    configure_allowlist
    
    log "=== Instalación completada exitosamente ==="
    info "Comandos útiles:"
    info "- Iniciar servidor: sudo systemctl start $SERVER_LABEL"
    info "- Detener servidor: sudo systemctl stop $SERVER_LABEL"
    info "- Ver logs: journalctl -u $SERVER_LABEL -f"
    info "- Conectar a consola: screen -r $SERVER_LABEL"
    info "- Ver monitoreo: tail -f $MINECRAFT_DIR/logs/monitor.log"
    info "- IP del servidor: $(curl -s ifconfig.me)"
    info "- Puerto: $SERVER_PORT_IPV4"
    
    warning "Recuerda configurar el NSG de Azure para permitir el puerto $SERVER_PORT_IPV4"
    warning "Agrega jugadores a la allowlist editando: $MINECRAFT_DIR/allowlist.json"
}

# Ejecutar script principal
main "$@"
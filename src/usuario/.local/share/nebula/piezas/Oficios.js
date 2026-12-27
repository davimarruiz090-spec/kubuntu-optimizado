.pragma library
// Para qué sirve cada programa, en pocas palabras: [nombre (vacío = el suyo), descripción]
var O = {
    "com.anthropic.claude": ["", "Tu asistente con IA"], "apport-kde": ["Informar un fallo", "Avisar de un problema"], "calamares-launch-oem": ["Instalar (modo OEM)", "Para fabricantes"],
    "calamares": ["Instalar el sistema", "En el disco interno"], "kubuntu-calamares": ["Instalar Kubuntu", "En el disco interno"], "htop": ["", "Procesos (avanzado)"], "im-config": ["Método de entrada", "Para otros alfabetos"],
    "info": ["", "Manuales técnicos"], "kde_wacom_tabletfinder": ["Tabletas Wacom", "Para dibujar"], "libreoffice-calc": ["LibreOffice Calc", "Hojas de cálculo"], "libreoffice-draw": ["LibreOffice Draw", "Dibujos y diagramas"],
    "libreoffice-impress": ["", "Presentaciones"], "libreoffice-math": ["", "Fórmulas"], "libreoffice-startcenter": ["", "Programas de oficina"], "libreoffice-writer": ["", "Documentos de texto"],
    "org.kde.ark": ["", "Abrir y crear ZIP"], "org.kde.discover": ["", "Tienda de programas"], "org.kde.dolphin": ["", "Explorar tus archivos"], "org.kde.drkonqi.coredump.gui": ["Fallos de programas", "Revisión técnica"],
    "org.kde.elisa": ["", "Escuchar música"], "org.kde.gwenview": ["", "Ver tus fotos"], "org.kde.haruna": ["", "Ver vídeos"], "org.kde.kate": ["", "Notas y texto simple"], "org.kde.kcalc": ["", "Calculadora"],
    "org.kde.kcharselect": ["", "Símbolos y letras"], "org.kde.kdeconnect.app": ["", "Conectar el celular"], "org.kde.kdeconnect.sms": ["SMS del celular", "Mensajes de texto"], "org.kde.khelpcenter": ["", "Manuales y guías"],
    "org.kde.kinfocenter": ["", "Datos de tu equipo"], "org.kde.kmahjongg": ["", "Solitario de fichas"], "org.kde.kmenuedit": ["", "Ordenar el menú"], "org.kde.kmines": ["", "Buscaminas"], "org.kde.konsole": ["", "Terminal de órdenes"],
    "org.kde.kpat": ["", "Solitarios de cartas"], "org.kde.ksudoku": ["", "Juego de sudoku"], "org.kde.ksystemlog": ["", "Registros (avanzado)"], "org.kde.kwalletmanager": ["", "Contraseñas guardadas"], "org.kde.neochat": ["", "Chat de Matrix"],
    "org.kde.okular": ["", "Leer PDF y libros"], "org.kde.partitionmanager": ["Particiones", "Discos (con cuidado)"], "org.kde.plasma-systemmonitor": ["", "Qué consume el equipo"], "org.kde.plasma-welcome": ["", "Primeros pasos"],
    "org.kde.plasma.emojier": ["Emojis", "Copiar y pegar emojis"], "org.kde.qrca": ["", "Leer y crear QR"], "org.kde.skanpage": ["", "Escanear documentos"], "org.kde.spectacle": ["", "Capturar la pantalla"],
    "org.kfocus.web.howtos": ["Guías prácticas", "Web, en inglés"], "org.kubuntu.driver-manager": ["Controladores", "Drivers del equipo"], "org.kubuntu.manage-software": ["Gestionar programas", "Instalar y actualizar"],
    "org.kubuntu.restore-desktop-links": ["Restaurar accesos", "Iconos del escritorio"], "org.kubuntu.web.home": ["Web de Kubuntu", "Página oficial"], "org.remmina.remmina": ["", "Escritorio remoto"], "synaptic": ["Synaptic", "Paquetes (avanzado)"],
    "systemsettings": ["Ajustes del sistema", "Cambiarlo todo"], "usb-creator-kde": ["USB de arranque", "Grabar un instalador"], "vim": ["", "Editor de terminal"], "firefox_firefox": ["", "Navegar por internet"], "minecraft-launcher": ["Minecraft Java", "Launcher oficial"], "io.mrarm.mcpelauncher": ["Minecraft Bedrock", "Launcher no oficial"],
    "thunderbird_thunderbird": ["Thunderbird", "Tu correo"]
}
// t: "Nombre (descripción de fábrica)"
function de(id, t) {
    const m = /^(.*?) \((.*)\)$/.exec(t || ""), base = m ? [m[1], m[2]] : [t || "", ""]
    let k = String(id || "").toLowerCase().replace(/^applications:/, "").replace(/\.desktop$/, ""); if (k === "preferred://browser") k = "firefox_firefox"
    const o = O[k]; return o ? [o[0] || base[0], o[1]] : base
}

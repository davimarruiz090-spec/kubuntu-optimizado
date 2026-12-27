# Nébula para Kubuntu

Configuración completa de Kubuntu 26.04 pensada para equipos modestos: un escritorio propio, fácil de usar sin terminal, que le deja el procesador libre a los programas.

![Escritorio](docs/imagenes/escritorio.jpg)

## Qué incluye

| Parte | Qué hace |
|---|---|
| Escritorio | Barra superior, dock que se esconde, panel de ajustes rápidos, siete fondos animados y colores a juego |
| Vídeo | Firefox y las grabaciones de pantalla usan la gráfica en lugar del procesador |
| Memoria | Deja listas las apps habituales al iniciar sesión, y añade una reserva comprimida |
| Sonido | Audífonos Bluetooth sin cortes y con volumen que responde |
| Mantenimiento | Actualizaciones automáticas que no interrumpen juegos |

## Instalación

Con Kubuntu 26.04 instalado y la sesión de KDE abierta:

```bash
git clone https://github.com/davimarruiz090-spec/kubuntu-optimizado.git
cd kubuntu-optimizado
./instalar.sh --simular   # enseña lo que haría, sin cambiar nada
./instalar.sh
```

Después, cierra sesión y vuelve a entrar. Abre Firefox una vez y ejecuta `./instalar.sh --solo video`.

- `./instalar.sh --lista` explica cada parte; con `--solo` y `--sin` eliges cuáles.
- Hay tres partes opcionales: `usb`, `animacion` y `monitor-m73`.
- ¿Vas a pasar el sistema a otra memoria? Lee antes [docs/nueva-usb.md](docs/nueva-usb.md).

## Comprobar y deshacer

```bash
./pruebas/comprobar.sh --instalado
./desinstalar.sh          # enseña lo que quitaría
./desinstalar.sh --si     # lo quita y devuelve los archivos de antes
```

## Resultados

Medidos en una ThinkCentre M73 Tiny (i5-4570T, 8 GB) con el sistema en una memoria USB. En otro equipo serán distintos.

| Tarea | Antes | Después |
|---|---|---|
| Abrir Firefox la primera vez | 11,6 s | 2,8 s |
| Descifrar un vídeo 1080p | 31,7 % de un hilo | 3,4 % |
| Grabar la pantalla | 266 % de un núcleo | 14 % |

## Estructura

```
instalar.sh, desinstalar.sh   entrada principal
paquetes.txt                  paquetes de Ubuntu
conf/                         ajustes iniciales
lib/                          ayudas del instalador
src/usuario/                  lo que va a la carpeta personal
src/sistema/                  lo que va a / (pide contraseña)
pruebas/                      comprobaciones
herramientas/                 pantalla de ensayo aislada, para desarrollar
docs/                         arquitectura, problemas conocidos e informe
```

## Documentación

- [Arquitectura](docs/arquitectura.md)
- [Problemas conocidos](docs/problemas.md)
- [Pasar a otra memoria USB o a un SSD](docs/nueva-usb.md)
- [Informe completo, con medidas y fallos](docs/informe.pdf)
- [Cambios](CHANGELOG.md) · [Licencias](LICENCIAS.md)

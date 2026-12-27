# Arquitectura

- **`nebula/piezas`**: componentes QML compartidos (botones, tema, clima, estado). `Tema.qml` guarda los ajustes en `~/.config/nebula.conf`; los nuevos van siempre al final.
- **`plasmoids/org.nebula.*`**: inicio, escritorios, hora, anillos, estado (panel) y dock.
- **`wallpapers/org.nebula.fondo`**: fondos vivos. Se detienen con un juego o una ventana en grande.
- **`nebula/fondos/*.qsb`**: efectos de la gráfica. Las fuentes están en `nebula/arte/fondos/sombras`; se convierten con `arte/fondos/hornear.py`.
- **`nebula/bin`**: órdenes. `nebula-caparazon` monta las barras; `nebula-ambiente` aplica un fondo y sus colores; `nebula-reparto quitar` devuelve el trabajo al procesador.
- **`usr/local/lib/nebula/actualizar.py`**: motor de actualizaciones, movido por temporizadores de systemd.

## Reglas aprendidas
- Plasma guarda el QML cargado: los cambios se ven al volver a iniciar sesión.
- El fondo de barra de un tema propio debe llevar las piezas `mask-*` y `mask-south-*`; sin ellas la barra no recibe clics al crecer.
- En `Boton.qml`, el contenido va encima de la zona de clic.
- Un modelo de notificaciones creado al abrir el panel nace vacío: se usa el de la pieza de la hora.
- `precarga.lista` envejece con las actualizaciones. Se rehace con `herramientas/aprende.py`.

# Problemas conocidos

| Síntoma | Causa | Qué hacer |
|---|---|---|
| El escritorio nuevo sale a medias | Plasma sigue con la versión anterior | Cerrar sesión y volver a entrar |
| Al instalar sale `NoReply` | Plasma tardó en contestar en un equipo lento | Repetir `./instalar.sh --solo escritorio` |
| Con el sistema en USB, no despierta | Al suspenderse, la USB pierde la corriente | Instalar la parte `usb` |
| Las teclas de captura no cambian | Faltaba la sesión de KDE | `./instalar.sh --solo teclas` |
| El clima muestra otra ciudad | Viene con una ciudad por defecto | Abrir el panel, Clima, y tocar el nombre |

La parte `video` está pensada para gráficas Intel antiguas. En un equipo moderno conviene `--sin video`, porque ahí VP9 y AV1 ya van por la gráfica.

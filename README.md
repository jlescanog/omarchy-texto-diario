# Texto diario para Omarchy

Widget para la barra de Omarchy que muestra el texto diario de [wol.jw.org](https://wol.jw.org/es/wol/h/r4/lp-s).
Es un proyecto personal, no oficial.

- Clic en el libro: abre o cierra el texto de hoy.
- Botón `JW.ORG`: abre la app web, o enfoca su ventana si ya está abierta.

Solo usa internet la primera vez que se abre cada día. Necesita `curl` y, para el botón, un navegador basado en Chromium.

## Instalación

```bash
omarchy plugin add https://github.com/jlescanog/omarchy-texto-diario --enable
omarchy bar put jhair.texto-diario
```

Para moverlo de lugar: `omarchy bar move jhair.texto-diario --section right --index 0`

Para actualizarlo: `omarchy plugin update jhair.texto-diario`

Si los cambios no aparecen: `omarchy restart shell`

# Evolución de RoSCore hasta la versión 7, revisión 03

Para efectuar una suma mediante un programa se requiere un circuito que interprete la instrucción, seleccione los datos que se van a sumar y almacene el resultado. Estas funciones hacen parte del procesador. Al comparar dos versiones del mismo procesador se puede encontrar que, aunque ambas ejecutan la misma instrucción y obtienen el mismo resultado, la forma en que se distribuyen las operaciones entre los ciclos de reloj es diferente.

El desarrollo de RoSCore se inició en agosto de 2025. La primera descripción que se conserva, de febrero de 2026, corresponde al procesador básico de enteros de 32 bits de RISC-V. En el [ejemplo de esta primera versión](ejemplos/basic/README.md) se puede seguir la ejecución de una suma que se repite en un programa. En las versiones segmentadas se puede estudiar además qué ocurre cuando la siguiente instrucción se empieza a procesar antes de finalizar la suma.

En la tabla se indican las fechas de las copias conservadas y la referencia que se utilizó para comparar cada una de ellas. La columna de archivos RTL corresponde a las descripciones de los circuitos del núcleo. Algunas de las primeras copias son parciales. Las pruebas de la [versión configurable](README.md) corresponden a la revisión 03 de V7.

| Fecha de la copia | Etapa | Archivos RTL | Referencia anterior |
|---|---|---:|---|
| 2026-02-23 | [BasicRV32I](https://github.com/Rosnnel/RoSCore/tree/historia/basic) | 9 | — |
| 2026-04-10 | [MMIO RV32I](https://github.com/Rosnnel/RoSCore/tree/historia/mmio) | 9 | [basic](https://github.com/Rosnnel/RoSCore/tree/historia/basic) |
| 2026-04-29 | [RoSCore V1 · RoSoC V1](https://github.com/Rosnnel/RoSCore/tree/historia/v1) | 10 | [mmio](https://github.com/Rosnnel/RoSCore/tree/historia/mmio) |
| 2026-05-20 | [RoSCore V2 · RoSoC V2](https://github.com/Rosnnel/RoSCore/tree/historia/v2) | 9 | [v1](https://github.com/Rosnnel/RoSCore/tree/historia/v1) |
| 2026-06-04 | [RoSoC V3](https://github.com/Rosnnel/RoSCore/tree/historia/v3) | 10 | [v2](https://github.com/Rosnnel/RoSCore/tree/historia/v2) |
| 2026-08-06 | [RoSoC V1 DSP · RosV32I DSP](https://github.com/Rosnnel/RoSCore/tree/historia/v1-dsp) | 11 | [v1](https://github.com/Rosnnel/RoSCore/tree/historia/v1) |
| 2026-08-22 | [ROSSoC RV32I DSP](https://github.com/Rosnnel/RoSCore/tree/historia/dsp) | 11 | [v1-dsp](https://github.com/Rosnnel/RoSCore/tree/historia/v1-dsp) |
| 2026-08-29 | [RoSoC V4](https://github.com/Rosnnel/RoSCore/tree/historia/v4) | 11 | [dsp](https://github.com/Rosnnel/RoSCore/tree/historia/dsp) |
| 2026-09-11 | [RoSCore RV32I Pipelined](https://github.com/Rosnnel/RoSCore/tree/historia/pipe) | 10 | [v4](https://github.com/Rosnnel/RoSCore/tree/historia/v4) |
| 2026-09-12 | [RoSoC V5](https://github.com/Rosnnel/RoSCore/tree/historia/v5) | 10 | [pipe](https://github.com/Rosnnel/RoSCore/tree/historia/pipe) |
| 2026-09-24 | [RoSoC V6](https://github.com/Rosnnel/RoSCore/tree/historia/v6) | 10 | [v5](https://github.com/Rosnnel/RoSCore/tree/historia/v5) |
| 2026-09-26 | [V7 00 · RV32I escalar](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00) | 10 | [v6](https://github.com/Rosnnel/RoSCore/tree/historia/v6) |
| 2026-10-01 | [V7 00A · Doble emisión](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00A) | 12 | [v7-00](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00) |
| 2026-10-06 | [V7 00B · Cola de escrituras](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00B) | 12 | [v7-00A](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00A) |
| 2026-10-12 | [V7 00C · Forwarding corregido](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00C) | 12 | [v7-00B](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00B) |
| 2026-10-17 | [V7 01 · Primer RV32IM](https://github.com/Rosnnel/RoSCore/tree/historia/v7-01-inicial) | 15 | [v7-00C](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00C) |
| 2026-11-02 | [V7 01 · RV32IM consolidado](https://github.com/Rosnnel/RoSCore/tree/historia/v7-01) | 12 | [v7-01-inicial](https://github.com/Rosnnel/RoSCore/tree/historia/v7-01-inicial) |
| 2026-11-10 | [V7 02 · Zba](https://github.com/Rosnnel/RoSCore/tree/historia/v7-02) | 13 | [v7-01](https://github.com/Rosnnel/RoSCore/tree/historia/v7-01) |
| 2026-11-11 | [V7 · Base configurable](https://github.com/Rosnnel/RoSCore/tree/historia/v7-dse) | 13 | [v7-02](https://github.com/Rosnnel/RoSCore/tree/historia/v7-02) |
| 2026-11-11 | [V7 03 · Zbb](https://github.com/Rosnnel/RoSCore/tree/historia/v7-03) | 15 | [v7-dse](https://github.com/Rosnnel/RoSCore/tree/historia/v7-dse) |

## Lectura del historial

Al comparar las revisiones 00 y 00A de la versión 7 se puede estudiar el paso de una a dos vías de ejecución. En este caso cambia la cantidad de instrucciones que pueden iniciar su ejecución en un mismo ciclo. Al comparar la revisión 00C con la 01 se observa otro tipo de cambio. La incorporación de la unidad de multiplicación y división amplía el conjunto de operaciones que se pueden especificar en el programa.

Las versiones que aparecen en fechas consecutivas pueden corresponder a desarrollos diferentes. Por ejemplo, para la variante de procesamiento digital de señales (V1 DSP) se tomó como referencia V1. La última columna permite identificar estas relaciones aun cuando se hayan realizado otros cambios entre las dos fechas.

Para examinar las modificaciones en la unidad de multiplicación y división y posteriormente en las unidades de manipulación de bits se pueden comparar los archivos del procesador mediante los siguientes comandos.

```sh
git diff --stat historia/v7-00C historia/v7-01 -- rtl/Core
git diff --stat historia/v7-02 historia/v7-03 -- rtl/Core
git log --format="%as | %cs | %s" -- rtl
```

El último comando permite consultar las dos fechas asociadas a cada cambio. Los commits identificados con `[Archivo]` reconstruyen cambios de las fuentes conservadas. La fecha de autor indica la referencia del archivo o del paquete de la etapa y la fecha de integración identifica cuándo se incorporó a Git. Las referencias históricas y sus README se organizaron durante la importación. La documentación actual conserva su fecha de edición. Las revisiones intermedias incompletas se omitieron de la comparación.

Para comparar las fuentes en sistemas que distinguen las mayúsculas se unificó el nombre de la carpeta Core. Se actualizaron los avisos de licencia en esta edición y se conservaron las atribuciones. Las fechas de los archivos no permiten determinar cuántas sesiones de trabajo se realizaron ni la fecha exacta en que se escribió cada línea.

[Serie correspondiente de RoSoC](https://github.com/Rosnnel/RoSoC/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE)

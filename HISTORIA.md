# Evolución de RoSCore hasta la versión 7, revisión 03

[RoSCore V7.03](README.md) es un procesador RISC-V de 32 bits con cuatro etapas de segmentación y una o dos vías de ejecución. Las extensiones M, Zba y Zbb se pueden habilitar de manera independiente sobre RV32I. Los [dieciséis perfiles](configs/) permiten seleccionar el conjunto de instrucciones y el número de vías de ejecución.

En la revisión 7.03 se incorpora Zbb a las opciones de configuración del procesador. Para estudiar la incorporación de las instrucciones de cálculo de direcciones se puede consultar la revisión 7.02 y para las de multiplicación y división, la 7.01.

## Revisiones de la más reciente a la más antigua

Las fechas corresponden a las copias conservadas. La última columna indica la referencia que se utilizó para comparar cada etapa. Algunas de las primeras descripciones son parciales.

| Fecha de la copia | Etapa | Archivos RTL | Referencia anterior |
|---|---|---:|---|
| 2026-11-11 | [V7 03 · Zbb](https://github.com/Rosnnel/RoSCore/tree/historia/v7-03) | 15 | [v7-dse](https://github.com/Rosnnel/RoSCore/tree/historia/v7-dse) |
| 2026-11-11 | [V7 · Base configurable](https://github.com/Rosnnel/RoSCore/tree/historia/v7-dse) | 13 | [v7-02](https://github.com/Rosnnel/RoSCore/tree/historia/v7-02) |
| 2026-11-10 | [V7 02 · Zba](https://github.com/Rosnnel/RoSCore/tree/historia/v7-02) | 13 | [v7-01](https://github.com/Rosnnel/RoSCore/tree/historia/v7-01) |
| 2026-11-02 | [V7 01 · RV32IM consolidado](https://github.com/Rosnnel/RoSCore/tree/historia/v7-01) | 12 | [v7-01-inicial](https://github.com/Rosnnel/RoSCore/tree/historia/v7-01-inicial) |
| 2026-10-17 | [V7 01 · Primer RV32IM](https://github.com/Rosnnel/RoSCore/tree/historia/v7-01-inicial) | 15 | [v7-00C](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00C) |
| 2026-10-12 | [V7 00C · Forwarding corregido](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00C) | 12 | [v7-00B](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00B) |
| 2026-10-06 | [V7 00B · Cola de escrituras](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00B) | 12 | [v7-00A](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00A) |
| 2026-10-01 | [V7 00A · Doble emisión](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00A) | 12 | [v7-00](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00) |
| 2026-09-26 | [V7 00 · RV32I escalar](https://github.com/Rosnnel/RoSCore/tree/historia/v7-00) | 10 | [v6](https://github.com/Rosnnel/RoSCore/tree/historia/v6) |
| 2026-09-24 | [RoSoC V6](https://github.com/Rosnnel/RoSCore/tree/historia/v6) | 10 | [v5](https://github.com/Rosnnel/RoSCore/tree/historia/v5) |
| 2026-09-12 | [RoSoC V5](https://github.com/Rosnnel/RoSCore/tree/historia/v5) | 10 | [pipe](https://github.com/Rosnnel/RoSCore/tree/historia/pipe) |
| 2026-09-11 | [RoSCore RV32I Pipelined](https://github.com/Rosnnel/RoSCore/tree/historia/pipe) | 10 | [v4](https://github.com/Rosnnel/RoSCore/tree/historia/v4) |
| 2026-08-29 | [RoSoC V4](https://github.com/Rosnnel/RoSCore/tree/historia/v4) | 11 | [dsp](https://github.com/Rosnnel/RoSCore/tree/historia/dsp) |
| 2026-08-22 | [ROSSoC RV32I DSP](https://github.com/Rosnnel/RoSCore/tree/historia/dsp) | 11 | [v1-dsp](https://github.com/Rosnnel/RoSCore/tree/historia/v1-dsp) |
| 2026-08-06 | [RoSoC V1 DSP · RosV32I DSP](https://github.com/Rosnnel/RoSCore/tree/historia/v1-dsp) | 11 | [v1](https://github.com/Rosnnel/RoSCore/tree/historia/v1) |
| 2026-06-04 | [RoSoC V3](https://github.com/Rosnnel/RoSCore/tree/historia/v3) | 10 | [v2](https://github.com/Rosnnel/RoSCore/tree/historia/v2) |
| 2026-05-20 | [RoSCore V2 · RoSoC V2](https://github.com/Rosnnel/RoSCore/tree/historia/v2) | 9 | [v1](https://github.com/Rosnnel/RoSCore/tree/historia/v1) |
| 2026-04-29 | [RoSCore V1 · RoSoC V1](https://github.com/Rosnnel/RoSCore/tree/historia/v1) | 10 | [mmio](https://github.com/Rosnnel/RoSCore/tree/historia/mmio) |
| 2026-04-10 | [MMIO RV32I](https://github.com/Rosnnel/RoSCore/tree/historia/mmio) | 9 | [basic](https://github.com/Rosnnel/RoSCore/tree/historia/basic) |
| 2026-02-23 | [BasicRV32I](https://github.com/Rosnnel/RoSCore/tree/historia/basic) | 9 | — |

## Cambios en la arquitectura y en el conjunto de instrucciones

La comparación de las revisiones 00 y 00A de V7 permite identificar los circuitos que se incorporaron para poder emitir dos instrucciones en un ciclo. En ambas se utilizó RV32I. Al comparar la revisión 00C con la 01 se observa, en cambio, la incorporación de las operaciones de multiplicación y división al conjunto de instrucciones.

La referencia anterior depende de la variante que se haya tomado como punto de partida. Por ejemplo, para la versión destinada al procesamiento digital de señales (V1 DSP) se partió de V1. Por esta razón, la fecha más próxima en la tabla no siempre corresponde al origen de una variante.

Los dos primeros comandos permiten consultar los cambios en los archivos del procesador al incorporar la extensión M y, posteriormente, la extensión Zbb.

```sh
git diff --stat historia/v7-00C historia/v7-01 -- rtl/Core
git diff --stat historia/v7-02 historia/v7-03 -- rtl/Core
git log --format="%as | %cs | %s" -- rtl
```

El último comando permite consultar las dos fechas asociadas a cada cambio.

## Origen de las primeras versiones

Inicié el desarrollo de RoSCore en agosto de 2025. La primera copia que conservo corresponde a febrero de 2026. En el [ejemplo de BasicRV32I](ejemplos/basic/README.md) se puede observar cómo se seleccionan los operandos y se escribe el resultado de una suma. En las versiones posteriores se puede seguir también la ejecución de las instrucciones que requieren ese resultado.

Los commits identificados con `[Archivo]` reconstruyen cambios de las fuentes conservadas. La fecha de autor indica la referencia del archivo o del paquete de la etapa y la fecha de integración identifica cuándo se incorporó a Git. Las referencias históricas y sus README se organizaron durante la importación. La documentación actual conserva su fecha de edición. Las revisiones intermedias incompletas se omitieron de la comparación.

Para comparar las fuentes en sistemas que distinguen las mayúsculas se unificó el nombre de la carpeta Core. Se actualizaron los avisos de licencia en esta edición y se conservaron las atribuciones. Las fechas de los archivos no permiten determinar cuántas sesiones de trabajo se realizaron ni la fecha exacta en que se escribió cada línea.

[Serie correspondiente de RoSoC](https://github.com/Rosnnel/RoSoC/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE)

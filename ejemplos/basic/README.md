# RoSCore · El primer RV32I

Esta edición histórica de RoSCore muestra cómo una instrucción modifica el estado del procesador. El ejemplo ejecuta un bucle en Verilog y deja **55** en el registro `x10`, la suma de los enteros de 1 a 10.

```mermaid
flowchart LR
    P["PC"] --> I["Memoria de instrucciones"]
    I --> C["Decodificación"]
    C --> R["Banco de registros"]
    R --> A["ALU"]
    A --> W["Escritura"]
    W --> R
    A --> D["RAM"]
    D --> W
    R --> B["Salto"]
    B --> P
```

## Seguir una instrucción

Desde esta carpeta, ejecuta `make test` con Make e Icarus Verilog. El [banco de pruebas](sim/DemoTB.sv) verifica el registro de salida y la dirección final del programa. La salida esperada es `PASS RV32I x10=55`.

1. El [programa de seis instrucciones](sim/suma.mem) inicializa el acumulador y el contador.
2. [BasicRV32I](rtl/BasicRV32I.v) toma los operandos del [banco de registros](rtl/RegisterBank.v) y dirige el resultado de la [ALU](rtl/ALU.v) a la escritura.
3. La rama condicional vuelve al cuerpo del bucle mientras el contador sea distinto de cero. El último salto conserva el PC en `0x14`.

Para probar una variante, cambia `00a00093` por `00500093` en el programa y el valor esperado de 55 a 15 en el banco. El objetivo es observar la relación entre inmediato, contador e instrucciones retiradas.

## Historia del proyecto

| Fecha | Hito |
|---|---|
| Agosto de 2025 | Inicio del proyecto según el autor. |
| Febrero de 2026 | Primera copia conservada de BasicRV32I, origen de esta edición. |
| Abril de 2026 | Integración con E/S mapeada en memoria y primera versión numerada de [RoSoC](https://github.com/Rosnnel/RoSoC). |
| Septiembre de 2026 | Desarrollo de la segmentación en cuatro etapas. |

Esta demostración corresponde al núcleo básico. No pretende certificar conformidad completa con la ISA ni validar el acceso a RAM en placa. La conexión al puerto de la memoria de instrucciones hace explícitos los diez bits bajos del PC que usaba la versión histórica. El ejemplo se mantiene en ese rango.

Diseño de Rosnnel Moncada. [Estudio personal gratuito y condiciones de uso](../../LICENSE). Docencia institucional sujeta a autorización de pago y permisos comerciales por separado.

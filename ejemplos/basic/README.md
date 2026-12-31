# RoSCore · BasicRV32I

BasicRV32I es la primera descripción que se conserva del procesador RoSCore. Permite estudiar la ejecución de un programa en lenguaje ensamblador a partir de la conexión entre la memoria de instrucciones, el banco de registros, la unidad aritmética y lógica y el circuito que determina la dirección de la siguiente instrucción.

En esta versión se puede observar cómo cambia el contenido de un registro al ejecutar varias veces una misma instrucción. Para ello se incluyó un [programa de seis instrucciones](sim/suma.mem) que permite obtener la suma de los números enteros de 1 a 10.

## Organización del procesador

En la figura se muestran dos recorridos del [procesador básico](rtl/BasicRV32I.v). En el primero, el resultado de la operación aritmética se almacena en un registro. En el segundo, el resultado de una comparación determina la dirección que se va a cargar en el contador de programa (PC) para leer la siguiente instrucción de la [memoria](rtl/InstructionMemory.v).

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

## Ejecución del programa

Inicialmente se escribe cero en `x10` y diez en `x1`. Al ejecutar `add x10, x10, x1`, el [banco de registros](rtl/RegisterBank.v) suministra estos dos valores a la [unidad aritmética y lógica](rtl/ALU.v). Como el registro de destino de la instrucción es `x10`, al finalizar la operación se reemplaza el valor inicial por el resultado de la suma.

La siguiente instrucción disminuye en una unidad el contenido de `x1`. Mientras este sea diferente de cero, la instrucción de salto condicional `bne` permite regresar a la suma. De esta manera, en la primera iteración se suman 0 y 10, en la segunda 10 y 9, en la tercera 19 y 8, y así sucesivamente hasta adicionar la unidad.

Al terminar la última iteración, `x10` contiene 55 y `x1` contiene cero. El programa continúa en la dirección `0x14`, donde se encuentra una instrucción que salta a su propia dirección. Esto permite conservar el resultado para su observación.

## Simulación

El [banco de pruebas](sim/DemoTB.sv) verifica el contenido de `x10` y la dirección final del programa. Con Make e Icarus Verilog instalados, al ejecutar `make test` desde esta carpeta se debe obtener `PASS RV32I x10=55`.

El número de iteraciones se puede cambiar modificando únicamente la instrucción que inicializa `x1`. Si en una copia del programa se reemplaza `00a00093` por `00500093`, el contador se inicia en cinco y el resultado es 15. Para comprobar esta variante se debe actualizar tanto la comparación como el mensaje del banco de pruebas.

La memoria de instrucciones recibe los diez bits menos significativos del PC. Las seis instrucciones se encuentran en ese intervalo de direcciones. La simulación comprueba la ejecución de este programa. La validación del conjunto completo de instrucciones y la comprobación de la RAM en la tarjeta requieren pruebas adicionales.

## Versiones del procesador

| Fecha | Hito |
|---|---|
| Agosto de 2025 | Inicio del proyecto según el autor. |
| Febrero de 2026 | Primera copia conservada de BasicRV32I, origen de esta edición. |
| Abril de 2026 | Integración con E/S mapeada en memoria y primera versión numerada de [RoSoC](https://github.com/Rosnnel/RoSoC). |
| Septiembre de 2026 | Desarrollo de la segmentación en cuatro etapas. |

[Historia de RoSCore](../../HISTORIA.md) · [RoSCore V7.03](../../README.md)

Diseño de Rosnnel Moncada. [Estudio personal gratuito y condiciones de uso](../../LICENSE). Docencia institucional sujeta a autorización de pago y permisos comerciales por separado.

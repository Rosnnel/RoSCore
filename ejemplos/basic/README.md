# RoSCore · El primer RV32I

Al sumar los números enteros de 1 a 10 se puede iniciar el cálculo con el número 10, adicionarle 9 al resultado y continuar de esta forma hasta adicionar 1. En cada paso se realizan las mismas operaciones. Se suma un número al resultado acumulado, se disminuye en una unidad el número que se va a sumar y se determina si se debe repetir el procedimiento.

Para realizar este cálculo en un sistema digital se puede utilizar un procesador, es decir, un circuito que interpreta y ejecuta las instrucciones almacenadas en una memoria. La posibilidad de cambiar la dirección de la siguiente instrucción permite repetir una parte del programa tantas veces como sea necesario. De esta manera, en el [programa del ejemplo](sim/suma.mem) se utiliza una sola instrucción de suma para efectuar las diez adiciones.

En la primera descripción de [RoSCore](rtl/BasicRV32I.v) se utilizaron instrucciones del conjunto básico de enteros de 32 bits de RISC-V, denominado RV32I. En la figura se puede seguir el recorrido del resultado de la suma hasta el banco de registros y el de la dirección de la próxima instrucción hasta el contador de programa (PC).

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

Las dos primeras instrucciones inicializan en cero el registro `x10`, en el cual se va a conservar la suma, y en diez el registro `x1`, que contiene el número que se va a adicionar. Al ejecutar `add x10, x10, x1` se leen ambos datos del [banco de registros](rtl/RegisterBank.v) y la [unidad aritmética y lógica](rtl/ALU.v) realiza la suma. Como el registro de destino es también `x10`, el resultado reemplaza al valor que se tenía al iniciar la operación.

A continuación se disminuye en una unidad el contenido de `x1`. Mientras su valor sea diferente de cero, la instrucción de salto condicional `bne` hace que se lea nuevamente la instrucción de suma. Por esta razón, al finalizar la primera iteración se tienen 10 y 9 en los registros `x10` y `x1`, respectivamente. Al finalizar la segunda se tienen 19 y 8.

Cuando se adiciona el último número, `x10` toma el valor 55 y al decrementar `x1` se obtiene cero. En este caso se continúa con la instrucción ubicada en la dirección `0x14`. Esta instrucción realiza un salto a su propia dirección, de manera que se conserva el resultado para su observación.

## Simulación de la suma

Desde esta carpeta se ejecuta `make test` con Make e Icarus Verilog instalados. El [banco de pruebas](sim/DemoTB.sv) comprueba el resultado almacenado en `x10` y la dirección final del programa. Si se cumplen ambas condiciones se obtiene `PASS RV32I x10=55`.

Para observar cómo cambia el número de iteraciones se puede sustituir la palabra `00a00093` por `00500093` en una copia del programa. De esta manera se inicializa el contador en cinco y se obtiene la suma de los enteros de 1 a 5. Al simular esta variante se debe cambiar de 55 a 15 el valor de comparación en el banco de pruebas y ajustar el mensaje que presenta el resultado.

## Historia del proyecto

| Fecha | Hito |
|---|---|
| Agosto de 2025 | Inicio del proyecto según el autor. |
| Febrero de 2026 | Primera copia conservada de BasicRV32I, origen de esta edición. |
| Abril de 2026 | Integración con E/S mapeada en memoria y primera versión numerada de [RoSoC](https://github.com/Rosnnel/RoSoC). |
| Septiembre de 2026 | Desarrollo de la segmentación en cuatro etapas. |

Esta prueba permite verificar las operaciones utilizadas en el programa. La [memoria de instrucciones](rtl/InstructionMemory.v) recibe los diez bits menos significativos del contador de programa y las seis instrucciones se encuentran dentro de ese intervalo de direcciones. La comprobación del conjunto completo de instrucciones y la validación del acceso a la memoria de datos en la tarjeta requieren pruebas adicionales.

Diseño de Rosnnel Moncada. [Estudio personal gratuito y condiciones de uso](../../LICENSE). Docencia institucional sujeta a autorización de pago y permisos comerciales por separado.

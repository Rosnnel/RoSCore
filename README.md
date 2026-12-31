# RoSCore V7.03

RoSCore es un procesador RISC-V parametrizable y configurable que permite explorar la arquitectura de computadores. La versión 7.03 implementa el conjunto base de instrucciones para enteros de 32 bits **RV32I**. Sobre esta base se pueden habilitar de manera independiente las extensiones **M** para multiplicación y división, **Zba** para el cálculo de direcciones y **Zbb** para la manipulación de bits. El núcleo está descrito en Verilog y cuenta con cuatro etapas de segmentación y una o dos vías de ejecución.

## Extensiones del procesador

Supóngase que se almacenan en memoria las muestras de una señal y que cada una ocupa cuatro bytes. Para calcular la dirección de la muestra de índice `i` se debe multiplicar `i` por cuatro y sumar el resultado a la dirección inicial del arreglo. Con RV32I se requieren dos instrucciones, una de desplazamiento y una de suma. Al habilitar Zba, ambas operaciones se realizan mediante una sola instrucción, denominada `sh2add`.

La siguiente tabla relaciona cada extensión con el parámetro que permite habilitarla en el [procesador](rtl/Core/ROSCoreRV32IDualIssue.v) y con las operaciones que incorpora.

| Extensión | Parámetro en Verilog | Operaciones e instrucciones |
|---|---|---|
| [M](rtl/Core/MulDivUnit.v) | `EnableM` | Multiplicación, división y cálculo del residuo para enteros con y sin signo. Entre sus instrucciones se encuentran `mul`, `div`, `divu` y `rem`. |
| [Zba](rtl/Core/BitManipUnit.v) | `EnableZba` | Cálculo de direcciones mediante el desplazamiento de un índice y la suma de una dirección base. `sh1add`, `sh2add` y `sh3add` permiten trabajar con elementos de 2, 4 y 8 bytes, respectivamente. |
| [Zbb](rtl/Core/BitManipBasicUnit.v) | `EnableZbb` | Manipulación de bits, rotaciones, conteo de ceros y unos, extensión de signo y selección de mínimos y máximos. Por ejemplo, `cpop` cuenta los bits cuyo valor es uno y `clz` cuenta los ceros a partir del bit más significativo. |

Las tres extensiones dan lugar a ocho combinaciones, incluyendo la configuración que utiliza únicamente RV32I. Para cada combinación, el parámetro `PhysicalLanes` permite seleccionar una o dos vías de ejecución. De esta manera se obtienen los [dieciséis perfiles de configuración](configs/) disponibles en esta versión.

En la configuración de dos vías, los parámetros `ZbaSecondLane` y `ZbbSecondLane` permiten seleccionar por separado cuáles de estas dos extensiones, una vez habilitadas en el núcleo, se implementan también en la vía secundaria. La unidad de multiplicación y división se encuentra en la vía principal.

## Arquitectura de RoSCore V7.03

La selección de las extensiones y la cantidad de vías de ejecución permiten estudiar dos aspectos diferentes del diseño del procesador. Al habilitar Zba cambia el número de instrucciones que se requieren para calcular la dirección de una muestra. Por otra parte, al pasar de una vía a dos se puede conservar el mismo programa y estudiar cuáles de sus instrucciones se pueden ejecutar simultáneamente.

En la figura se presenta la configuración de dos vías. Ambas comparten el [banco de registros](rtl/Core/DualIssueRegisterFile.v) y las cuatro etapas de procesamiento de las instrucciones.

```mermaid
flowchart LR
    F["IF · Búsqueda por parejas"] --> Q["Cola de instrucciones"]
    Q --> D["ID · Decodificación y dependencias"]
    D --> E["EX · Vía principal"]
    D --> S["EX · Vía secundaria"]
    E --> W["MEM/WB · Retiro en orden"]
    S --> W
    W --> R["Banco de registros"]
    R --> D
```

Durante la búsqueda (IF) se solicita a la memoria la lectura de dos instrucciones consecutivas. En la decodificación (ID) se identifica la operación que se debe realizar y se seleccionan los registros que contienen los datos de entrada, denominados operandos. Una vez se dispone de estos datos se realiza la operación en la etapa de ejecución (EX). En la última etapa (MEM/WB) se completa el acceso a la memoria de datos y se escribe el resultado en el registro de destino, según lo requiera la instrucción.

Al separar las etapas mediante registros, mientras se realiza una operación en la [unidad aritmética y lógica](rtl/Core/ALU.v) se puede decodificar la siguiente instrucción. A esta organización del procesador se le conoce como segmentación o *pipeline*. La incorporación de una segunda vía permite, además, que dos instrucciones se encuentren en la etapa de ejecución durante un mismo ciclo de reloj.

## Emisión de instrucciones y dependencias de datos

Para estudiar la diferencia entre ambas configuraciones se pueden utilizar dos instrucciones de suma. Supóngase que en los registros `x1`, `x2` y `x3` se almacenaron los valores 10, 20 y 30, respectivamente.

```asm
add x5, x1, x2
add x6, x5, x3
```

La primera instrucción suma los contenidos de `x1` y `x2` y almacena el resultado en `x5`. En la segunda instrucción, el registro `x5` aparece como uno de los operandos. Por lo tanto, para obtener 60 en `x6` se requiere que el valor utilizado en la segunda suma sea el 30 que se acaba de calcular.

Aunque se dispone de dos sumadores, en el instante en que se suministran los operandos al primero aún se desconoce el resultado que requiere el segundo. Al detectar esta dependencia, el procesador envía inicialmente a ejecución la primera instrucción. A esta operación de seleccionar y enviar una instrucción a ejecución se le denomina emisión.

La memoria puede entregar dos instrucciones aun cuando se emita una sola. Para conservar las instrucciones pendientes se utiliza una cola de cuatro posiciones. En el ejemplo, la segunda suma queda al inicio de la cola. Una vez se dispone del resultado de la primera, se puede tomar directamente de la salida de la etapa anterior y utilizarlo como operando sin esperar a que se escriba y se lea nuevamente del banco de registros. Este mecanismo se conoce como *forwarding*.

Si previamente se almacena el valor 30 en `x4` y se sustituye la segunda instrucción por `add x6, x4, x3`, se obtiene el mismo resultado en `x6`. En este caso ambos sumadores disponen de sus operandos desde el inicio y las dos instrucciones pueden emitirse simultáneamente.

Las dos vías de RoSCore son asimétricas. Los accesos a memoria y las operaciones de multiplicación y división se realizan en la vía principal. La vía secundaria admite operaciones enteras y determinados saltos condicionales. Para establecer si una pareja de instrucciones se puede emitir en un mismo ciclo se verifica, además de las dependencias, que la segunda operación se pueda realizar en dicha vía.

Cuando los datos del ejemplo corresponden a tres muestras de una señal, se puede utilizar la extensión M para calcular su promedio. Si en `x6` se tiene la suma de las muestras y en `x7` se almacena el valor tres, al ejecutar `div x8, x6, x7` se obtiene el cociente entero 20 en `x8`. En [RoSoC V7.03](https://github.com/Rosnnel/RoSoC) se utiliza este resultado para controlar una salida del puerto digital.

## Generación de un procesador a partir de un perfil

El [perfil de dos vías con M, Zba y Zbb](configs/rv32im_zba_zbb_dual.json) habilita las tres extensiones y permite ejecutar las instrucciones de Zba y Zbb en ambas vías. Para generar el circuito se requiere Python 3.10 o posterior. Desde la raíz del repositorio se ejecutan los siguientes comandos.

```sh
python3 tools/configure.py configs/rv32im_zba_zbb_dual.json --output builds/ejemplo
python3 tools/configure.py --verify builds/ejemplo
```

El primer comando genera el módulo `RoSCoreConfigured.v`, la lista de fuentes, las opciones de compilación y el registro de la configuración en un directorio nuevo. El segundo comprueba que los archivos y los parámetros correspondan al perfil seleccionado. En esta configuración, la opción de compilación es `-march=rv32im_zba_zbb`.

Para comparar las dos arquitecturas se puede repetir el procedimiento utilizando el [perfil de una vía con las mismas extensiones](configs/rv32im_zba_zbb_scalar.json) y un directorio de salida diferente. En ambos casos se conserva el conjunto de instrucciones. Si se instancia directamente el módulo original, los valores por defecto habilitan M y Zba y mantienen Zbb deshabilitada.

## Simulación y verificación

En simulación se puede determinar en qué ciclo finaliza cada instrucción observando las señales de retiro `CommitValid` y `CommitValidSecond`. Cada una está acompañada de la dirección y la instrucción correspondiente a su vía. El [banco de doble emisión de RoSoC](https://github.com/Rosnnel/RoSoC/blob/main/tb/SoC/RoSoC_V7_DualIssueTB.v) permite observar el retiro de instrucciones por ambas vías al ejecutar un programa con las memorias conectadas al procesador.

En este repositorio se incluyen cinco bancos de prueba. Uno de ellos permite observar [cómo se completa una operación de multiplicación o división cuando hay un acceso anterior a memoria pendiente](tb/Core/MulDivBackpressureTB.v). La [prueba de la unidad aritmética de la extensión M](tb/Core/MulDivUnitTB.v) comprende 8.800 operaciones y 37 cancelaciones por reinicio. Para [Zbb](tb/Core/RV32ZbbUnitTB.v) se verifican 9.720 vectores y 65.536 codificaciones, incluyendo la respuesta del decodificador al deshabilitar la extensión.

Para las simulaciones se requieren Make e Icarus Verilog con `vvp`. El comando `make test` ejecuta los cinco bancos y `make matrix` comprueba la elaboración de los dieciséis perfiles. El siguiente comando reúne ambas verificaciones y ejecuta además el ejemplo incluido en el repositorio.

```sh
make verify
```

La elaboración permite comprobar los parámetros y las conexiones. La frecuencia máxima de operación se determina al implementar la configuración seleccionada en la FPGA.

La etiqueta `v7.03` identifica la revisión del núcleo que se utiliza en [RoSoC](https://github.com/Rosnnel/RoSoC). Los catorce módulos y la cabecera de eventos que comparten ambos proyectos se pueden comprobar mediante [NUCLEO.sha256](NUCLEO.sha256), ejecutando `shasum -a 256 -c NUCLEO.sha256` en macOS o `sha256sum -c NUCLEO.sha256` en Linux.

## Versiones anteriores

La revisión 7.02 incorpora Zba y la 7.01 incluye las operaciones de multiplicación y división de la extensión M. En la serie 7.00 se puede seguir la incorporación de la segunda vía de ejecución. La [historia de RoSCore](HISTORIA.md) reúne las descripciones de cada etapa y permite compararlas con la versión actual.

Inicié el desarrollo de RoSCore en agosto de 2025. La primera descripción que conservo corresponde a febrero de 2026. En el [ejemplo de BasicRV32I](ejemplos/basic/README.md), incluido en `make verify`, se puede seguir la ejecución de un programa de seis instrucciones que suma los números enteros de 1 a 10.

[Portafolio de proyectos](https://github.com/Rosnnel/Portafolio)

Diseño y desarrollo de Rosnnel Moncada. La [licencia de estudio individual](LICENSE) permite estudiar y modificar en privado el material propio de esta edición. La docencia institucional que requiera autorización se ofrece mediante licencia de pago. El uso comercial se acuerda por separado. Se respetan los permisos concedidos previamente y las condiciones de los módulos publicados de forma independiente.

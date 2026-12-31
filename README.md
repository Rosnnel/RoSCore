# RoSCore V7.03

RoSCore es un procesador RISC-V parametrizable y configurable que permite explorar la arquitectura de computadores. Su núcleo de 32 bits está descrito en Verilog y se puede simular e implementar en una FPGA con una o dos vías de ejecución.

Desarrollé RoSCore con el propósito de estudiar la relación que existe entre las instrucciones que conforman un programa y las unidades funcionales que intervienen en su ejecución. Al disponer de la [descripción del procesador](rtl/Core/ROSCoreRV32IDualIssue.v) se puede seguir el recorrido de los datos entre estas unidades y determinar en qué ciclo de reloj se dispone del resultado de cada operación.

Una de las posibilidades que ofrece la versión 7.03 es ejecutar un mismo programa en dos configuraciones del procesador conservando el conjunto de instrucciones. Al habilitar la segunda vía se puede observar cuáles instrucciones se ejecutan simultáneamente y en qué casos, aun disponiendo de dos unidades aritméticas, se requiere el resultado de una operación para iniciar la siguiente.

## Arquitectura del procesador

Para el desarrollo de RoSCore se tomó como base RV32I, el conjunto de instrucciones de RISC-V para el procesamiento de números enteros de 32 bits. La arquitectura del conjunto de instrucciones establece, por ejemplo, qué operación debe realizar el procesador al interpretar una instrucción de suma y en cuál de sus registros se debe almacenar el resultado. La forma de organizar los circuitos para efectuar dicha operación corresponde al diseño de la microarquitectura.

En la versión 7 de RoSCore el procesamiento de las instrucciones se distribuyó en cuatro etapas. En la figura se puede observar que, después de la decodificación, se dispone de dos vías de ejecución que comparten el [banco de registros](rtl/Core/DualIssueRegisterFile.v).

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

## Configuración del conjunto de instrucciones

La revisión 03 permite habilitar de manera independiente tres extensiones de RISC-V. La extensión M incorpora la [unidad de multiplicación y división](rtl/Core/MulDivUnit.v). Si los tres datos del ejemplo corresponden a muestras de una señal y se desea calcular su promedio, basta con almacenar el valor tres en `x7` y ejecutar `div x8, x6, x7`. En `x8` se obtiene el valor 20.

Cuando las muestras se almacenan consecutivamente en memoria, para determinar la dirección de una de ellas se debe tener en cuenta el número de bytes que ocupa cada dato. Para datos de cuatro bytes, por ejemplo, se desplaza el índice dos posiciones a la izquierda y se suma a la dirección inicial. La extensión [Zba](rtl/Core/BitManipUnit.v) permite efectuar ambas operaciones mediante una misma instrucción. Por su parte, [Zbb](rtl/Core/BitManipBasicUnit.v) incorpora operaciones de manipulación de bits, entre ellas las rotaciones y el conteo de los bits cuyo valor es uno.

De la selección de estas tres extensiones se obtienen ocho combinaciones. Para cada una de ellas se dispone de una configuración de una vía y otra de dos vías, lo cual da lugar a los [dieciséis perfiles de RoSCore](configs/).

## Simulación y verificación

En simulación se puede determinar en qué ciclo finaliza cada instrucción observando las señales de retiro `CommitValid` y `CommitValidSecond`. Cada una está acompañada de la dirección y la instrucción correspondiente a su vía. El [banco de doble emisión de RoSoC](https://github.com/Rosnnel/RoSoC/blob/main/tb/SoC/RoSoC_V7_DualIssueTB.v) permite observar el retiro de instrucciones por ambas vías al ejecutar un programa con las memorias conectadas al procesador.

En este repositorio se incluyen cinco bancos de prueba. Uno de ellos permite observar [cómo se completa una operación de multiplicación o división cuando hay un acceso anterior a memoria pendiente](tb/Core/MulDivBackpressureTB.v). La [prueba de la unidad aritmética de la extensión M](tb/Core/MulDivUnitTB.v) comprende 8.800 operaciones y 37 cancelaciones por reinicio. Para [Zbb](tb/Core/RV32ZbbUnitTB.v) se verifican 9.720 vectores y 65.536 codificaciones, incluyendo la respuesta del decodificador al deshabilitar la extensión.

Para ejecutar las pruebas se requieren Python 3.10 o posterior, Make e Icarus Verilog con `vvp`. Desde la raíz del repositorio se ejecuta el siguiente comando.

```sh
make verify
```

Con `make verify` se ejecutan los cinco bancos, se comprueban las conexiones y los parámetros de los dieciséis perfiles y se simula el [primer procesador RV32I](ejemplos/basic/README.md). Para realizar las dos primeras verificaciones por separado se utilizan `make test` y `make matrix`, respectivamente.

Para generar el procesador de dos vías con las tres extensiones habilitadas se utiliza el [perfil RV32IM con Zba y Zbb](configs/rv32im_zba_zbb_dual.json).

```sh
python3 tools/configure.py configs/rv32im_zba_zbb_dual.json --output builds/ejemplo
python3 tools/configure.py --verify builds/ejemplo
```

Se debe indicar un directorio de salida nuevo. Allí se generan el módulo `RoSCoreConfigured.v`, la lista de fuentes, las opciones de compilación y el registro de la configuración. El parámetro `EnableZbb` del módulo original vale cero por defecto. El perfil del ejemplo lo habilita. La frecuencia máxima de operación se determina al implementar el circuito en la FPGA seleccionada.

## Versiones de RoSCore

En la [historia del procesador](HISTORIA.md) se pueden consultar las descripciones conservadas desde el primer RV32I hasta la versión configurable. La etiqueta `v7.03` identifica la revisión utilizada en [RoSoC](https://github.com/Rosnnel/RoSoC). Los catorce módulos y la cabecera de eventos que comparten ambos proyectos se pueden comprobar mediante [NUCLEO.sha256](NUCLEO.sha256), ejecutando `shasum -a 256 -c NUCLEO.sha256` en macOS o `sha256sum -c NUCLEO.sha256` en Linux.

[Portafolio de proyectos](https://github.com/Rosnnel/Portafolio)

Diseño y desarrollo de Rosnnel Moncada. La [licencia de estudio individual](LICENSE) permite estudiar y modificar en privado el material propio de esta edición. La docencia institucional que requiera autorización se ofrece mediante licencia de pago. El uso comercial se acuerda por separado. Se respetan los permisos concedidos previamente y las condiciones de los módulos publicados de forma independiente.

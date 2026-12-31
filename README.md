# RoSCore V7 · Procesador RISC-V configurable

Al analizar una señal a partir de las muestras adquiridas durante un intervalo de tiempo, inicialmente puede ser de interés calcular su valor promedio. Si posteriormente se desea conocer el valor máximo que alcanzó la señal durante ese mismo intervalo, se pueden utilizar las muestras que ya se tienen almacenadas.

Para calcular el promedio se suman los valores de las muestras y se divide el resultado entre el número de muestras adquiridas. Para determinar el valor máximo se compara cada muestra con el mayor valor encontrado hasta el momento. Aunque en ambos casos se dispone de los mismos datos, el procedimiento que se debe seguir es diferente. Al diseñar un sistema digital para realizar estos cálculos surge entonces la necesidad de poder cambiar las operaciones y el orden en que se realizan sin tener que modificar las conexiones del circuito.

Una forma de lograrlo consiste en indicar mediante una combinación de bits qué operación se desea realizar, de dónde se deben tomar los datos y dónde se debe almacenar el resultado. A esta combinación de bits se le denomina instrucción. La secuencia de instrucciones que se almacena en una memoria para realizar un procedimiento constituye un programa. El **procesador** es el circuito digital encargado de leer, interpretar y ejecutar estas instrucciones.

Una de las dificultades que se presentan al estudiar el funcionamiento de un procesador es establecer la relación entre las instrucciones que conforman un programa y los circuitos que intervienen en su ejecución. Al efectuar una suma, por ejemplo, se puede comprobar fácilmente si el resultado obtenido es correcto. Sin embargo, el valor de la suma por sí solo no permite determinar en qué instante se leyeron los datos ni cuándo se pudo utilizar el resultado en la siguiente operación.

[RoSCore](rtl/Core/ROSCoreRV32IDualIssue.v) es un procesador RISC-V desarrollado para estudiar esta relación. Para ello se utilizó Verilog, un lenguaje de descripción de hardware que permite representar el funcionamiento de los circuitos y las conexiones entre ellos. A partir de esta descripción es posible observar en simulación lo que ocurre durante cada ciclo de reloj, modificar la organización interna del procesador e implementarlo en un dispositivo de lógica programable (FPGA).

## De la operación aritmética a las instrucciones del programa

Supóngase que se desea calcular el promedio de tres muestras cuyos valores son 10, 20 y 30. Si se dispone de un sumador de dos entradas, se suman inicialmente las dos primeras muestras y al resultado obtenido se le adiciona la tercera. Se requiere entonces conservar, además de los datos iniciales, el resultado de la primera operación.

Para almacenar temporalmente estos valores el procesador dispone de un conjunto de registros. La forma de indicar cuáles de ellos se deben leer, qué operación se va a realizar y en cuál se debe escribir el resultado hace parte de la arquitectura del conjunto de instrucciones. En RoSCore se tomó como base RV32I, el conjunto de instrucciones de RISC-V para operaciones con enteros de 32 bits.

Si las muestras se encuentran almacenadas en los registros `x1`, `x2` y `x3`, respectivamente, la suma se puede realizar mediante las siguientes instrucciones, escritas en lenguaje ensamblador.

```asm
add x5, x1, x2
add x6, x5, x3
```

En la primera instrucción, `add` indica que se debe realizar una suma. El primer registro que aparece a continuación es el de destino y los otros dos contienen los datos que se van a sumar. Al decodificar la instrucción se seleccionan los registros `x1` y `x2` para que el [banco de registros](rtl/Core/DualIssueRegisterFile.v) suministre sus contenidos a la [unidad aritmética y lógica](rtl/Core/ALU.v), en la cual se realiza la suma. Una vez se habilita la escritura, en el flanco activo del reloj se almacena el valor 30 en `x5`.

En la segunda instrucción, `x5` pasa de ser el registro de destino a ser uno de los registros de origen. Al sumar su contenido con el de `x3` se obtiene 60 en `x6`. Este valor corresponde a la suma de las muestras. Para obtener el promedio, que en este caso es 20, todavía se requiere dividir por tres.

Al seguir las dos instrucciones en el orden en que se escribieron se da por hecho que el resultado de la primera estará disponible cuando se ejecute la segunda. Conviene examinar qué ocurre con esta condición al distribuir la ejecución de las instrucciones en varias etapas.

## Segmentación del procesador

Mientras la unidad aritmética realiza una suma, la memoria de instrucciones puede suministrar una nueva instrucción. Para aprovechar esta posibilidad se divide el procesamiento de las instrucciones en etapas y se utilizan registros para conservar la información que se transfiere de una etapa a la siguiente. A esta forma de organizar el circuito se le conoce como segmentación o *pipeline*.

En RoSCore V7 se utilizan cuatro etapas. La figura muestra el recorrido de una instrucción desde su búsqueda en memoria (IF) y su decodificación (ID) hasta la ejecución de la operación (EX). En la cuarta etapa (MEM/WB) se completa el acceso a la memoria de datos cuando se requiere y se realiza la escritura del resultado en el registro de destino cuando la instrucción así lo indica.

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

En el caso de las dos sumas, el resultado de la primera puede estar disponible a la salida de una etapa aun cuando todavía no se haya escrito en el banco de registros. Mediante un selector se toma este resultado y se suministra directamente a la entrada de la unidad que realiza la segunda suma. Este mecanismo, denominado *forwarding*, permite utilizar el dato sin esperar a que se escriba y se lea nuevamente del banco de registros.

## Ejecución de dos instrucciones en un mismo ciclo

Al segmentar el procesador se puede decodificar una instrucción mientras se ejecuta la suma indicada por la anterior. Para realizar dos sumas en el mismo ciclo de reloj se requiere disponer además de un segundo sumador y suministrarle sus dos operandos. En la configuración de dos vías de RoSCore se dispone de ambos sumadores. Conviene entonces retomar las dos instrucciones del ejemplo para determinar si se pueden utilizar simultáneamente.

Si se enviaran simultáneamente a las dos vías, en el instante en que se requieren los operandos de la segunda suma aún se estaría calculando el valor de `x5`. Por esta razón, el circuito que detecta las dependencias permite que pase inicialmente a ejecución solo la primera instrucción. A este paso de una instrucción a la etapa de ejecución se le denomina emisión.

Si se reemplaza la segunda instrucción por `add x6, x4, x3`, las dos sumas se pueden emitir en el mismo ciclo siempre que los operandos estén disponibles. Al asignar previamente el valor 30 a `x4` se obtiene el mismo resultado numérico del ejemplo. La diferencia radica en que ahora el dato se encuentra disponible desde antes de iniciar la primera suma.

La memoria suministra las instrucciones por parejas, mientras que la cantidad de instrucciones emitidas puede variar de un ciclo a otro. Para conservar las que están pendientes se utiliza una cola de cuatro posiciones. Cuando se emite únicamente la primera de las dos instrucciones, la segunda queda al inicio de la cola para la siguiente evaluación.

Las dos vías cumplen funciones diferentes. Los accesos a memoria y las operaciones de la [unidad de multiplicación y división](rtl/Core/MulDivUnit.v) se realizan por la vía principal. La secundaria admite operaciones enteras compatibles y determinados saltos condicionales. Las instrucciones finalizan en el orden establecido por el programa. En simulación se puede identificar este último evento, denominado retiro, mediante las señales `CommitValid` y `CommitValidSecond`, junto con la dirección y la instrucción correspondiente a cada vía. En el ejemplo, la modificación del registro de origen de la segunda suma permite comparar el retiro de las dos instrucciones en ciclos diferentes con su retiro en un mismo ciclo.

## Configuración de RoSCore V7.03

El número de vías establece el máximo de instrucciones que se pueden emitir simultáneamente. Por otra parte, las operaciones que se pueden especificar en el programa dependen del conjunto de instrucciones seleccionado. En la revisión 03 se pueden habilitar de manera independiente tres extensiones de RV32I.

La extensión M incorpora las operaciones de multiplicación y división. Si se habilita esta extensión y se almacena el valor tres en `x7`, la instrucción `div x8, x6, x7` permite completar el cálculo del promedio del ejemplo. Al finalizar la división se obtiene 20 en `x8`.

Si se almacenan las muestras en posiciones consecutivas de memoria y cada muestra ocupa cuatro bytes, para calcular la dirección de una de ellas se requiere multiplicar su índice por cuatro y sumarlo a la dirección inicial del arreglo. La extensión [Zba](rtl/Core/BitManipUnit.v) permite realizar el desplazamiento de dos posiciones y la suma mediante una sola instrucción. La extensión [Zbb](rtl/Core/BitManipBasicUnit.v) incorpora operaciones de manipulación de bits, entre ellas el conteo de los bits cuyo valor es uno.

Con las tres extensiones se obtienen ocho combinaciones. Cada una de ellas se puede implementar con una vía de ejecución o con dos. Los [dieciséis perfiles de configuración](configs/) permiten comparar, por ejemplo, dos procesadores que ejecutan el mismo programa y difieren únicamente en el número de vías.

## Verificación del procesador

Para comprobar que una instrucción se ejecute correctamente se requiere verificar tanto el valor obtenido como el momento en que se permite utilizarlo. El [banco de pruebas de las esperas de memoria](tb/Core/MulDivBackpressureTB.v) permite observar qué sucede cuando se está realizando una multiplicación o una división y aún se encuentra pendiente la respuesta de un acceso anterior a memoria.

La [prueba aritmética](tb/Core/MulDivUnitTB.v) comprende 8.800 operaciones y 37 cancelaciones por reinicio. En el [banco de Zbb](tb/Core/RV32ZbbUnitTB.v) se comprueban 9.720 vectores y 65.536 codificaciones, incluyendo la respuesta del decodificador al deshabilitar la extensión. En total se incluyen cinco bancos de prueba.

En la simulación del procesador se utiliza una memoria de instrucciones de prueba. Para seguir el recorrido del resultado de una operación desde un registro del procesador hasta las salidas de un puerto digital se puede consultar la descripción de [RoSoC V7](https://github.com/Rosnnel/RoSoC), en la cual se integra este mismo núcleo con las memorias y los periféricos.

## Generación de una configuración y simulación

Se requieren Python 3.10 o posterior, Make e Icarus Verilog con `vvp`. Desde la raíz del repositorio se puede ejecutar la regresión completa con el siguiente comando.

```sh
make verify
```

En la salida se identifican los cinco bancos de prueba, la elaboración de los dieciséis perfiles y el resultado del programa que suma los enteros de 1 a 10 en la primera versión del procesador. Para realizar únicamente la simulación de los bancos se utiliza `make test` y para verificar la generación de los perfiles se utiliza `make matrix`. La elaboración de los perfiles permite comprobar las conexiones y los parámetros. La frecuencia máxima de operación depende de la implementación en la FPGA seleccionada.

Para generar por separado un procesador de dos vías con las tres extensiones habilitadas se utiliza el [archivo de selección](configs/rv32im_zba_zbb_dual.json).

```sh
python3 tools/configure.py configs/rv32im_zba_zbb_dual.json --output builds/ejemplo
python3 tools/configure.py --verify builds/ejemplo
```

El directorio de salida debe ser nuevo. En él se generan el módulo `RoSCoreConfigured.v`, la lista de fuentes, las opciones de compilación y el registro de la configuración. Al cambiar de perfil se debe utilizar otro directorio para conservar los resultados anteriores. El parámetro `EnableZbb` del módulo original vale cero por defecto. El perfil seleccionado habilita explícitamente esta extensión.

## Versiones y condiciones de uso

La [evolución de las versiones](HISTORIA.md) permite comparar las descripciones conservadas desde el primer RV32I. La etiqueta `v7.03` identifica la revisión configurable. El archivo [NUCLEO.sha256](NUCLEO.sha256) contiene las huellas de los catorce módulos del procesador y de la cabecera de eventos que comparten ambos repositorios. En macOS se pueden comprobar con `shasum -a 256 -c NUCLEO.sha256` y en Linux con `sha256sum -c NUCLEO.sha256`.

[Ejercicio del procesador básico](ejemplos/basic/README.md) · [Portafolio de proyectos](https://github.com/Rosnnel/Portafolio)

Diseño y desarrollo de Rosnnel Moncada. La [licencia de estudio individual](LICENSE) permite estudiar y modificar en privado el material propio de esta edición. La docencia institucional que requiera autorización se ofrece mediante licencia de pago. El uso comercial se acuerda por separado. Se respetan los permisos concedidos previamente y las condiciones de los módulos publicados de forma independiente.

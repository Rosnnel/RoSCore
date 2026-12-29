# RoSCore V7 · Procesador RISC-V configurable

Para ejecutar un programa en un procesador segmentado se debe tener en cuenta que, mientras se realiza la operación correspondiente a una instrucción, ya se han iniciado la búsqueda y la decodificación de las instrucciones siguientes. Al incorporar una segunda vía de ejecución se presenta una condición adicional, debido a que dos instrucciones consecutivas pueden requerir el mismo recurso o una de ellas puede utilizar el resultado que se está calculando en la otra.

En RoSCore V7 se implementó un pipeline de cuatro etapas con emisión asimétrica y retiro en orden. La revisión 03 permite seleccionar una o dos vías físicas y habilitar de manera independiente las extensiones M, Zba y Zbb. La descripción del [procesador](rtl/Core/ROSCoreRV32IDualIssue.v) es la misma que se utiliza en [RoSoC V7](https://github.com/Rosnnel/RoSoC/tree/v7.03).

## Búsqueda y ejecución de las instrucciones

La memoria permite leer dos palabras consecutivas. La cantidad de instrucciones que se pueden emitir en cada ciclo depende de las operaciones que se van a realizar y de la disponibilidad de los operandos. Para desacoplar ambos procesos se utiliza una cola de cuatro posiciones. Si en un ciclo se emite únicamente la primera instrucción de una pareja, la segunda permanece en la cola y pasa a ser la primera que se evalúa en el siguiente proceso de emisión.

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

Por ejemplo, al ejecutar las instrucciones que se muestran a continuación, el dato que se va a almacenar en x5 se utiliza como operando de la segunda suma.

```asm
add x5, x1, x2
add x6, x5, x3
```

Si las dos instrucciones se emitieran simultáneamente, la segunda utilizaría el valor anterior de x5. Por esta razón se emite inicialmente la primera suma. Cuando el resultado se encuentra disponible, el mecanismo de forwarding permite seleccionar el dato calculado antes de que sea necesario leerlo nuevamente del banco de registros. Si se cambia x5 por x4 únicamente en los operandos de la segunda suma, se elimina esta dependencia y las dos operaciones pueden emitirse juntas, siempre que sus demás operandos estén disponibles.

La vía principal realiza los accesos a memoria y las operaciones de la [unidad de multiplicación y división](rtl/Core/MulDivUnit.v). La secundaria permite ejecutar operaciones enteras compatibles y determinados saltos condicionales. Para identificar las instrucciones que finalmente modifican el estado del procesador se dispone de las señales `CommitValid` y `CommitValidSecond`, acompañadas por la dirección y la palabra de instrucción de cada vía.

## Verificación del procesador

El [banco de esperas de memoria](tb/Core/MulDivBackpressureTB.v) permite observar qué sucede cuando una instrucción de multiplicación o división se encuentra en ejecución y aún está pendiente la respuesta de un acceso anterior. La [prueba aritmética](tb/Core/MulDivUnitTB.v) comprende 8.800 operaciones y 37 cancelaciones por reset. El [banco de Zbb](tb/Core/RV32ZbbUnitTB.v) comprueba 9.720 vectores y 65.536 codificaciones, incluyendo la respuesta del decodificador cuando se deshabilita la extensión.

La regresión comprende cinco bancos. La memoria que se encuentra en la carpeta de simulación se utiliza para suministrar las instrucciones del ensayo. Para estudiar el acceso a los periféricos se debe utilizar la integración de RoSoC.

## Generación de una configuración y simulación

Las tres extensiones se seleccionan de forma independiente, por lo que se obtienen ocho combinaciones de instrucciones. Para cada una se dispone de una configuración escalar y otra de dos vías. Los [dieciséis perfiles](configs/) permiten realizar la comparación conservando las demás condiciones del circuito.

Se requiere Python 3.10 o posterior, Make e Icarus Verilog con `vvp`. Desde la raíz del repositorio se puede ejecutar la regresión completa con el siguiente comando.

```sh
make verify
```

El comando ejecuta los bancos de prueba, elabora los dieciséis circuitos y comprueba el ejemplo histórico. Para realizar únicamente la simulación de los bancos se utiliza `make test` y para verificar la generación de los perfiles se utiliza `make matrix`. La elaboración de los perfiles permite comprobar las conexiones y los parámetros. La frecuencia máxima de operación depende de la implementación en la FPGA seleccionada.

Para generar un circuito de dos vías con las tres extensiones habilitadas se utiliza el [archivo de selección](configs/rv32im_zba_zbb_dual.json).

```sh
python3 tools/configure.py configs/rv32im_zba_zbb_dual.json --output builds/ejemplo
python3 tools/configure.py --verify builds/ejemplo
```

El directorio de salida debe ser nuevo. En él se generan el módulo `RoSCoreConfigured.v`, la lista de fuentes, las opciones de compilación y el registro de la configuración. Al cambiar de perfil se debe utilizar otro directorio para conservar los resultados anteriores. El parámetro `EnableZbb` del módulo original vale cero por defecto. El perfil seleccionado habilita explícitamente esta extensión.

## Versiones y condiciones de uso

La [evolución de las versiones](HISTORIA.md) permite comparar las descripciones conservadas desde el primer RV32I. La etiqueta `v7.03` identifica la revisión configurable. El archivo [NUCLEO.sha256](NUCLEO.sha256) contiene las huellas de los catorce módulos del procesador y de la cabecera de eventos que comparten ambos repositorios. En macOS se pueden comprobar con `shasum -a 256 -c NUCLEO.sha256` y en Linux con `sha256sum -c NUCLEO.sha256`.

[Ejercicio del procesador básico](ejemplos/basic/README.md) · [Portafolio de proyectos](https://github.com/Rosnnel/Portafolio)

Diseño y desarrollo de Rosnnel Moncada. La [licencia de estudio individual](LICENSE) permite estudiar y modificar en privado el material propio de esta edición. La docencia institucional que requiera autorización se ofrece mediante licencia de pago. El uso comercial se acuerda por separado. Se respetan los permisos concedidos previamente y las condiciones de los módulos publicados de forma independiente.

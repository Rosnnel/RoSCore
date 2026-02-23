# RoSCore · BasicRV32I

Para observar cómo se ejecuta una instrucción aritmética se requiere identificar de dónde se leen los operandos y en qué instante se modifica el registro de destino. El banco de registros entrega los datos correspondientes a las dos direcciones de lectura y, a partir del código de operación, se selecciona la función de la ALU. Al llegar el flanco activo, el dato presente a la entrada de escritura se almacena únicamente cuando se encuentra habilitada la escritura y la dirección es diferente de cero.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**BasicRV32I.v**](rtl/Core/BasicRV32I.v) permite localizar el procesador en este conjunto de 9 archivos RTL.

## Procedencia

La referencia del 2026-02-23 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

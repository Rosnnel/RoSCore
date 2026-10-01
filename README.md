# RoSCore · V7 00A · Doble emisión

La lectura simultánea de dos instrucciones permite disponer de una pareja a la entrada de la etapa de decodificación. Para determinar si ambas pueden avanzar en el mismo ciclo se comparan los registros que utilizan y se establece si la operación de la segunda instrucción puede realizarse con los recursos de la vía secundaria. Cuando solo avanza la primera, la segunda permanece pendiente para el siguiente proceso de emisión.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**ROSCoreRV32IDualIssue.v**](rtl/Core/ROSCoreRV32IDualIssue.v) permite localizar el procesador en este conjunto de 12 archivos RTL.

## Procedencia

La referencia del 2026-10-01 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

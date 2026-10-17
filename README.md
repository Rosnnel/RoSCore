# RoSCore · V7 01 · Primer RV32IM

La multiplicación, la división y el cálculo del residuo requieren recursos adicionales a los utilizados para las instrucciones enteras de la arquitectura base. Para incorporar la extensión M se retomó la variante 00C corregida. La unidad se conecta a la vía principal y se controla la entrega del resultado de manera que una instrucción posterior no modifique el estado del procesador antes de que le corresponda.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**ROSCoreRV32IDualIssue.v**](rtl/Core/ROSCoreRV32IDualIssue.v) permite localizar el procesador en este conjunto de 15 archivos RTL.

## Procedencia

La referencia del 2026-10-17 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

# RoSCore · RoSoC V3

Cuando se utiliza el puerto serial para intercambiar información con un dispositivo externo, se requiere un canal adicional si se desea observar simultáneamente el comportamiento de la aplicación desde el computador. En esta integración se incorporó una segunda UART. Se conserva la descripción del módulo superior RoSCore_V2, lo cual permite distinguir los cambios efectuados en los periféricos de aquellos que afectan la ejecución de las instrucciones.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**RoSCore_V2.v**](rtl/Core/RoSCore_V2.v) permite localizar el procesador en este conjunto de 10 archivos RTL.

## Procedencia

La referencia del 2026-06-04 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

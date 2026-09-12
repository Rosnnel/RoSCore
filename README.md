# RoSCore · RoSoC V5

Al integrar el pipeline con las memorias del sistema, el tiempo necesario para realizar una lectura puede ser mayor al de un ciclo de reloj. Durante la espera se debe conservar la información asociada al acceso pendiente. La indicación de validez de cada etapa permite diferenciar una instrucción que debe continuar su ejecución de una posición que quedó libre o fue anulada como consecuencia de un salto.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**ROSCoreRV32IPipelined.v**](rtl/Core/ROSCoreRV32IPipelined.v) permite localizar el procesador en este conjunto de 10 archivos RTL.

## Procedencia

La referencia del 2026-09-12 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

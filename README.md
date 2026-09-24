# RoSCore · RoSoC V6

Una memoria de instrucciones de lectura síncrona entrega el dato después de registrar la dirección de acceso. Por esta razón es necesario conservar la correspondencia entre la dirección solicitada y la instrucción recibida, particularmente cuando se modifica el flujo del programa. Esta versión sirve como referencia para comparar la ejecución de una instrucción por ciclo con las alternativas de emisión desarrolladas posteriormente.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**ROSCoreRV32IPipelined.v**](rtl/Core/ROSCoreRV32IPipelined.v) permite localizar el procesador en este conjunto de 10 archivos RTL.

## Procedencia

La referencia del 2026-09-24 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

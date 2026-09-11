# RoSCore · RoSCore RV32I Pipelined

Al segmentar el procesador, una instrucción puede requerir un operando cuyo valor aún no se ha almacenado en el banco de registros. Cuando el resultado ya se encuentra disponible en una etapa posterior, el mecanismo de forwarding permite utilizarlo directamente. Si el dato corresponde a una lectura de memoria que no ha terminado, es necesario esperar la respuesta antes de continuar con la instrucción dependiente.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**ROSCoreRV32IPipelined.v**](rtl/Core/ROSCoreRV32IPipelined.v) permite localizar el procesador en este conjunto de 10 archivos RTL.

## Procedencia

La referencia del 2026-09-11 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

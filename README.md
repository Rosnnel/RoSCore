# RoSCore · ROSSoC RV32I DSP

Al realizar el procesamiento de una señal se presentan operaciones que deben repetirse para cada una de las muestras adquiridas. Una alternativa consiste en implementar parte de estas operaciones en hardware y permitir que el procesador configure el circuito mediante el bus de periféricos. Esta revisión conserva las rutas de acceso a las instrucciones y a los datos por separado e incorpora el tratamiento de excepciones síncronas.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**ROSCoreRV32I.v**](rtl/Core/ROSCoreRV32I.v) permite localizar el procesador en este conjunto de 11 archivos RTL.

## Procedencia

La referencia del 2026-08-22 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

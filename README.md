# RoSCore · RoSCore V1 · RoSoC V1

Al integrar el procesador con el módulo de entradas y salidas digitales y el temporizador, cada periférico debe reconocer cuándo la solicitud va dirigida a uno de sus registros. Para ello, el solicitante APB selecciona el periférico y conserva la información de la transferencia hasta recibir la respuesta. De esta manera es posible modificar la dirección de los pines y posteriormente escribir el dato que se desea presentar en las salidas.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**RoSCore_V1.v**](rtl/Core/RoSCore_V1.v) permite localizar el procesador en este conjunto de 10 archivos RTL.

## Procedencia

La referencia del 2026-04-29 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

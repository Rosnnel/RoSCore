# RoSCore · RoSCore V2 · RoSoC V2

En una aplicación de control se requiere adquirir la información de entrada y modificar una variable de salida a intervalos definidos. La incorporación del ADC, el temporizador y el generador de PWM permite realizar estas operaciones mediante accesos a los registros de los periféricos. La UART, por su parte, permite transmitir información del proceso mientras se ejecuta el programa.

El procesador se estudia a partir de los archivos disponibles en esta etapa. Para seguir las conexiones con la memoria y los periféricos se puede consultar el sistema correspondiente. El archivo [**RoSCore_V2.v**](rtl/Core/RoSCore_V2.v) permite localizar el procesador en este conjunto de 9 archivos RTL.

## Procedencia

La referencia del 2026-05-20 corresponde a una copia conservada. La documentación y la organización por módulos se incorporaron al reconstruir el historial. Esta etiqueta sirve para estudiar las diferencias entre descripciones. Las pruebas reproducibles se encuentran en la [edición V7.03](https://github.com/Rosnnel/RoSCore/tree/main).

[Etapas de diseño](https://github.com/Rosnnel/RoSCore/blob/main/HISTORIA.md) · [Condiciones de uso](LICENSE). Los permisos anteriores sobre módulos publicados de manera independiente conservan su alcance.

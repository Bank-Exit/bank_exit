Aceptar Bitcoin o Monero en tu comercio se ha vuelto sencillo; registrar esos pagos en la contabilidad, mucho menos. ¿Por qué valor se anota un pago recibido en [[XMR]]? ¿Qué se declara cuando la cotización ha cambiado al cierre del ejercicio? Para responder a estas preguntas, el colectivo pone a tu disposición una hoja de cálculo gratuita y de código abierto, revisada por un contable colegiado y un auditor de cuentas, que calcula las cifras que debes entregar a tu contable.

> [!NOTE]
> La hoja de cálculo está pensada para las empresas francesas (SAS, SARL, asociaciones, microempresas y empresas individuales) y está redactada en francés. Facilita el trabajo de tu contable, pero no sustituye su consejo.

<%= render partial: "tutorials/accounting/accounting_download" %>

{{toc}}

## Los principios contables aplicados

En Francia, las criptomonedas que posee una empresa se registran en la cuenta 522, «tokens digitales». Cada pago recibido se anota por su valor en euros el día en que se recibe, y el total de esas entradas constituye tu cifra de negocios en criptomonedas.

Mientras conserves tus criptomonedas, no se realiza ninguna plusvalía: la subida de la cotización no afecta a tu resultado fiscal. Una plusvalía, o una minusvalía, solo aparece cuando las vendes o las gastas. Por defecto, la hoja la calcula con el método del coste medio ponderado (CUMP en francés), el más sencillo y prudente; también se ofrece el método FIFO, «primero en entrar, primero en salir».

Al cierre del ejercicio, las existencias de criptomonedas se valoran por el menor importe entre su coste de adquisición y su valor de mercado a 31 de diciembre, conforme al principio de prudencia.

## Rellenar los parámetros

La primera pestaña, **01_Parametres**, describe tu situación: el tipo de empresa, el año fiscal, el método de cálculo y la cotización de Monero y de Bitcoin a 31 de diciembre, que encontrarás en un sitio como CoinGecko. Si ya tenías criptomonedas el 1 de enero, indica también esas existencias iniciales.

![Configuración y explicaciones](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025.jpg") %>)
_La pestaña de parámetros y las explicaciones para el contable_

## Introducir tus transacciones

Si cobras tus pagos con Bitrequest, basta con importar la exportación CSV de la aplicación en la pestaña **02_Bitrequest_import**. Para cualquier otro monedero, como Cake Wallet, copia tus transacciones línea por línea en la pestaña **03_Tout_autre_wallet**: el sentido de la operación (recibida o enviada), el importe, la criptomoneda, su valor en euros en la fecha de la transacción y, si lo deseas, las comisiones, el cliente y una descripción.

Introduce las transacciones por orden cronológico, desde un monedero reservado a tu actividad profesional. Si esta tarea manual se vuelve pesada, es más bien una buena señal: tienes suficientes clientes para pasar a Bitrequest y a su exportación contable.

![Importación manual de las transacciones](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_03.jpg") %>)
_La introducción manual de las transacciones de un monedero Cake Wallet_

## Entregar los resultados a tu contable

La última pestaña, **04_Resultats_Comptables**, se rellena sola. Recoge los movimientos de la cuenta 522, las plusvalías y minusvalías del ejercicio y tu tesorería en criptomonedas. También indica si tu cifra de negocios en criptomonedas supera el umbral de la franquicia del IVA francés, fijado en 85 800 € en 2025.

A tu contable le bastan tres importes para la declaración fiscal: la cifra de negocios en criptomonedas, las plusvalías imponibles y el valor de las existencias finales en el balance.

![Resultados contables](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_04.jpg") %>)
_Los resultados del ejercicio, calculados automáticamente_

## Los límites de la versión actual

La versión 1.2 calcula por completo los resultados de Monero; la compatibilidad total con Bitcoin, incluidas las existencias iniciales, se está añadiendo. Si encuentras un caso que la hoja no cubre, o si quieres mejorarla, no dudes en contactar con el colectivo.

<%= render partial: "tutorials/accounting/accounting_download" %>

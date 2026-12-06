# CestaGo - Tu compra, bajo control

## Descripcion

Carrito inteligente IoT para identificar productos mediante RFID y controlar el presupuesto en tiempo real.

## Funcionalidades

- Identificacion de productos mediante RFID.
- Configuracion del presupuesto.
- Calculo automatico del total.
- Visualizacion del saldo disponible.
- Edicion y eliminacion de productos.
- Alertas mediante LEDs y buzzer.
- Acceso web mediante QR.
- Registro de compras en MariaDB.

## Tecnologias

ESP32, RFID RC522, C++, FreeRTOS, MQTT, Mosquitto, AWS EC2, Ubuntu, Node-RED, MariaDB, NGINX, DuckDNS y Let's Encrypt.

## Arquitectura

ESP32 envia los datos RFID mediante MQTT al servidor AWS. Node-RED procesa la informacion, consulta MariaDB y actualiza la interfaz web.

## Estructura del repositorio

- ESP32: codigo del microcontrolador.
- Node-RED: flujo de la aplicacion.
- MariaDB: base de datos.
- NGINX: servidor web.
- Mosquitto: configuracion MQTT.
- Documentacion: manual de despliegue.

## Aplicacion web

https://cestago.duckdns.org/dashboard/compra

## Integrantes

- Barrantes Chayña Rafael Alejandro.
- Vilca Quispe Alex Salvador.
- Gallardo Chaiña Carlos Wagner.
- Mendoza Ccosco Joaquin Alonso.
- Nina Fernandez Leonel Alejandro.

## Institucion

TECSUP - Arequipa
Diseño y Desarrollo de Software
2026-2

## Manual de despliegue

[Consultar manual](Documentacion/Manual_Despliegue.md)

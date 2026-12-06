# Manual de instalacion y despliegue - CestaGo

## 1. Requisitos

- Servidor AWS EC2 con Ubuntu Server.
- ESP32 y lector RFID RC522.
- LEDs verde, amarillo y rojo.
- Buzzer y resistencias.
- Arduino IDE.
- Conexion a Internet.

## 2. Creacion del servidor AWS

Crear una instancia EC2 t3.micro con Ubuntu Server.
Generar una clave SSH y configurar el grupo de seguridad.

Puertos:

- 22: SSH, restringido al administrador.
- 80: HTTP.
- 443: HTTPS.
- 8883: MQTT TLS, redes autorizadas.
- 1880: Node-RED, acceso local.
- 3306: MariaDB, acceso local.
- 1883: MQTT, acceso local.

Conectarse mediante SSH y descargar el repositorio:

```bash
sudo apt update
sudo apt install git -y
git clone https://github.com/rafaelbarrantes-a11y/CestaGo-.git
cd CestaGo-
```

## 3. Instalacion de MariaDB

```bash
sudo apt install mariadb-server -y
sudo systemctl enable --now mariadb
sudo mariadb-secure-installation
sudo mariadb < MariaDB/CestaGo_DB.sql
```

Ingresar a MariaDB:

```bash
sudo mariadb
```

Crear el usuario de la aplicacion:

```sql
CREATE USER 'cestago_user'@'localhost'
IDENTIFIED BY 'TU_PASSWORD_SEGURA';

GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE
ON cestago.* TO 'cestago_user'@'localhost';

FLUSH PRIVILEGES;
USE cestago;
SHOW TABLES;
SHOW PROCEDURE STATUS WHERE Db = 'cestago';
```

Tablas del sistema:

- carritos
- compras
- detalle_compras
- productos
- lecturas_sensor
- registro_actuadores

## 4. Instalacion de Node-RED

Instalar una version de Node.js compatible con Node-RED.

```bash
sudo npm install -g node-red pm2
mkdir -p ~/.node-red
cd ~/.node-red
npm install node-red-node-mysql
npm install @flowfuse/node-red-dashboard
npm install node-red-contrib-stackhero-mysql
```

Configurar Node-RED para escuchar en 127.0.0.1.

```bash
pm2 start node-red --name node-red
pm2 startup
pm2 save
```

Ejecutar el comando adicional indicado por PM2.

Acceder al editor mediante un tunel SSH al puerto 1880.

Importar Node-RED/CestaGo_Flow.json.

Configurar las credenciales de MariaDB y MQTT.
Presionar Deploy.

## 5. Instalacion de Mosquitto

```bash
sudo apt install mosquitto mosquitto-clients -y
sudo systemctl enable --now mosquitto
```

Crear usuarios MQTT con contrasenas seguras.

Adaptar los archivos de la carpeta Mosquitto.
Configurar las ACL y deshabilitar el acceso anonimo.
Restringir el puerto 1883 a localhost.
Configurar TLS en el puerto 8883.

Topicos MQTT:

| Topico | Funcion |
|---|---|
| cestago/rfid | Identificacion de productos |
| cestago/led | Control de LEDs |
| cestago/buzzer | Control del buzzer |

## 6. Instalacion de NGINX

```bash
sudo apt install nginx -y
sudo systemctl enable --now nginx
```

Configurar un dominio DuckDNS asociado a la IP publica.

Instalar Certbot:

```bash
sudo apt install certbot python3-certbot-nginx -y
```

Configurar inicialmente un sitio HTTP para el dominio.
Generar el certificado:

```bash
sudo certbot --nginx -d TU_DOMINIO.duckdns.org
```

Adaptar NGINX/cestago.conf al nuevo dominio y certificados.
Habilitar el sitio en sites-enabled.

```bash
sudo nginx -t
sudo systemctl reload nginx
```

Configurar los certificados de Mosquitto con permisos seguros.
Configurar la renovacion automatica y actualizar los certificados
utilizados por Mosquitto despues de cada renovacion.

## 7. Configuracion del ESP32

Instalar Arduino IDE y el soporte para ESP32.

Bibliotecas:

- PubSubClient.
- MFRC522.

Abrir ESP32/CestaGo_IoT/CestaGo_IoT.ino.

Configurar Wi-Fi, usuario MQTT, contrasena MQTT,
dominio y certificado de confianza.

Conexiones:

| Componente | GPIO |
|---|---|
| RFID SDA/SS | 5 |
| RFID SCK | 18 |
| RFID MISO | 19 |
| RFID MOSI | 23 |
| RFID RST | 22 |
| LED verde | 25 |
| LED amarillo | 26 |
| LED rojo | 27 |
| Buzzer | 33 |

Alimentar el RC522 con 3.3 V y conectar tierra comun.
Seleccionar la placa y el puerto COM.
Compilar y cargar el programa.

## 8. Funcionamiento

1. El usuario accede a la web mediante QR.
2. Inicia una compra y configura su presupuesto.
3. El lector RFID identifica los productos.
4. El ESP32 envia los datos mediante MQTT.
5. Node-RED procesa los datos.
6. MariaDB registra la compra.
7. El dashboard actualiza el total y saldo disponible.
8. El ESP32 recibe los comandos de LEDs y buzzer.

## 9. Indicadores

- Verde: consumo inferior al 80%.
- Amarillo: consumo desde 80% hasta menos de 100%.
- Rojo: consumo igual o superior al 100%.

## 10. Verificacion de servicios

```bash
sudo systemctl status mariadb
sudo systemctl status mosquitto
sudo systemctl status nginx
pm2 status
```

## 11. Pruebas

- Conexion Wi-Fi del ESP32.
- Conexion MQTT mediante TLS.
- Registro de productos RFID.
- Configuracion del presupuesto.
- Actualizacion de la base de datos.
- Funcionamiento de LEDs y buzzer.
- Acceso web desde computadora y celular.

## 12. Seguridad

- No publicar contrasenas ni claves privadas.
- Utilizar HTTPS y MQTT TLS.
- Restringir los puertos administrativos.
- Realizar respaldos de MariaDB.
- Renovar los certificados digitales.
- Incorporar autenticacion antes de un uso publico en produccion.

## 13. Aplicacion desplegada

https://cestago.duckdns.org/dashboard/compra

## 14. Consideraciones

Las credenciales, dominios, certificados y rutas deben adaptarse
al servidor de destino. Este manual describe el procedimiento
de despliegue basado en la arquitectura del proyecto.
La instalacion completa en un servidor nuevo debe verificarse.


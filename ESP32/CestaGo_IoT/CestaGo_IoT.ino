
#include <WiFi.h>
#include <WiFiClientSecure.h>
#include <PubSubClient.h>
#include <SPI.h>
#include <MFRC522.h>
#include <time.h>
#include <freertos/FreeRTOS.h>
#include <freertos/task.h>
#include <freertos/queue.h>
#include <freertos/event_groups.h>

// ==========================================
// CESTAGO - PROYECTO FINAL IoT
// ==========================================

// CONFIGURACION WIFI
const char* WIFI_SSID = "TU_WIFI";
const char* WIFI_PASS = "TU_PASSWORD_WIFI";

// CONFIGURACION MQTT AWS
const char* MQTT_HOST = "cestago.duckdns.org";
const int MQTT_PORT = 8883;

const char* MQTT_USER = "cestago_mqtt";
const char* MQTT_PASS = "TU_PASSWORD_MQTT";

const char* CLIENT_ID = "ESP32_CARRITO_01";

// TOPICOS MQTT
const char* TOPIC_RFID = "cestago/rfid";
const char* TOPIC_LED = "cestago/led";
const char* TOPIC_BUZZER = "cestago/buzzer";

// PINES RFID
#define RST_PIN 22
#define SS_PIN 5
#define SCK_PIN 18
#define MISO_PIN 19
#define MOSI_PIN 23

// PINES ACTUADORES
#define LED_GREEN 25
#define LED_YELLOW 26
#define LED_RED 27
#define BUZZER_PIN 33

// CERTIFICADO RAIZ ISRG ROOT X2
const char* ROOT_CA = R"EOF(
-----BEGIN CERTIFICATE-----
MIICGzCCAaGgAwIBAgIQQdKd0XLq7qeAwSxs6S+HUjAKBggqhkjOPQQDAzBPMQsw
CQYDVQQGEwJVUzEpMCcGA1UEChMgSW50ZXJuZXQgU2VjdXJpdHkgUmVzZWFyY2gg
R3JvdXAxFTATBgNVBAMTDElTUkcgUm9vdCBYMjAeFw0yMDA5MDQwMDAwMDBaFw00
MDA5MTcxNjAwMDBaME8xCzAJBgNVBAYTAlVTMSkwJwYDVQQKEyBJbnRlcm5ldCBT
ZWN1cml0eSBSZXNlYXJjaCBHcm91cDEVMBMGA1UEAxMMSVNSRyBSb290IFgyMHYw
EAYHKoZIzj0CAQYFK4EEACIDYgAEzZvVn4CDCuwJSvMWSj5cz3es3mcFDR0HttwW
+1qLFNvicWDEukWVEYmO6gbf9yoWHKS5xcUy4APgHoIYOIvXRdgKam7mAHf7AlF9
ItgKbppbd9/w+kHsOdx1ymgHDB/qo0IwQDAOBgNVHQ8BAf8EBAMCAQYwDwYDVR0T
AQH/BAUwAwEB/zAdBgNVHQ4EFgQUfEKWrt5LSDv6kviejM9ti6lyN5UwCgYIKoZI
zj0EAwMDaAAwZQIwe3lORlCEwkSHRhtFcP9Ymd70/aTSVaYgLXTWNLxBo1BfASdW
tL4ndQavEi51mI38AjEAi/V3bNTIZargCyzuFJ0nN6T5U6VR5CmD1/iQMVtCnwr1
/q4AaOeMSQ+2b1tbFfLn
-----END CERTIFICATE-----
)EOF";

// OBJETOS
MFRC522 rfid(SS_PIN, RST_PIN);

WiFiClientSecure clienteSeguro;
PubSubClient mqtt(clienteSeguro);

// RECURSOS FREERTOS
QueueHandle_t colaRFID;
QueueHandle_t colaActuadores;
EventGroupHandle_t eventosConexion;

const EventBits_t MQTT_LISTO = BIT0;

struct LecturaRFID {
  char uid[21];
};

enum Comando {
  VERDE,
  AMARILLO,
  ROJO,
  APAGAR,
  PITIDO
};

// ==========================================
// CONTROL DE LEDS
// ==========================================

void apagarLEDs() {
  digitalWrite(LED_GREEN, LOW);
  digitalWrite(LED_YELLOW, LOW);
  digitalWrite(LED_RED, LOW);
}

void controlarLED(Comando comando) {

  apagarLEDs();

  switch (comando) {

    case VERDE:
      digitalWrite(LED_GREEN, HIGH);
      Serial.println("LED VERDE");
      break;

    case AMARILLO:
      digitalWrite(LED_YELLOW, HIGH);
      Serial.println("LED AMARILLO");
      break;

    case ROJO:
      digitalWrite(LED_RED, HIGH);
      Serial.println("LED ROJO");
      break;

    default:
      break;
  }
}

// ==========================================
// RECEPCION DE MENSAJES MQTT
// ==========================================

void callbackMQTT(char* topic,
                  byte* payload,
                  unsigned int length) {

  String mensaje = "";

  for (unsigned int i = 0; i < length; i++) {
    mensaje += (char)payload[i];
  }

  mensaje.trim();

  Serial.print("MQTT recibido: ");
  Serial.print(topic);
  Serial.print(" -> ");
  Serial.println(mensaje);

  Comando comando;

  if (strcmp(topic, TOPIC_LED) == 0) {

    if (mensaje == "GREEN") {
      comando = VERDE;
    }
    else if (mensaje == "YELLOW") {
      comando = AMARILLO;
    }
    else if (mensaje == "RED") {
      comando = ROJO;
    }
    else if (mensaje == "OFF") {
      comando = APAGAR;
    }
    else {
      return;
    }

  }
  else if (strcmp(topic, TOPIC_BUZZER) == 0
           && mensaje == "OK") {

    comando = PITIDO;

  }
  else {
    return;
  }

  if (xQueueSend(colaActuadores, &comando, 0)
      != pdTRUE) {

    Serial.println("Cola de actuadores llena");
  }
}

// ==========================================
// TAREA 1: LECTOR RFID
// ==========================================

void tareaRFID(void* parametro) {

  const char HEX_DIGITS[] = "0123456789ABCDEF";

  for (;;) {

    if (rfid.PICC_IsNewCardPresent() &&
        rfid.PICC_ReadCardSerial()) {

      LecturaRFID lectura = {};

      if (rfid.uid.size <= 10) {

        for (byte i = 0; i < rfid.uid.size; i++) {

          byte valor = rfid.uid.uidByte[i];

          lectura.uid[i * 2] = HEX_DIGITS[valor >> 4];
          lectura.uid[i * 2 + 1] = HEX_DIGITS[valor & 0x0F];
        }

        Serial.print("RFID detectado: ");
        Serial.println(lectura.uid);

        if (xEventGroupGetBits(eventosConexion)
            & MQTT_LISTO) {

          if (xQueueSend(colaRFID, &lectura, 0)
              != pdTRUE) {

            Serial.println("Cola RFID llena. Reintenta");
          }

        }
        else {

          Serial.println(
            "Sin conexion MQTT. Vuelve a escanear"
          );
        }
      }

      rfid.PICC_HaltA();
      rfid.PCD_StopCrypto1();

      vTaskDelay(pdMS_TO_TICKS(1000));
    }

    vTaskDelay(pdMS_TO_TICKS(50));
  }
}

// ==========================================
// TAREA 2: WIFI Y MQTT SEGURO
// ==========================================

void tareaMQTT(void* parametro) {

  bool ntpIniciado = false;

  WiFi.mode(WIFI_STA);
  WiFi.setAutoReconnect(true);
  WiFi.begin(WIFI_SSID, WIFI_PASS);

  clienteSeguro.setCACert(ROOT_CA);
  clienteSeguro.setHandshakeTimeout(15);

  mqtt.setServer(MQTT_HOST, MQTT_PORT);
  mqtt.setCallback(callbackMQTT);
  mqtt.setKeepAlive(30);
  mqtt.setSocketTimeout(5);

  for (;;) {

    // COMPROBAR WIFI
    if (WiFi.status() != WL_CONNECTED) {

      xEventGroupClearBits(
        eventosConexion, MQTT_LISTO
      );

      xQueueReset(colaRFID);

      clienteSeguro.stop();

      Serial.println("Esperando conexion WiFi...");

      WiFi.reconnect();

      vTaskDelay(pdMS_TO_TICKS(5000));

      continue;
    }

    // SINCRONIZAR HORA PARA TLS
    if (!ntpIniciado) {

      Serial.println("WiFi conectado");

      Serial.print("IP local: ");
      Serial.println(WiFi.localIP());

      configTime(
        0, 0,
        "pool.ntp.org",
        "time.nist.gov"
      );

      ntpIniciado = true;
    }

    if (time(nullptr) < 1767225600) {

      Serial.println("Sincronizando hora NTP...");

      vTaskDelay(pdMS_TO_TICKS(1000));

      continue;
    }

    // CONECTAR MQTT
    if (!mqtt.connected()) {

      xEventGroupClearBits(
        eventosConexion, MQTT_LISTO
      );

      xQueueReset(colaRFID);

      Serial.println("Conectando MQTT seguro...");

      if (mqtt.connect(
            CLIENT_ID,
            MQTT_USER,
            MQTT_PASS)) {

        bool ledOK = mqtt.subscribe(TOPIC_LED, 1);
        bool buzzerOK = mqtt.subscribe(TOPIC_BUZZER, 1);

        if (ledOK && buzzerOK) {

          xEventGroupSetBits(
            eventosConexion, MQTT_LISTO
          );

          Serial.println("MQTT TLS CONECTADO");
          Serial.println("CestaGo listo para comprar");

        }
        else {

          mqtt.disconnect();

          vTaskDelay(pdMS_TO_TICKS(3000));

          continue;
        }

      }
      else {

        Serial.print("Error MQTT: ");
        Serial.println(mqtt.state());

        vTaskDelay(pdMS_TO_TICKS(3000));

        continue;
      }
    }

    // MANTENER COMUNICACION MQTT
    if (!mqtt.loop()) {

      xEventGroupClearBits(
        eventosConexion, MQTT_LISTO
      );

      continue;
    }

    // ENVIAR RFID A NODE-RED
    LecturaRFID lectura;

    if (xQueueReceive(
          colaRFID, &lectura, 0) == pdTRUE) {

      if (mqtt.publish(
            TOPIC_RFID, lectura.uid, false)) {

        Serial.print("RFID enviado a AWS: ");
        Serial.println(lectura.uid);

      }
      else {

        Serial.println(
          "Error de envio. Vuelve a escanear"
        );
      }
    }

    vTaskDelay(pdMS_TO_TICKS(20));
  }
}

// ==========================================
// CONFIGURACION INICIAL
// ==========================================

void setup() {

  Serial.begin(115200);

  pinMode(LED_GREEN, OUTPUT);
  pinMode(LED_YELLOW, OUTPUT);
  pinMode(LED_RED, OUTPUT);
  pinMode(BUZZER_PIN, OUTPUT);

  apagarLEDs();
  digitalWrite(BUZZER_PIN, LOW);

  SPI.begin(SCK_PIN, MISO_PIN, MOSI_PIN, SS_PIN);

  rfid.PCD_Init();

  Serial.println("==========================");
  Serial.println("CESTAGO - SISTEMA IoT");
  Serial.println("==========================");

  rfid.PCD_DumpVersionToSerial();

  // CREAR COLAS Y EVENTOS
  colaRFID = xQueueCreate(
    10, sizeof(LecturaRFID)
  );

  colaActuadores = xQueueCreate(
    12, sizeof(Comando)
  );

  eventosConexion = xEventGroupCreate();

  if (!colaRFID || !colaActuadores ||
      !eventosConexion) {

    Serial.println("Error creando recursos FreeRTOS");

    while (true) {
      delay(1000);
    }
  }

  // CREAR TAREAS FREERTOS
  BaseType_t resultadoRFID = xTaskCreate(
    tareaRFID,
    "TareaRFID",
    4096,
    NULL,
    1,
    NULL
  );

  BaseType_t resultadoMQTT = xTaskCreate(
    tareaMQTT,
    "TareaMQTT",
    12288,
    NULL,
    1,
    NULL
  );

  if (resultadoRFID != pdPASS ||
      resultadoMQTT != pdPASS) {

    Serial.println("Error creando tareas FreeRTOS");
  }
}

// ==========================================
// CONTROL INDEPENDIENTE DE ACTUADORES
// ==========================================

void loop() {

  Comando comando;

  if (xQueueReceive(
        colaActuadores,
        &comando,
        pdMS_TO_TICKS(50)) == pdTRUE) {

    if (comando == PITIDO) {

      digitalWrite(BUZZER_PIN, HIGH);
      delay(120);

      digitalWrite(BUZZER_PIN, LOW);
      delay(80);

      Serial.println("Producto registrado correctamente");

    }
    else {

      controlarLED(comando);
    }
  }
}

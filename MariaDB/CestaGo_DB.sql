/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-11.8.6-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: cestago
-- ------------------------------------------------------
-- Server version	11.8.6-MariaDB-5ubuntu0.1 from Ubuntu

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Current Database: `cestago`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `cestago` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `cestago`;

--
-- Table structure for table `carritos`
--

DROP TABLE IF EXISTS `carritos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `carritos` (
  `id_carrito` int(11) NOT NULL AUTO_INCREMENT,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `estado` varchar(20) DEFAULT 'disponible',
  `fecha_registro` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_carrito`),
  UNIQUE KEY `codigo` (`codigo`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `carritos`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `carritos` WRITE;
/*!40000 ALTER TABLE `carritos` DISABLE KEYS */;
INSERT INTO `carritos` VALUES
(1,'ESP32_CARRITO_01','CestaGo 01','disponible','2026-12-02 02:34:51');
/*!40000 ALTER TABLE `carritos` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `compras`
--

DROP TABLE IF EXISTS `compras`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `compras` (
  `id_compra` int(11) NOT NULL AUTO_INCREMENT,
  `id_carrito` int(11) NOT NULL,
  `presupuesto` decimal(10,2) NOT NULL,
  `total` decimal(10,2) NOT NULL DEFAULT 0.00,
  `estado` varchar(20) DEFAULT 'activa',
  `fecha_inicio` timestamp NULL DEFAULT current_timestamp(),
  `fecha_fin` datetime DEFAULT NULL,
  PRIMARY KEY (`id_compra`),
  KEY `id_carrito` (`id_carrito`),
  CONSTRAINT `compras_ibfk_1` FOREIGN KEY (`id_carrito`) REFERENCES `carritos` (`id_carrito`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`presupuesto` > 0),
  CONSTRAINT `CONSTRAINT_2` CHECK (`total` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `compras`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `compras` WRITE;
/*!40000 ALTER TABLE `compras` DISABLE KEYS */;
(1,1,50.00,66.00,'finalizada','2026-12-02 03:51:39','2026-12-02 06:21:40'),
(2,1,50.00,0.00,'finalizada','2026-12-02 06:21:40','2026-12-02 06:21:43'),
(3,1,50.00,33.00,'finalizada','2026-12-02 06:21:43','2026-12-02 08:23:07'),
(4,1,50.00,5.00,'finalizada','2026-12-02 08:23:07','2026-12-02 10:23:19'),
(5,1,25.00,0.00,'finalizada','2026-12-02 10:23:19','2026-12-02 10:34:08'),
(6,1,100.00,72.00,'finalizada','2026-12-02 10:34:08','2026-12-02 10:46:25'),
(7,1,20.00,0.00,'finalizada','2026-12-02 10:46:25','2026-12-02 10:46:53'),
(8,1,50.00,24.00,'finalizada','2026-12-02 10:46:53','2026-12-02 16:30:48'),
(9,1,50.00,0.00,'finalizada','2026-12-02 16:30:48','2026-12-02 16:31:04'),
(10,1,50.00,0.00,'finalizada','2026-12-02 16:31:04','2026-12-02 16:31:06'),
(11,1,50.00,35.00,'activa','2026-12-02 16:31:06',NULL);
/*!40000 ALTER TABLE `compras` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `detalle_compras`
--

DROP TABLE IF EXISTS `detalle_compras`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `detalle_compras` (
  `id_detalle` int(11) NOT NULL AUTO_INCREMENT,
  `id_compra` int(11) NOT NULL,
  `id_producto` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL DEFAULT 1,
  `precio_unitario` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) GENERATED ALWAYS AS (`cantidad` * `precio_unitario`) STORED,
  `fecha_registro` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_detalle`),
  KEY `id_compra` (`id_compra`),
  KEY `id_producto` (`id_producto`),
  CONSTRAINT `detalle_compras_ibfk_1` FOREIGN KEY (`id_compra`) REFERENCES `compras` (`id_compra`),
  CONSTRAINT `detalle_compras_ibfk_2` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`cantidad` > 0),
  CONSTRAINT `CONSTRAINT_2` CHECK (`precio_unitario` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=60 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `detalle_compras`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `detalle_compras` WRITE;
/*!40000 ALTER TABLE `detalle_compras` DISABLE KEYS */;
(2,1,1,1,5.50,5.50,'2026-12-02 04:00:34'),
(3,1,1,1,5.50,5.50,'2026-12-02 04:06:54'),
(4,1,1,1,5.50,5.50,'2026-12-02 04:11:43'),
(5,1,1,1,5.50,5.50,'2026-12-02 04:17:31'),
(6,1,1,1,5.50,5.50,'2026-12-02 04:51:55'),
(7,1,1,1,5.50,5.50,'2026-12-02 05:11:39'),
(8,1,1,1,5.50,5.50,'2026-12-02 05:16:02'),
(9,1,1,1,5.50,5.50,'2026-12-02 05:18:58'),
(10,1,1,1,5.50,5.50,'2026-12-02 05:31:02'),
(11,1,1,1,5.50,5.50,'2026-12-02 05:33:57'),
(12,1,1,1,5.50,5.50,'2026-12-02 05:36:46'),
(13,1,1,1,5.50,5.50,'2026-12-02 05:47:32'),
(16,3,1,6,5.50,33.00,'2026-12-02 07:22:51'),
(17,4,2,1,5.00,5.00,'2026-12-02 09:52:05'),
(22,6,4,1,12.00,12.00,'2026-12-02 10:34:42'),
(23,6,4,1,12.00,12.00,'2026-12-02 10:34:44'),
(24,6,4,1,12.00,12.00,'2026-12-02 10:34:46'),
(25,6,4,1,12.00,12.00,'2026-12-02 10:34:48'),
(26,6,4,1,12.00,12.00,'2026-12-02 10:34:50'),
(27,6,4,1,12.00,12.00,'2026-12-02 10:34:52'),
(30,8,4,2,12.00,24.00,'2026-12-02 14:54:37'),
(40,11,2,1,5.00,5.00,'2026-12-02 20:08:57'),
(41,11,2,1,5.00,5.00,'2026-12-02 20:09:06'),
(42,11,2,1,5.00,5.00,'2026-12-02 20:09:14'),
(43,11,2,1,5.00,5.00,'2026-12-02 20:09:18'),
(44,11,2,1,5.00,5.00,'2026-12-02 20:09:29'),
(58,11,2,1,5.00,5.00,'2026-12-02 20:22:19'),
(59,11,2,1,5.00,5.00,'2026-12-02 20:22:20');
/*!40000 ALTER TABLE `detalle_compras` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `lecturas_sensor`
--

DROP TABLE IF EXISTS `lecturas_sensor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `lecturas_sensor` (
  `id_lectura` int(11) NOT NULL AUTO_INCREMENT,
  `id_carrito` int(11) NOT NULL,
  `distancia_cm` decimal(8,2) NOT NULL,
  `estado` varchar(20) NOT NULL,
  `fecha_lectura` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_lectura`),
  KEY `id_carrito` (`id_carrito`),
  CONSTRAINT `lecturas_sensor_ibfk_1` FOREIGN KEY (`id_carrito`) REFERENCES `carritos` (`id_carrito`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`distancia_cm` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lecturas_sensor`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `lecturas_sensor` WRITE;
/*!40000 ALTER TABLE `lecturas_sensor` DISABLE KEYS */;
/*!40000 ALTER TABLE `lecturas_sensor` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `productos`
--

DROP TABLE IF EXISTS `productos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `productos` (
  `id_producto` int(11) NOT NULL AUTO_INCREMENT,
  `uid_rfid` varchar(32) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `precio` decimal(10,2) NOT NULL,
  `activo` tinyint(1) DEFAULT 1,
  `fecha_registro` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_producto`),
  UNIQUE KEY `uid_rfid` (`uid_rfid`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `productos`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `productos` WRITE;
/*!40000 ALTER TABLE `productos` DISABLE KEYS */;
INSERT INTO `productos` VALUES
(1,'A1B2C3D4','Leche Gloria 1L',5.50,1,'2026-12-02 03:38:17'),
(2,'A9700307','Leche Gloria 1L',5.00,1,'2026-12-02 09:21:56'),
(3,'CC710107','Arroz 1 kg',8.00,1,'2026-12-02 09:21:56'),
(4,'A34C99AC','Aceite 1L',12.00,1,'2026-12-02 09:21:56');
/*!40000 ALTER TABLE `productos` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `registro_actuadores`
--

DROP TABLE IF EXISTS `registro_actuadores`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `registro_actuadores` (
  `id_registro` int(11) NOT NULL AUTO_INCREMENT,
  `id_carrito` int(11) NOT NULL,
  `actuador` varchar(30) NOT NULL,
  `accion` varchar(30) NOT NULL,
  `origen` varchar(30) NOT NULL,
  `fecha_registro` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_registro`),
  KEY `id_carrito` (`id_carrito`),
  CONSTRAINT `registro_actuadores_ibfk_1` FOREIGN KEY (`id_carrito`) REFERENCES `carritos` (`id_carrito`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `registro_actuadores`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `registro_actuadores` WRITE;
/*!40000 ALTER TABLE `registro_actuadores` DISABLE KEYS */;
/*!40000 ALTER TABLE `registro_actuadores` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Dumping events for database 'cestago'
--

--
-- Dumping routines for database 'cestago'
--
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `editar_producto_compra` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `editar_producto_compra`(
    IN p_id_carrito INT,
    IN p_id_compra INT,
    IN p_id_producto INT,
    IN p_accion VARCHAR(20)
)
    SQL SECURITY INVOKER
BEGIN
    DECLARE v_id_compra INT DEFAULT NULL;
    DECLARE v_id_detalle INT DEFAULT NULL;
    DECLARE v_cantidad INT;
    DECLARE v_presupuesto DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_producto VARCHAR(100);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id_compra, presupuesto
    INTO v_id_compra, v_presupuesto
    FROM compras
    WHERE id_compra = p_id_compra
      AND id_carrito = p_id_carrito
      AND estado = 'activa'
    FOR UPDATE;

    IF v_id_compra IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No existe una compra activa valida';
    END IF;

    SELECT id_detalle, cantidad
    INTO v_id_detalle, v_cantidad
    FROM detalle_compras
    WHERE id_compra = v_id_compra
      AND id_producto = p_id_producto
    ORDER BY id_detalle DESC
    LIMIT 1
    FOR UPDATE;

    IF v_id_detalle IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Producto no encontrado en el carrito';
    END IF;

    IF p_accion = 'AUMENTAR' THEN

        UPDATE detalle_compras
        SET cantidad = cantidad + 1
        WHERE id_detalle = v_id_detalle;

    ELSEIF p_accion = 'DISMINUIR' THEN

        IF v_cantidad > 1 THEN

            UPDATE detalle_compras
            SET cantidad = cantidad - 1
            WHERE id_detalle = v_id_detalle;

        ELSE

            DELETE FROM detalle_compras
            WHERE id_detalle = v_id_detalle;

        END IF;

    ELSEIF p_accion = 'ELIMINAR' THEN

        DELETE FROM detalle_compras
        WHERE id_compra = v_id_compra
          AND id_producto = p_id_producto;

    ELSE

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Accion no valida';

    END IF;

    SELECT COALESCE(SUM(subtotal), 0)
    INTO v_total
    FROM detalle_compras
    WHERE id_compra = v_id_compra;

    UPDATE compras
    SET total = v_total
    WHERE id_compra = v_id_compra;

    SET v_producto = COALESCE((
        SELECT p.nombre
        FROM detalle_compras d
        INNER JOIN productos p
            ON d.id_producto = p.id_producto
        WHERE d.id_compra = v_id_compra
        ORDER BY d.id_detalle DESC
        LIMIT 1
    ), 'Sin productos');

    COMMIT;

    SELECT v_id_compra AS id_compra,
           v_presupuesto AS presupuesto,
           v_total AS total,
           v_presupuesto - v_total AS restante,
           v_producto AS producto;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `iniciar_nueva_compra` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `iniciar_nueva_compra`(
    IN p_id_carrito INT,
    IN p_presupuesto DECIMAL(10,2)
)
    SQL SECURITY INVOKER
BEGIN
    DECLARE v_carrito INT DEFAULT NULL;
    DECLARE v_id_compra INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_presupuesto IS NULL OR p_presupuesto < 1
       OR p_presupuesto > 10000 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Presupuesto invalido';
    END IF;

    START TRANSACTION;

    SELECT id_carrito INTO v_carrito
    FROM carritos
    WHERE id_carrito = p_id_carrito
    FOR UPDATE;

    IF v_carrito IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Carrito no encontrado';
    END IF;

    UPDATE compras
    SET estado = 'finalizada',
        fecha_fin = NOW()
    WHERE id_carrito = p_id_carrito
      AND estado = 'activa';

    INSERT INTO compras
        (id_carrito, presupuesto, total, estado)
    VALUES
        (p_id_carrito, p_presupuesto, 0.00, 'activa');

    SET v_id_compra = LAST_INSERT_ID();

    COMMIT;

    SELECT v_id_compra AS id_compra,
           p_presupuesto AS presupuesto,
           0.00 AS total,
           p_presupuesto AS restante;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `registrar_producto_rfid` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `registrar_producto_rfid`(
    IN p_id_carrito INT,
    IN p_uid VARCHAR(32)
)
    SQL SECURITY INVOKER
BEGIN
    DECLARE v_id_compra INT;
    DECLARE v_id_producto INT;
    DECLARE v_nombre VARCHAR(100);
    DECLARE v_precio DECIMAL(10,2);
    DECLARE v_presupuesto DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT id_compra, presupuesto
    INTO v_id_compra, v_presupuesto
    FROM compras
    WHERE id_carrito = p_id_carrito
      AND estado = 'activa'
    ORDER BY id_compra DESC
    LIMIT 1
    FOR UPDATE;

    IF v_id_compra IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No existe una compra activa';
    END IF;

    SELECT id_producto, nombre, precio
    INTO v_id_producto, v_nombre, v_precio
    FROM productos
    WHERE uid_rfid = p_uid AND activo = 1;

    IF v_id_producto IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Producto RFID no registrado';
    END IF;

    INSERT INTO detalle_compras
    (id_compra, id_producto, cantidad, precio_unitario)
    VALUES
    (v_id_compra, v_id_producto, 1, v_precio);

    SELECT COALESCE(SUM(subtotal), 0)
    INTO v_total
    FROM detalle_compras
    WHERE id_compra = v_id_compra;

    UPDATE compras
    SET total = v_total
    WHERE id_compra = v_id_compra;

    COMMIT;

    SELECT
        v_id_compra AS id_compra,
        v_nombre AS producto,
        v_precio AS precio,
        v_presupuesto AS presupuesto,
        v_total AS total,
        v_presupuesto - v_total AS restante;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-12-06  2:46:27

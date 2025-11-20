
CREATE TABLE dim_canales (
  id_canal int NOT NULL AUTO_INCREMENT,
  nombre_canal varchar(100) NOT NULL,
  costo_asociado_pct decimal(5,2) DEFAULT '0.00',
  PRIMARY KEY (id_canal),
  UNIQUE KEY nombre_canal (nombre_canal)
)

CREATE TABLE lookup_reglas_precios (
  id_regla int NOT NULL AUTO_INCREMENT,
  cant_huespedes_min smallint NOT NULL,
  cant_huespedes_max smallint NOT NULL,
  precio_noche_usd decimal(10,2) NOT NULL,
  fecha_inicio_vigencia date NOT NULL,
  fecha_fin_vigencia date DEFAULT NULL,
  PRIMARY KEY (id_regla)
)

CREATE TABLE dim_calendario (
  fecha date NOT NULL,
  dia_semana enum('lunes','martes','miercoles','jueves','viernes','sabado','domingo') NOT NULL,
  dia_del_anio smallint NOT NULL,
  es_finde tinyint(1) NOT NULL,
  es_feriado tinyint(1) NOT NULL DEFAULT '0',
  nombre_feriado varchar(100) DEFAULT NULL,
  mes smallint NOT NULL,
  nombre_mes varchar(20) NOT NULL,
  trimestre smallint NOT NULL,
  anio smallint NOT NULL,
  temporada varchar(50) DEFAULT NULL,
  PRIMARY KEY (fecha)
)

CREATE TABLE fact_reservas (
  id_reserva int NOT NULL AUTO_INCREMENT,
  fecha_reserva_fk date NOT NULL,
  fecha_checkin_fk date NOT NULL,
  fecha_checkout_fk date NOT NULL,
  id_canal_fk int NOT NULL,
  cant_huespedes smallint NOT NULL,
  noches_estadia smallint NOT NULL,
  estado_reserva enum('Confirmada','Realizada','Cancelada','Pendiente') NOT NULL,
  nombre_huesped_ref varchar(255) DEFAULT NULL,
precio_noche_cotizado_usd decimal(10,2) NOT NULL,
  precio_total_cotizado_usd decimal(10,2) NOT NULL,
  monto_anticipo_usd decimal(10,2) NOT NULL,
  monto_saldo_usd decimal(10,2) NOT NULL,
  
  pago_anticipo_ars decimal(10,2) DEFAULT NULL,
  tipo_cambio_anticipo decimal(10,3) DEFAULT NULL,
  
  pago_saldo_ars decimal(10,2) DEFAULT NULL,
  tipo_cambio_saldo decimal(10,3) DEFAULT NULL,
  
  comision_canal_usd decimal(10,2) DEFAULT '0.00',
  reserva_por_adv tinyint NOT NULL DEFAULT '0',
  
  PRIMARY KEY (id_reserva),
  KEY idx_checkin (fecha_checkin_fk),
  KEY idx_canal (id_canal_fk),
  CONSTRAINT fact_reservas_ibfk_1 FOREIGN KEY (fecha_reserva_fk) REFERENCES dim_calendario (fecha),
  CONSTRAINT fact_reservas_ibfk_2 FOREIGN KEY (fecha_checkin_fk) REFERENCES dim_calendario (fecha),
  CONSTRAINT fact_reservas_ibfk_3 FOREIGN KEY (fecha_checkout_fk) REFERENCES dim_calendario (fecha),
  CONSTRAINT fact_reservas_ibfk_4 FOREIGN KEY (id_canal_fk) REFERENCES dim_canales (id_canal)
)

CREATE TABLE fact_costos (
  id_costo int NOT NULL AUTO_INCREMENT,
  fecha_costo_fk date NOT NULL,
  id_reserva_fk int DEFAULT NULL,
  tipo_costo enum('Limpieza','Lavanderia','Servicios','Mantenimiento','Insumos','Otro') NOT NULL,
  descripcion_costo varchar(255) DEFAULT NULL,
  monto_costo_ars decimal(10,2) NOT NULL,
  PRIMARY KEY (id_costo),
  KEY fecha_costo_fk (fecha_costo_fk),
  KEY id_reserva_fk (id_reserva_fk),
  CONSTRAINT fact_costos_ibfk_1 FOREIGN KEY (fecha_costo_fk) REFERENCES dim_calendario (fecha),
  CONSTRAINT fact_costos_ibfk_2 FOREIGN KEY (id_reserva_fk) REFERENCES fact_reservas (id_reserva)
)


DELIMITER ;;

CREATE TRIGGER trg_reservas_before_insert_completo BEFORE INSERT ON fact_reservas FOR EACH ROW BEGIN
    DECLARE v_comision_pct DECIMAL(5, 2) DEFAULT 0.00;
    DECLARE v_noches INT;

    SET v_noches = DATEDIFF(NEW.fecha_checkout_fk, NEW.fecha_checkin_fk);
    SET NEW.noches_estadia = v_noches;

    IF v_noches <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ERROR: La fecha de Check-out debe ser posterior a la de Check-in.';
    END IF;

    SET NEW.precio_noche_cotizado_usd = NEW.precio_total_cotizado_usd / v_noches;
    SET NEW.monto_anticipo_usd = NEW.precio_total_cotizado_usd * 0.30; -- 
    SET NEW.monto_saldo_usd = NEW.precio_total_cotizado_usd * 0.70;    -- 

    SELECT costo_asociado_pct INTO v_comision_pct FROM dim_canales WHERE id_canal = NEW.id_canal_fk;
    SET NEW.comision_canal_usd = NEW.precio_total_cotizado_usd * (COALESCE(v_comision_pct, 0.00) / 100.00);

    IF NEW.tipo_cambio_anticipo IS NOT NULL THEN
        SET NEW.pago_anticipo_ars = NEW.tipo_cambio_anticipo * NEW.monto_anticipo_usd;
    END IF;
END ;;

CREATE TRIGGER trg_reservas_before_update_calc_ars BEFORE UPDATE ON fact_reservas FOR EACH ROW BEGIN
    IF NEW.tipo_cambio_anticipo IS NOT NULL AND (OLD.tipo_cambio_anticipo IS NULL OR NEW.tipo_cambio_anticipo <> OLD.tipo_cambio_anticipo) THEN
        SET NEW.pago_anticipo_ars = NEW.tipo_cambio_anticipo * NEW.monto_anticipo_usd;
    END IF;
    
    IF NEW.tipo_cambio_saldo IS NOT NULL AND (OLD.tipo_cambio_saldo IS NULL OR NEW.tipo_cambio_saldo <> OLD.tipo_cambio_saldo) THEN
        SET NEW.pago_saldo_ars = NEW.tipo_cambio_saldo * NEW.monto_saldo_usd;
    END IF;
END ;;

CREATE PROCEDURE sp_poblar_dim_calendario(IN p_fecha_inicio DATE, IN p_fecha_fin DATE)
BEGIN
    DECLARE v_fecha_actual DATE DEFAULT p_fecha_inicio;
    
    WHILE v_fecha_actual <= p_fecha_fin DO
        INSERT INTO dim_calendario (fecha, dia_semana, dia_del_anio, es_finde, mes, nombre_mes, trimestre, anio, temporada)
        VALUES (
            v_fecha_actual,
            CASE DAYOFWEEK(v_fecha_actual) WHEN 1 THEN 'domingo' WHEN 2 THEN 'lunes' WHEN 3 THEN 'martes' WHEN 4 THEN 'miercoles' WHEN 5 THEN 'jueves' WHEN 6 THEN 'viernes' WHEN 7 THEN 'sabado' END,
            DAYOFYEAR(v_fecha_actual),
            CASE WHEN DAYOFWEEK(v_fecha_actual) IN (1, 7) THEN 1 ELSE 0 END,
            MONTH(v_fecha_actual),
            MONTHNAME(v_fecha_actual),
            QUARTER(v_fecha_actual),
            YEAR(v_fecha_actual),
            CASE WHEN MONTH(v_fecha_actual) IN (1, 2, 12) THEN 'Alta (Verano)' WHEN MONTH(v_fecha_actual) = 7 THEN 'Media (Invierno)' ELSE 'Baja' END
        );
        SET v_fecha_actual = DATE_ADD(v_fecha_actual, INTERVAL 1 DAY);
    END WHILE;
END ;;

DELIMITER ;
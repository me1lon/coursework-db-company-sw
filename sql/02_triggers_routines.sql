USE `company_sw`;

DELIMITER ;;

CREATE TRIGGER `korystuvachprogram_BI`
BEFORE INSERT ON `korystuvachprogram`
FOR EACH ROW
BEGIN
  IF NEW.`DataPochatku` IS NULL THEN
    SET NEW.`DataPochatku` = CURDATE();
  END IF;
  IF NEW.`DataZakinchennya` IS NOT NULL AND NEW.`DataZakinchennya` < NEW.`DataPochatku` THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Дата завершення не може бути ранішою за дату початку';
  END IF;
END;;

CREATE TRIGGER `korystuvachprogram_BU`
BEFORE UPDATE ON `korystuvachprogram`
FOR EACH ROW
BEGIN
  IF NEW.`DataZakinchennya` IS NOT NULL AND NEW.`DataZakinchennya` < NEW.`DataPochatku` THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Дата завершення не може бути ранішою за дату початку';
  END IF;
END;;

CREATE TRIGGER `korystuvachprogram_AI`
AFTER INSERT ON `korystuvachprogram`
FOR EACH ROW
BEGIN
  INSERT INTO `kp_log` (`kodKorystuvacha`, `kodProgramy`, `DataPochatku`, `DataZakinchennya`, `modifiedtime`, `action_type`)
  VALUES (NEW.`kodKorystuvacha`, NEW.`kodProgramy`, NEW.`DataPochatku`, NEW.`DataZakinchennya`, NOW(), 'INSERT');
END;;

CREATE TRIGGER `korystuvachprogram_AU`
AFTER UPDATE ON `korystuvachprogram`
FOR EACH ROW
BEGIN
  INSERT INTO `kp_log` (`kodKorystuvacha`, `kodProgramy`, `DataPochatku`, `DataZakinchennya`, `modifiedtime`, `action_type`)
  VALUES (NEW.`kodKorystuvacha`, NEW.`kodProgramy`, NEW.`DataPochatku`, NEW.`DataZakinchennya`, NOW(), 'UPDATE');
END;;

CREATE TRIGGER `korystuvachprogram_AD`
AFTER DELETE ON `korystuvachprogram`
FOR EACH ROW
BEGIN
  INSERT INTO `kp_log` (`kodKorystuvacha`, `kodProgramy`, `DataPochatku`, `DataZakinchennya`, `modifiedtime`, `action_type`)
  VALUES (OLD.`kodKorystuvacha`, OLD.`kodProgramy`, OLD.`DataPochatku`, OLD.`DataZakinchennya`, NOW(), 'DELETE');
END;;

CREATE TRIGGER `systemnyyblok_BI`
BEFORE INSERT ON `systemnyyblok`
FOR EACH ROW
BEGIN
  IF NEW.`DataZavershHarantiyi` IS NOT NULL AND NEW.`DataZavershHarantiyi` < NEW.`DataPokupky` THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Дата завершення гарантії не може бути меншою за дату покупки';
  END IF;
END;;

CREATE PROCEDURE `Insert_KP_LOG`(
  IN `p_kodKorystuvacha` SMALLINT UNSIGNED,
  IN `p_kodProgramy` SMALLINT UNSIGNED,
  IN `p_action` VARCHAR(20)
)
BEGIN
  DECLARE v_DataPochatku DATE;
  DECLARE v_DataZakinchennya DATE;
  SELECT `DataPochatku`, `DataZakinchennya`
  INTO v_DataPochatku, v_DataZakinchennya
  FROM `korystuvachprogram`
  WHERE `kodKorystuvacha` = p_kodKorystuvacha
    AND `kodProgramy` = p_kodProgramy;
  INSERT INTO `kp_log` (`kodKorystuvacha`, `kodProgramy`, `DataPochatku`, `DataZakinchennya`, `modifiedtime`, `action_type`)
  VALUES (p_kodKorystuvacha, p_kodProgramy, v_DataPochatku, v_DataZakinchennya, NOW(), p_action);
END;;

CREATE PROCEDURE `Assign_Software_To_User`(
  IN `p_kodKorystuvacha` SMALLINT UNSIGNED,
  IN `p_kodProgramy` SMALLINT UNSIGNED,
  IN `p_DataPochatku` DATE
)
BEGIN
  INSERT INTO `korystuvachprogram` (`kodKorystuvacha`, `kodProgramy`, `DataPochatku`, `DataZakinchennya`)
  VALUES (p_kodKorystuvacha, p_kodProgramy, p_DataPochatku, NULL)
  ON DUPLICATE KEY UPDATE
    `DataPochatku` = p_DataPochatku,
    `DataZakinchennya` = NULL;
END;;

CREATE FUNCTION `Count_Active_Programs`(`p_kodKorystuvacha` SMALLINT UNSIGNED)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
  DECLARE v_count INT DEFAULT 0;
  SELECT COUNT(*)
  INTO v_count
  FROM `korystuvachprogram`
  WHERE `kodKorystuvacha` = p_kodKorystuvacha
    AND (`DataZakinchennya` IS NULL OR `DataZakinchennya` >= CURDATE());
  RETURN v_count;
END;;

CREATE PROCEDURE `license_encrypt`(IN `enc_key` VARCHAR(50))
BEGIN
  UPDATE `os`
  SET `litsenziya` = HEX(AES_ENCRYPT(`litsenziya`, enc_key));
END;;

CREATE PROCEDURE `license_decrypt`(IN `enc_key` VARCHAR(50))
BEGIN
  UPDATE `os`
  SET `litsenziya` = CAST(AES_DECRYPT(UNHEX(`litsenziya`), enc_key) AS CHAR);
END;;

DELIMITER ;

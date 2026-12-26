CREATE DATABASE IF NOT EXISTS `company_sw`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE `company_sw`;

CREATE TABLE IF NOT EXISTS `korystuvach` (
  `kodKorystuvacha` SMALLINT UNSIGNED NOT NULL,
  `PIB` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`kodKorystuvacha`),
  INDEX `idx_pib` (`PIB`) USING BTREE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `os` (
  `kodOS` TINYINT UNSIGNED NOT NULL,
  `nazvaOS` VARCHAR(60) NOT NULL,
  `litsenziya` VARCHAR(255) NOT NULL,
  `DataPochatkuLitsenziyi` DATE NOT NULL,
  `DataZavershennyaLits` DATE NOT NULL,
  PRIMARY KEY (`kodOS`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `serverbd` (
  `kodServeraBD` TINYINT UNSIGNED NOT NULL,
  `NazvaServera` VARCHAR(60) NOT NULL,
  `litsenziya` VARCHAR(255) NOT NULL,
  `DataPochatkuLitsenziyi` DATE NOT NULL,
  `DataZavershennyaLits` DATE NOT NULL,
  PRIMARY KEY (`kodServeraBD`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `bd` (
  `kodBD` SMALLINT UNSIGNED NOT NULL,
  `NazvaBD` VARCHAR(60) NOT NULL,
  `kodServeraBD` TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (`kodBD`),
  CONSTRAINT `fk_bd_serverbd` FOREIGN KEY (`kodServeraBD`) REFERENCES `serverbd` (`kodServeraBD`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `programa` (
  `kodProgramy` SMALLINT UNSIGNED NOT NULL,
  `NazvaProgramy` VARCHAR(80) NOT NULL,
  PRIMARY KEY (`kodProgramy`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `systemnyyblok` (
  `kodSB` SMALLINT UNSIGNED NOT NULL,
  `NazvaSystemnohoBloka` VARCHAR(60) NOT NULL,
  `nomer` VARCHAR(30) NOT NULL,
  `DataPokupky` DATE NOT NULL,
  `DataZavershHarantiyi` DATE DEFAULT NULL,
  `kodOS` TINYINT UNSIGNED NOT NULL,
  `kodServeraBD` TINYINT UNSIGNED DEFAULT NULL,
  PRIMARY KEY (`kodSB`),
  UNIQUE INDEX `uq_sb_nomer` (`nomer`) USING BTREE,
  CONSTRAINT `fk_sb_os` FOREIGN KEY (`kodOS`) REFERENCES `os` (`kodOS`),
  CONSTRAINT `fk_sb_serverbd` FOREIGN KEY (`kodServeraBD`) REFERENCES `serverbd` (`kodServeraBD`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `korystuvachprogram` (
  `kodKorystuvacha` SMALLINT UNSIGNED NOT NULL,
  `kodProgramy` SMALLINT UNSIGNED NOT NULL,
  `DataPochatku` DATE NOT NULL,
  `DataZakinchennya` DATE DEFAULT NULL,
  PRIMARY KEY (`kodKorystuvacha`, `kodProgramy`),
  INDEX `idx_usage_period` (`DataPochatku` ASC, `DataZakinchennya` ASC) USING BTREE,
  CONSTRAINT `fk_kp_korystuvach` FOREIGN KEY (`kodKorystuvacha`) REFERENCES `korystuvach` (`kodKorystuvacha`),
  CONSTRAINT `fk_kp_programa` FOREIGN KEY (`kodProgramy`) REFERENCES `programa` (`kodProgramy`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `programabd` (
  `kodBD` SMALLINT UNSIGNED NOT NULL,
  `kodProgramy` SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (`kodBD`, `kodProgramy`),
  CONSTRAINT `fk_pbd_bd` FOREIGN KEY (`kodBD`) REFERENCES `bd` (`kodBD`),
  CONSTRAINT `fk_pbd_programa` FOREIGN KEY (`kodProgramy`) REFERENCES `programa` (`kodProgramy`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `programasb` (
  `kodProgramy` SMALLINT UNSIGNED NOT NULL,
  `kodSB` SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (`kodProgramy`, `kodSB`),
  CONSTRAINT `fk_psb_programa` FOREIGN KEY (`kodProgramy`) REFERENCES `programa` (`kodProgramy`),
  CONSTRAINT `fk_psb_sb` FOREIGN KEY (`kodSB`) REFERENCES `systemnyyblok` (`kodSB`)
) ENGINE=InnoDB;

-- Секціонована таблиця (горизонтальна кластеризація)
CREATE TABLE IF NOT EXISTS `korystuvachprogram_pt` (
  `kodKorystuvacha` SMALLINT UNSIGNED NOT NULL,
  `kodProgramy` SMALLINT UNSIGNED NOT NULL,
  `DataPochatku` DATE NOT NULL,
  `DataZakinchennya` DATE DEFAULT NULL,
  PRIMARY KEY (`kodKorystuvacha`, `kodProgramy`)
) PARTITION BY RANGE (`kodKorystuvacha`) (
  PARTITION p0 VALUES LESS THAN (350),
  PARTITION p1 VALUES LESS THAN (700),
  PARTITION p2 VALUES LESS THAN (1001)
);

-- Журнал реєстрації змін
CREATE TABLE IF NOT EXISTS `kp_log` (
  `KP_Log_ID` INT NOT NULL AUTO_INCREMENT,
  `kodKorystuvacha` SMALLINT UNSIGNED NOT NULL,
  `kodProgramy` SMALLINT UNSIGNED NOT NULL,
  `DataPochatku` DATE DEFAULT NULL,
  `DataZakinchennya` DATE DEFAULT NULL,
  `modifiedtime` DATETIME NOT NULL,
  `action_type` VARCHAR(20) NOT NULL,
  PRIMARY KEY (`KP_Log_ID`),
  KEY `fk_KP_Log_KorystuvachProgram` (`kodKorystuvacha`, `kodProgramy`),
  CONSTRAINT `fk_KP_Log_KorystuvachProgram`
    FOREIGN KEY (`kodKorystuvacha`, `kodProgramy`)
    REFERENCES `korystuvachprogram` (`kodKorystuvacha`, `kodProgramy`)
) ENGINE=InnoDB;

-- Представлення (VIEW)
CREATE OR REPLACE VIEW `user_software_view` AS
SELECT
  `korystuvach`.`PIB`,
  `programa`.`NazvaProgramy`,
  `korystuvachprogram`.`DataPochatku`,
  `korystuvachprogram`.`DataZakinchennya`,
  `systemnyyblok`.`NazvaSystemnohoBloka`,
  `systemnyyblok`.`nomer`,
  `os`.`nazvaOS`
FROM `korystuvachprogram`
INNER JOIN `korystuvach` ON `korystuvach`.`kodKorystuvacha` = `korystuvachprogram`.`kodKorystuvacha`
INNER JOIN `programa` ON `programa`.`kodProgramy` = `korystuvachprogram`.`kodProgramy`
INNER JOIN `programasb` ON `programasb`.`kodProgramy` = `programa`.`kodProgramy`
INNER JOIN `systemnyyblok` ON `systemnyyblok`.`kodSB` = `programasb`.`kodSB`
INNER JOIN `os` ON `os`.`kodOS` = `systemnyyblok`.`kodOS`;

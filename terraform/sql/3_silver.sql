-- CAPA SILVER: datos limpios y tipados. La llenan los data flows df_silver_* de Data Factory.
-- Las claves primarias garantizan que no queden duplicados despues de la limpieza.
-- La tabla de cuarentena silver.quarantine_results viene del modelo del docente (4_capa_gold_parte1.sql).

IF OBJECT_ID(N'silver.circuits', N'U') IS NULL
CREATE TABLE silver.circuits (
    circuit_id    INT           NOT NULL PRIMARY KEY,
    circuit_ref   VARCHAR(60)   NOT NULL,
    circuit_name  VARCHAR(120)  NOT NULL,
    [location]    VARCHAR(80)   NOT NULL,
    country       VARCHAR(60)   NOT NULL,
    latitude      DECIMAL(9,6)  NULL,
    longitude     DECIMAL(9,6)  NULL,
    altitude_m    INT           NULL
);
GO

IF OBJECT_ID(N'silver.constructors', N'U') IS NULL
CREATE TABLE silver.constructors (
    constructor_id    INT           NOT NULL PRIMARY KEY,
    constructor_ref   VARCHAR(60)   NOT NULL,
    constructor_name  VARCHAR(100)  NOT NULL,
    nationality       VARCHAR(60)   NOT NULL
);
GO

IF OBJECT_ID(N'silver.drivers', N'U') IS NULL
CREATE TABLE silver.drivers (
    driver_id         INT           NOT NULL PRIMARY KEY,
    driver_ref        VARCHAR(60)   NOT NULL,
    permanent_number  SMALLINT      NULL,
    driver_code       CHAR(3)       NULL,
    forename          NVARCHAR(60)  NOT NULL,
    surname           NVARCHAR(60)  NOT NULL,
    dob               DATE          NULL,
    nationality       VARCHAR(60)   NOT NULL
);
GO

IF OBJECT_ID(N'silver.races', N'U') IS NULL
CREATE TABLE silver.races (
    race_id        INT           NOT NULL PRIMARY KEY,
    season_year    SMALLINT      NOT NULL,
    round_number   TINYINT       NOT NULL,
    circuit_id     INT           NOT NULL,
    race_name      VARCHAR(120)  NOT NULL,
    race_date      DATE          NOT NULL,
    race_time_utc  VARCHAR(8)    NULL
);
GO

IF OBJECT_ID(N'silver.status', N'U') IS NULL
CREATE TABLE silver.status (
    status_id           INT          NOT NULL PRIMARY KEY,
    status_description  VARCHAR(80)  NOT NULL
);
GO

IF OBJECT_ID(N'silver.results', N'U') IS NULL
CREATE TABLE silver.results (
    result_id              INT           NOT NULL PRIMARY KEY,
    race_id                INT           NOT NULL,
    driver_id              INT           NOT NULL,
    constructor_id         INT           NOT NULL,
    car_number             SMALLINT      NULL,
    grid                   SMALLINT      NOT NULL,
    position               SMALLINT      NULL,
    position_text          VARCHAR(5)    NOT NULL,
    position_order         SMALLINT      NOT NULL,
    points                 DECIMAL(6,2)  NOT NULL,
    laps                   SMALLINT      NOT NULL,
    race_time_ms           BIGINT        NULL,
    fastest_lap            SMALLINT      NULL,
    fastest_lap_rank       SMALLINT      NULL,
    fastest_lap_ms         INT           NULL,
    fastest_lap_speed_kph  DECIMAL(6,3)  NULL,
    status_id              INT           NOT NULL
);
GO

IF OBJECT_ID(N'silver.sprint_results', N'U') IS NULL
CREATE TABLE silver.sprint_results (
    sprint_result_id  INT           NOT NULL PRIMARY KEY,
    race_id           INT           NOT NULL,
    driver_id         INT           NOT NULL,
    constructor_id    INT           NOT NULL,
    car_number        SMALLINT      NULL,
    grid              SMALLINT      NOT NULL,
    position          SMALLINT      NULL,
    position_order    SMALLINT      NOT NULL,
    points            DECIMAL(6,2)  NOT NULL,
    laps              SMALLINT      NOT NULL,
    sprint_time_ms    BIGINT        NULL,
    fastest_lap_ms    INT           NULL,
    status_id         INT           NOT NULL
);
GO

IF OBJECT_ID(N'silver.qualifying', N'U') IS NULL
CREATE TABLE silver.qualifying (
    qualify_id           INT       NOT NULL PRIMARY KEY,
    race_id              INT       NOT NULL,
    driver_id            INT       NOT NULL,
    constructor_id       INT       NOT NULL,
    car_number           SMALLINT  NULL,
    qualifying_position  SMALLINT  NOT NULL,
    q1_ms                INT       NULL,
    q2_ms                INT       NULL,
    q3_ms                INT       NULL
);
GO

IF OBJECT_ID(N'silver.pit_stops', N'U') IS NULL
CREATE TABLE silver.pit_stops (
    race_id      INT       NOT NULL,
    driver_id    INT       NOT NULL,
    stop_number  TINYINT   NOT NULL,
    lap_number   SMALLINT  NOT NULL,
    duration_ms  INT       NOT NULL,
    CONSTRAINT pk_silver_pit_stops PRIMARY KEY (race_id, driver_id, stop_number)
);
GO

IF OBJECT_ID(N'silver.lap_times', N'U') IS NULL
CREATE TABLE silver.lap_times (
    race_id       INT       NOT NULL,
    driver_id     INT       NOT NULL,
    lap_number    SMALLINT  NOT NULL,
    lap_position  SMALLINT  NOT NULL,
    lap_time_ms   INT       NOT NULL,
    CONSTRAINT pk_silver_lap_times PRIMARY KEY (race_id, driver_id, lap_number)
);
GO

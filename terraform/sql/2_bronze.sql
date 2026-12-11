-- CAPA BRONZE: copia fiel de los CSV de la capa RAW (solo los 10 archivos que usa el modelo Gold).
-- Todo es texto (NVARCHAR): aqui no se limpia nada; la limpieza ocurre en los data flows de Silver.
-- Los nombres de columna son iguales al encabezado del CSV para que la actividad Copiar mapee sola.
-- No se cargan: seasons, constructor_results, constructor_standings, driver_standings (no los usa el modelo).

IF OBJECT_ID(N'bronze.circuits', N'U') IS NULL
CREATE TABLE bronze.circuits (
    [circuitId] NVARCHAR(100) NULL,
    [circuitRef] NVARCHAR(100) NULL,
    [name] NVARCHAR(100) NULL,
    [location] NVARCHAR(100) NULL,
    [country] NVARCHAR(100) NULL,
    [lat] NVARCHAR(100) NULL,
    [lng] NVARCHAR(100) NULL,
    [alt] NVARCHAR(100) NULL,
    [url] NVARCHAR(400) NULL
);
GO

IF OBJECT_ID(N'bronze.constructors', N'U') IS NULL
CREATE TABLE bronze.constructors (
    [constructorId] NVARCHAR(100) NULL,
    [constructorRef] NVARCHAR(100) NULL,
    [name] NVARCHAR(100) NULL,
    [nationality] NVARCHAR(100) NULL,
    [url] NVARCHAR(400) NULL
);
GO

IF OBJECT_ID(N'bronze.drivers', N'U') IS NULL
CREATE TABLE bronze.drivers (
    [driverId] NVARCHAR(100) NULL,
    [driverRef] NVARCHAR(100) NULL,
    [number] NVARCHAR(100) NULL,
    [code] NVARCHAR(100) NULL,
    [forename] NVARCHAR(100) NULL,
    [surname] NVARCHAR(100) NULL,
    [dob] NVARCHAR(100) NULL,
    [nationality] NVARCHAR(100) NULL,
    [url] NVARCHAR(400) NULL
);
GO

IF OBJECT_ID(N'bronze.races', N'U') IS NULL
CREATE TABLE bronze.races (
    [raceId] NVARCHAR(100) NULL,
    [year] NVARCHAR(100) NULL,
    [round] NVARCHAR(100) NULL,
    [circuitId] NVARCHAR(100) NULL,
    [name] NVARCHAR(100) NULL,
    [date] NVARCHAR(100) NULL,
    [time] NVARCHAR(100) NULL,
    [url] NVARCHAR(400) NULL,
    [fp1_date] NVARCHAR(100) NULL,
    [fp1_time] NVARCHAR(100) NULL,
    [fp2_date] NVARCHAR(100) NULL,
    [fp2_time] NVARCHAR(100) NULL,
    [fp3_date] NVARCHAR(100) NULL,
    [fp3_time] NVARCHAR(100) NULL,
    [quali_date] NVARCHAR(100) NULL,
    [quali_time] NVARCHAR(100) NULL,
    [sprint_date] NVARCHAR(100) NULL,
    [sprint_time] NVARCHAR(100) NULL
);
GO

IF OBJECT_ID(N'bronze.status', N'U') IS NULL
CREATE TABLE bronze.status (
    [statusId] NVARCHAR(100) NULL,
    [status] NVARCHAR(100) NULL
);
GO

IF OBJECT_ID(N'bronze.results', N'U') IS NULL
CREATE TABLE bronze.results (
    [resultId] NVARCHAR(100) NULL,
    [raceId] NVARCHAR(100) NULL,
    [driverId] NVARCHAR(100) NULL,
    [constructorId] NVARCHAR(100) NULL,
    [number] NVARCHAR(100) NULL,
    [grid] NVARCHAR(100) NULL,
    [position] NVARCHAR(100) NULL,
    [positionText] NVARCHAR(100) NULL,
    [positionOrder] NVARCHAR(100) NULL,
    [points] NVARCHAR(100) NULL,
    [laps] NVARCHAR(100) NULL,
    [time] NVARCHAR(100) NULL,
    [milliseconds] NVARCHAR(100) NULL,
    [fastestLap] NVARCHAR(100) NULL,
    [rank] NVARCHAR(100) NULL,
    [fastestLapTime] NVARCHAR(100) NULL,
    [fastestLapSpeed] NVARCHAR(100) NULL,
    [statusId] NVARCHAR(100) NULL
);
GO

IF OBJECT_ID(N'bronze.sprint_results', N'U') IS NULL
CREATE TABLE bronze.sprint_results (
    [resultId] NVARCHAR(100) NULL,
    [raceId] NVARCHAR(100) NULL,
    [driverId] NVARCHAR(100) NULL,
    [constructorId] NVARCHAR(100) NULL,
    [number] NVARCHAR(100) NULL,
    [grid] NVARCHAR(100) NULL,
    [position] NVARCHAR(100) NULL,
    [positionText] NVARCHAR(100) NULL,
    [positionOrder] NVARCHAR(100) NULL,
    [points] NVARCHAR(100) NULL,
    [laps] NVARCHAR(100) NULL,
    [time] NVARCHAR(100) NULL,
    [milliseconds] NVARCHAR(100) NULL,
    [fastestLap] NVARCHAR(100) NULL,
    [fastestLapTime] NVARCHAR(100) NULL,
    [statusId] NVARCHAR(100) NULL
);
GO

IF OBJECT_ID(N'bronze.qualifying', N'U') IS NULL
CREATE TABLE bronze.qualifying (
    [qualifyId] NVARCHAR(100) NULL,
    [raceId] NVARCHAR(100) NULL,
    [driverId] NVARCHAR(100) NULL,
    [constructorId] NVARCHAR(100) NULL,
    [number] NVARCHAR(100) NULL,
    [position] NVARCHAR(100) NULL,
    [q1] NVARCHAR(100) NULL,
    [q2] NVARCHAR(100) NULL,
    [q3] NVARCHAR(100) NULL
);
GO

IF OBJECT_ID(N'bronze.pit_stops', N'U') IS NULL
CREATE TABLE bronze.pit_stops (
    [raceId] NVARCHAR(100) NULL,
    [driverId] NVARCHAR(100) NULL,
    [stop] NVARCHAR(100) NULL,
    [lap] NVARCHAR(100) NULL,
    [time] NVARCHAR(100) NULL,
    [duration] NVARCHAR(100) NULL,
    [milliseconds] NVARCHAR(100) NULL
);
GO

IF OBJECT_ID(N'bronze.lap_times', N'U') IS NULL
CREATE TABLE bronze.lap_times (
    [raceId] NVARCHAR(100) NULL,
    [driverId] NVARCHAR(100) NULL,
    [lap] NVARCHAR(100) NULL,
    [position] NVARCHAR(100) NULL,
    [time] NVARCHAR(100) NULL,
    [milliseconds] NVARCHAR(100) NULL
);
GO

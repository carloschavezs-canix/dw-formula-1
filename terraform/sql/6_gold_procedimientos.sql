-- Procedimiento que usa el pipeline pl_03_silver_a_gold ANTES de los data flows.
-- Vacia la capa Gold respetando las llaves foraneas (primero hechos, despues dimensiones)
-- y reinicia los IDENTITY para que las llaves subrogadas empiecen en 1 en cada carga.
-- No transforma datos: toda la logica de carga esta en los data flows df_gold_*.
CREATE OR ALTER PROCEDURE gold.sp_vaciar_gold
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM gold.fact_lap_times;
    DELETE FROM gold.fact_sprint_results;
    DELETE FROM gold.fact_qualifying;
    DELETE FROM gold.fact_pit_stops;
    DELETE FROM gold.fact_race_results;

    DELETE FROM gold.dim_status;
    DELETE FROM gold.dim_circuit;
    DELETE FROM gold.dim_constructor;
    DELETE FROM gold.dim_driver;
    DELETE FROM gold.dim_race;
    DELETE FROM gold.dim_date;

    -- Reinicia IDENTITY solo en tablas que ya tuvieron filas (si nunca tuvieron, el
    -- primer valor ya es 1; un RESEED 0 en ese caso haria que empiecen en 0).
    DECLARE @tabla NVARCHAR(300), @sql NVARCHAR(600);
    DECLARE c CURSOR LOCAL FAST_FORWARD FOR
        SELECT QUOTENAME(s.name) + '.' + QUOTENAME(t.name)
        FROM sys.identity_columns ic
        JOIN sys.tables  t ON t.object_id = ic.object_id
        JOIN sys.schemas s ON s.schema_id = t.schema_id
        WHERE s.name = 'gold' AND ic.last_value IS NOT NULL;
    OPEN c;
    FETCH NEXT FROM c INTO @tabla;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @sql = N'DBCC CHECKIDENT (''' + @tabla + N''', RESEED, 0) WITH NO_INFOMSGS;';
        EXEC sp_executesql @sql;
        FETCH NEXT FROM c INTO @tabla;
    END;
    CLOSE c;
    DEALLOCATE c;
END;
GO

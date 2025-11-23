
-- EJECUCIÓN:
-- 1. Ejecutar primero: DDL_Monedas.sql
-- 2. Ejecutar segundo: DML_Monedas.sql  
-- 3. Ejecutar tercero: SP_GestionCambios.sql
-- 4. Ejecutar Main_Ejecucion.sql

DO $$
BEGIN
    RAISE NOTICE '=========================================';
    RAISE NOTICE 'EXAMEN 4 - PROGRAMACIÓN DECLARATIVA';
    RAISE NOTICE 'SOLUCIÓN: GESTIÓN DE CAMBIOS DE MONEDAS';
    RAISE NOTICE '=========================================';
    RAISE NOTICE 'Iniciando ejecución...';
END $$;

--EJECUTAR PROCEDIMIENTO PRINCIPAL
SELECT sp_alimentar_cambios_ultimos_2_meses();

--VERIFICACIÓN DE RESULTADOS
DO $$
BEGIN
    RAISE NOTICE '=========================================';
    RAISE NOTICE 'VERIFICACIÓN DE RESULTADOS';
    RAISE NOTICE '=========================================';
END $$;

-- Verificar monedas totales en el sistema
SELECT 'TODAS LAS MONEDAS EN EL SISTEMA:' as informe;
SELECT 
    Id,
    Sigla,
    Moneda,
    Simbolo,
    Emisor
FROM Moneda 
ORDER BY Id;

-- Verificar total de cambios por moneda
SELECT 'TOTAL DE CAMBIOS POR MONEDA:' as informe;
SELECT 
    m.Sigla,
    m.Moneda,
    COUNT(cm.Id) as total_cambios,
    MIN(cm.Fecha) as fecha_inicio,
    MAX(cm.Fecha) as fecha_fin
FROM CambioMoneda cm
JOIN Moneda m ON cm.IdMoneda = m.Id
GROUP BY m.Sigla, m.Moneda
ORDER BY m.Sigla;

-- Mostrar últimos 5 cambios de cada moneda (solo las 4 monedas del examen)
SELECT 'ÚLTIMOS 5 CAMBIOS - MONEDAS DEL EXAMEN:' as informe;
WITH RankedChanges AS (
    SELECT 
        m.Sigla,
        m.Moneda,
        cm.Fecha,
        cm.Cambio,
        ROW_NUMBER() OVER (PARTITION BY m.Sigla ORDER BY cm.Fecha DESC) as row_num
    FROM CambioMoneda cm
    JOIN Moneda m ON cm.IdMoneda = m.Id
    WHERE m.Sigla IN ('USD', 'EUR', 'GBP', 'JPY')
)
SELECT 
    Sigla as "Moneda",
    Moneda as "Nombre",
    Fecha as "Fecha",
    Cambio as "Tipo de Cambio"
FROM RankedChanges
WHERE row_num <= 5
ORDER BY Sigla, Fecha DESC;

-- Resumen final
DO $$
DECLARE
    total_monedas INT;
    total_cambios INT;
    monedas_examen INT;
BEGIN
    -- Contar monedas totales
    SELECT COUNT(*) INTO total_monedas FROM Moneda;
    
    -- Contar cambios totales
    SELECT COUNT(*) INTO total_cambios FROM CambioMoneda;
    
    -- Contar monedas del examen
    SELECT COUNT(*) INTO monedas_examen 
    FROM Moneda 
    WHERE Sigla IN ('USD', 'EUR', 'GBP', 'JPY');
    
    RAISE NOTICE '=========================================';
    RAISE NOTICE 'RESUMEN FINAL';
    RAISE NOTICE '=========================================';
    RAISE NOTICE 'Monedas totales en sistema: %', total_monedas;
    RAISE NOTICE 'Monedas del examen procesadas: %', monedas_examen;
    RAISE NOTICE 'Total de cambios registrados: %', total_cambios;
    RAISE NOTICE 'Período cubierto: últimos 2 meses';
    RAISE NOTICE 'Ejecución completada satisfactoriamente';
    RAISE NOTICE '=========================================';
END $$;

-- Función para agregar o actualizar cambios de moneda
CREATE OR REPLACE FUNCTION sp_actualizar_cambio_moneda(
    p_sigla_moneda VARCHAR(5),
    p_fecha DATE,
    p_cambio FLOAT,
    p_nombre_moneda VARCHAR(100) DEFAULT NULL,
    p_simbolo VARCHAR(5) DEFAULT NULL,
    p_emisor VARCHAR(100) DEFAULT NULL
)
RETURNS VOID AS $$
DECLARE
    v_id_moneda INT;
    v_cambio_existe BOOLEAN;
BEGIN
    -- Validar si la moneda existe
    SELECT Id INTO v_id_moneda
    FROM Moneda 
    WHERE Sigla = p_sigla_moneda;
    
    -- Si la moneda no existe, agregarla
    IF v_id_moneda IS NULL THEN
        -- Obtener el próximo ID disponible
        SELECT COALESCE(MAX(Id), 0) + 1 INTO v_id_moneda FROM Moneda;
        
        INSERT INTO Moneda (Id, Moneda, Sigla, Simbolo, Emisor)
        VALUES (
            v_id_moneda,
            COALESCE(p_nombre_moneda, 'Moneda ' || p_sigla_moneda),
            p_sigla_moneda,
            p_simbolo,
            p_emisor
        );
        
        RAISE NOTICE 'MONEDA AGREGADA: % (%)', p_sigla_moneda, v_id_moneda;
    ELSE
        RAISE NOTICE 'MONEDA EXISTE: % (%)', p_sigla_moneda, v_id_moneda;
    END IF;
    
    -- Validar si el cambio existe para la fecha
    SELECT EXISTS (
        SELECT 1 
        FROM CambioMoneda 
        WHERE IdMoneda = v_id_moneda AND Fecha = p_fecha
    ) INTO v_cambio_existe;
    
    -- En caso afirmativo, cambiar el valor; si no, insertarlo
    IF v_cambio_existe THEN
        UPDATE CambioMoneda 
        SET Cambio = p_cambio
        WHERE IdMoneda = v_id_moneda AND Fecha = p_fecha;
        
        RAISE NOTICE 'CAMBIO ACTUALIZADO: % - %: %', p_sigla_moneda, p_fecha, p_cambio;
    ELSE
        INSERT INTO CambioMoneda (IdMoneda, Fecha, Cambio)
        VALUES (v_id_moneda, p_fecha, p_cambio);
        
        RAISE NOTICE 'CAMBIO INSERTADO: % - %: %', p_sigla_moneda, p_fecha, p_cambio;
    END IF;
    
END;
$$ LANGUAGE plpgsql;

-- Procedimiento para alimentar cambios de los últimos 2 meses para 4 monedas
CREATE OR REPLACE FUNCTION sp_alimentar_cambios_ultimos_2_meses()
RETURNS VOID AS $$
DECLARE
    fecha_actual DATE := CURRENT_DATE;
    fecha_inicio DATE;
    fecha_loop DATE;
    monedas TEXT[] := ARRAY['USD', 'EUR', 'GBP', 'JPY'];
    cambio_aleatorio FLOAT;
    i INT;
BEGIN
    -- Calcular fecha de inicio (2 meses atrás)
    fecha_inicio := fecha_actual - INTERVAL '2 months';
    
    RAISE NOTICE 'INICIANDO ALIMENTACIÓN DE CAMBIOS';
    RAISE NOTICE 'Período: % hasta %', fecha_inicio, fecha_actual;
    RAISE NOTICE 'Monedas: USD, EUR, GBP, JPY';
    
    -- Iterar sobre cada moneda
    FOR i IN 1..array_length(monedas, 1) LOOP
        RAISE NOTICE '--- PROCESANDO MONEDA: % ---', monedas[i];
        
        -- Iterar sobre cada día de los últimos 2 meses
        fecha_loop := fecha_inicio;
        WHILE fecha_loop <= fecha_actual LOOP
            -- Generar cambio aleatorio (simulación)
            cambio_aleatorio := 0.8 + (RANDOM() * 0.4);
            
            -- Llamar a la función para actualizar/insertar el cambio
            PERFORM sp_actualizar_cambio_moneda(
                monedas[i],
                fecha_loop,
                cambio_aleatorio,
                CASE 
                    WHEN monedas[i] = 'USD' THEN 'Dólar Estadounidense'
                    WHEN monedas[i] = 'EUR' THEN 'Euro'
                    WHEN monedas[i] = 'GBP' THEN 'Libra Esterlina'
                    WHEN monedas[i] = 'JPY' THEN 'Yen Japonés'
                    ELSE 'Moneda ' || monedas[i]
                END,
                CASE 
                    WHEN monedas[i] = 'USD' THEN '$'
                    WHEN monedas[i] = 'EUR' THEN '€'
                    WHEN monedas[i] = 'GBP' THEN '£'
                    WHEN monedas[i] = 'JPY' THEN '¥'
                    ELSE NULL
                END,
                CASE 
                    WHEN monedas[i] = 'USD' THEN 'Gobierno de Estados Unidos'
                    WHEN monedas[i] = 'EUR' THEN 'Banco Central Europeo'
                    WHEN monedas[i] = 'GBP' THEN 'Banco de Inglaterra'
                    WHEN monedas[i] = 'JPY' THEN 'Banco de Japón'
                    ELSE NULL
                END
            );
            
            -- Avanzar al siguiente día
            fecha_loop := fecha_loop + INTERVAL '1 day';
        END LOOP;
        
        RAISE NOTICE '--- MONEDA % COMPLETADA ---', monedas[i];
    END LOOP;
    
    RAISE NOTICE 'PROCESO FINALIZADO EXITOSAMENTE';
END;
$$ LANGUAGE plpgsql;
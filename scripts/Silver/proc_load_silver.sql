/*
===============================================================================
Procedimiento almacenado: Carga de la capa Silver (Bronze -> Silver)
===============================================================================
Propósito del script:
Este procedimiento almacenado ejecuta el proceso ETL (Extracción, Transformación y Carga)
para poblar las tablas del esquema 'silver' a partir del esquema 'bronze'. 
Acciones realizadas:
- Trunca las tablas de la capa Silver. 
- Inserta datos transformados y depurados desde la capa Bronze hacia las tablas de la capa Silver.

Parámetros:
Ninguno. 
Este procedimiento almacenado no acepta parámetros ni devuelve valores.

Ejemplo de uso:
EXEC silver.load_silver;
===============================================================================
*/

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT '=====================================';
		PRINT 'Cargando Capa Silver';
		PRINT '=====================================';

		PRINT '------------------------------------------------';
		PRINT 'Cargando Tablas CRM';
		PRINT '------------------------------------------------';

		-- Cargando tabla silver.crm_cust_info
		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: silver.crm_cust_info';
		TRUNCATE TABLE silver.crm_cust_info;
		PRINT '>> Insertando Datos en la Tabla: silver.crm_cust_info';

		INSERT INTO silver.crm_cust_info (
			cst_id,
			cst_key,
			cst_firstname,
			cst_lastname,
			cst_material_status,
			cst_gndr,
			cst_create_date
		)
		SELECT 
			cst_id,
			cst_key,
			TRIM(cst_firstname) AS cst_firstname,
			TRIM(cst_lastname) AS cst_lastname,
			CASE
				WHEN UPPER(TRIM(cst_material_status)) = 'M' THEN 'Married'
				WHEN UPPER(TRIM(cst_material_status)) = 'S' THEN 'Single'
				ELSE 'n/a'
			END AS cst_material_status, -- Normalizar los valores del estado civil a un formato legible
			CASE
				WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
				WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
				ELSE 'n/a'
			END AS cst_gndr, -- Normalizar los valores de género a un formato legible
			cst_create_date
		FROM (
			SELECT *,
			ROW_NUMBER() OVER(PARTITION BY cst_id ORDER BY cst_create_date DESC) AS CurrentDate 
			FROM bronze.crm_cust_info
			WHERE cst_id IS NOT NULL
		)t
		WHERE CurrentDate = 1 ;
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + 'segundos';
		PRINT '>> --------------------';

		-- Cargando tabla silver.crm_prd_info
		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: silver.crm_prd_info';
		TRUNCATE TABLE silver.crm_prd_info;
		PRINT '>> Insertando Datos en la Tabla: silver.crm_prd_info';

		INSERT INTO silver.crm_prd_info (
			prd_id,
			cat_id,
			prd_key,
			prd_nm,
			prd_cost,
			prd_line,
			prd_start_dt,
			prd_end_dt
		)
		SELECT 
			prd_id,
			REPLACE(SUBSTRING(prd_key,1,5), '-', '_') AS cat_id, -- Extraer ID de categoría
			SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key, -- Extraer clave de producto
			prd_nm,
			ISNULL(prd_cost, 0) AS prd_cost,
			CASE UPPER(TRIM(prd_line))
				WHEN 'M' THEN 'Mountain'
				WHEN 'R' THEN 'Road'
				WHEN 'S' THEN 'other Sales'
				WHEN 'T' THEN 'Touring'
				ELSE 'n/a'
			END  AS prd_line, -- Asignar códigos de línea de productos a valores descriptivos
			CAST(prd_start_dt AS DATE) AS prd_start_dt,
			CAST(LEAD(prd_start_dt) OVER(PARTITION BY prd_key ORDER BY prd_start_dt) -1 AS DATE)AS prd_end_dt -- Calcular la fecha de finalización como un día antes de la siguiente fecha de inicio
		FROM bronze.crm_prd_info;
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + 'segundos';
		PRINT '>> --------------------';

		-- Cargando tabla silver.crm_sales_details
		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: silver.crm_sales_details';
		TRUNCATE TABLE silver.crm_sales_details;
		PRINT '>> Insertando Datos en la Tabla: silver.crm_sales_details';

		INSERT INTO silver.crm_sales_details (
			sls_ord_num,
			sls_prd_key,
			sls_cust_id,
			sls_order_dt,
			sls_ship_dt,
			sls_due_dt,
			sls_sales,
			sls_quantity,
			sls_price
		)
		SELECT
			sls_ord_num,
			sls_prd_key,
			sls_cust_id,
			CASE 
				WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL 
				ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
			END AS sls_order_dt,
			CASE 
				WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL 
				ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
			END AS sls_ship_dt,
			CASE 
				WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL 
				ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
			END AS sls_due_dt,
			CASE 
				WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
				THEN sls_quantity * ABS(sls_price)
				ELSE sls_sales
			END AS sls_sales, -- Recalcular las ventas si el valor original falta o es incorrecto
			sls_quantity,
			CASE
				WHEN sls_price IS NULL OR sls_price <= 0
				THEN sls_sales / NULLIF(sls_quantity, 0)
				ELSE sls_price
			END AS sls_price -- Determinar el precio si el valor original no es válido
		FROM bronze.crm_sales_details;
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + 'segundos';
		PRINT '>> --------------------';

		PRINT '------------------------------------------------';
		PRINT 'Cargando Tablas ERP';
		PRINT '------------------------------------------------';

		-- Cargando tabla silver.erp_cust_az12
		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: silver.erp_cust_az12';
		TRUNCATE TABLE silver.erp_cust_az12;
		PRINT '>> Insertando Datos en la Tabla: silver.erp_cust_az12';

		INSERT INTO silver.erp_cust_az12 (
			cid,
			bdate,
			gen
		)
		SELECT 
			CASE 
				WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid)) -- Eliminar el prefijo 'NAS' si está presente
				ELSE cid
			END AS cid,
			CASE
				WHEN bdate > GETDATE() THEN NULL 
				ELSE bdate
			END AS bdate, -- Establecer las fechas de nacimiento futuras como NULL
			CASE
				WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
				WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
				ELSE 'n/a'
			END gen -- Normalizar los valores de género y gestionar los casos desconocidos
		FROM bronze.erp_cust_az12;
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + 'segundos';
		PRINT '>> --------------------';

		-- Cargando tabla silver.erp_loc_a101
		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: silver.erp_loc_a101';
		TRUNCATE TABLE silver.erp_loc_a101;
		PRINT '>> Insertando Datos en la Tabla: silver.erp_loc_a101';	

		INSERT INTO silver.erp_loc_a101 (
			cid,
			cntry
		)
		SELECT
			REPLACE(cid, '-', '') AS cid,
			CASE
				WHEN UPPER(TRIM(cntry)) IN ('DE', 'GERMANY') THEN 'Germany'
				WHEN UPPER(TRIM(cntry)) IN ('USA', 'US', 'UNITED STATES') THEN 'United States'
				WHEN TRIM(cntry) IS NULL OR cntry = '' THEN 'N/A'
				ELSE TRIM(cntry)
			END AS cntry -- Normalizar y gestionar los códigos de país faltantes o en blanco
		FROM bronze.erp_loc_a101;
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + 'segundos';
		PRINT '>> --------------------';

		-- Cargando tabla silver.erp_px_cat_g1v2
		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: silver.erp_px_cat_g1v2';
		TRUNCATE TABLE silver.erp_px_cat_g1v2;
		PRINT '>> Insertando Datos en la Tabla: silver.erp_px_cat_g1v2';

		INSERT INTO silver.erp_px_cat_g1v2 (
			id,
			cat,
			subcat,
			maintenance
		)
		SELECT
			id,
			cat,
			subcat,
			maintenance
		FROM bronze.erp_px_cat_g1v2;
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + 'segundos';
		PRINT '>> --------------------';

		SET @batch_end_time = GETDATE();
		PRINT '=====================================';
		PRINT 'Carga de la Capa Silver Completada';
		PRINT '-- Duracion Total de la Carga: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + 'segundos';
		PRINT '=====================================';
	END TRY
	BEGIN CATCH
		PRINT '=====================================';
		PRINT 'SE PRODUJO UN ERROR DURANTE LA CARGA DE LA CAPA DE PLATA';
		PRINT 'Mensaje de Error: ' + ERROR_MESSAGE();
		PRINT 'Numero de Error: ' + CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Estado de Error: ' + CAST(ERROR_STATE() AS NVARCHAR);
		PRINT '=====================================';
	END CATCH
END

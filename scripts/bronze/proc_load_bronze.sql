/*
===============================================================================
Procedimiento almacenado: Carga de la capa Bronze (Origen -> Bronze)
===============================================================================
Propósito del script:
	Este procedimiento almacenado carga datos en el esquema 'bronze' a partir de archivos CSV externos. 
	Realiza las siguientes acciones:
	- Trunca las tablas de la capa 'bronze' antes de cargar los datos. 
	- Utiliza el comando `BULK INSERT` para cargar datos desde archivos CSV a las tablas de la capa 'bronze'.

Parámetros:
	Ninguno. 
	Este procedimiento almacenado no acepta parámetros ni devuelve valores.

Ejemplo de uso:
	EXEC bronze.load_bronze;

Nota:
	Las rutas utilizadas en `BULK INSERT` apuntan a 'C:\sql\dwh_project\01_datasets\'. 
	Modifíquelas para que apunten a la carpeta donde haya guardado los conjuntos de datos (datasets).
===============================================================================
*/

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT '======================================================================================';
		PRINT 'Cargando en Capa Bronze';
		PRINT '======================================================================================';

		PRINT '--------------------------------------------------------------------------------------';
		PRINT 'Cargando Tablas CRM';
		PRINT '--------------------------------------------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: bronze.crm_cust_info';
		TRUNCATE TABLE bronze.crm_cust_info;

		PRINT '>> Insertando Datos en: bronze.crm_cust_info';
		BULK INSERT bronze.crm_cust_info
		FROM 'C:\Users\Nicor\Desktop\SQL_Server\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
		WITH(
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' segundos';
		PRINT '---------------------'

		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: bronze.crm_prd_info';
		TRUNCATE TABLE bronze.crm_prd_info;

		PRINT '>> Insertando Datos en: bronze.crm_prd_info';
		BULK INSERT bronze.crm_prd_info
		FROM 'C:\Users\Nicor\Desktop\SQL_Server\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
		WITH(
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' segundos';
		PRINT '---------------------'

		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: bronze.crm_sales_details';
		TRUNCATE TABLE bronze.crm_sales_details;

		PRINT '>> Insertando Datos en: bronze.crm_sales_details';
		BULK INSERT bronze.crm_sales_details
		FROM 'C:\Users\Nicor\Desktop\SQL_Server\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
		WITH(
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' segundos';
		PRINT '---------------------'

		PRINT '--------------------------------------------------------------------------------------';
		PRINT 'Cargando Tablas ERP';
		PRINT '--------------------------------------------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: bronze.erp_cust_az12';
		TRUNCATE TABLE bronze.erp_cust_az12;

		PRINT '>> Insertando Datos en: bronze.erp_cust_az12';
		BULK INSERT bronze.erp_cust_az12
		FROM 'C:\Users\Nicor\Desktop\SQL_Server\sql-data-warehouse-project\datasets\source_erp\cust_az12.csv'
		WITH(
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' segundos';
		PRINT '---------------------'

		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: bronze.erp_loc_a101';
		TRUNCATE TABLE bronze.erp_loc_a101;

		PRINT '>> Insertando Datos en: bronze.erp_loc_a101';
		BULK INSERT bronze.erp_loc_a101
		FROM 'C:\Users\Nicor\Desktop\SQL_Server\sql-data-warehouse-project\datasets\source_erp\loc_a101.csv'
		WITH(
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' segundos';
		PRINT '---------------------'

		SET @start_time = GETDATE();
		PRINT '>> Truncando Tabla: bronze.erp_px_cat_g1v2';
		TRUNCATE TABLE bronze.erp_px_cat_g1v2;

		PRINT '>> Insertando Datos en: bronze.erp_px_cat_g1v2';
		BULK INSERT bronze.erp_px_cat_g1v2
		FROM 'C:\Users\Nicor\Desktop\SQL_Server\sql-data-warehouse-project\datasets\source_erp\px_cat_g1v2.csv'
		WITH(
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Duracion de Carga: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' segundos';
		PRINT '---------------------'

		SET @batch_end_time = GETDATE();
		PRINT '======================================================================================';
		PRINT 'Carga Completada de la Capa Bronze';
		PRINT '>> Total de Duracion: ' + CAST(DATEDIFF(second, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' segundos'
		PRINT '======================================================================================';
	END TRY
	BEGIN CATCH
		PRINT '======================================================================================';
		PRINT 'ERROR DURANTE LA CARGA DE LA CAPA BRONZE';
		PRINT 'Error: ' + ERROR_MESSAGE();
		PRINT 'Error: ' + CAST (ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error: ' + CAST (ERROR_STATE() AS NVARCHAR);
		PRINT '======================================================================================';
	END CATCH
END

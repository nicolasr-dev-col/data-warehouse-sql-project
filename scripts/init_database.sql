/* =============================================================================== 
Script de Inicialización: Crear Base de Datos y Esquemas 
Propósito: Este script elimina (si existe) y recrea la base de datos DataWarehouse, 
		   así como los esquemas para las tres capas (bronze, silver, gold). 
ADVERTENCIA: Ejecutar este script borrará permanentemente toda la base de datos. 
===============================================================================
*/

-- Cambiar a la base de datos del sistema master
USE master;
GO

-- Verificar si la base de datos existe y reconstruirla 
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouse') 
BEGIN 
	ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE; 
	DROP DATABASE DataWarehouse; 
END; 
GO

-- Crear Base de Datos 'DataWarehouse'
CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

-- Crear Schemas
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO

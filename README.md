# 🏛️ Proyecto de Data Warehouse Moderno en SQL

Construcción de un **Data Warehouse listo para producción** en **SQL Server** utilizando la **Arquitectura Medallón** (Bronze, Silver, Gold).

---

## 📌 Descripción General del Proyecto 
Este proyecto de portafolio demuestra una tubería (*pipeline*) completa de Ingeniería de Datos diseñada para integrar datos crudos provenientes de dos sistemas de origen independientes (**CRM** y **ERP**), limpiarlos, transformarlos y construir un modelo dimensional optimizado para análisis de negocio y reportes. 

---

## 📐 Arquitectura de Datos (Arquitectura Medallón) 
El proyecto sigue el patrón de la **Arquitectura Medallón** para garantizar la trazabilidad, la calidad de los datos y la separación de responsabilidades: 
- **Capa Bronze (Datos Crudos):** Almacena los datos originales sin modificar, cargados directamente desde los archivos CSV de origen (`TRUNCATE &amp; INSERT`) para facilitar la auditoría y depuración.
- **Capa Silver (Limpios y Estandarizados):** Realiza la limpieza de datos, conversión de tipos de datos, tratamiento de valores nulos, eliminación de espacios (`TRIM`) y estandarización de formatos.
- **Capa Gold (Listos para el Negocio):** Capa virtualizada mediante **Vistas de SQL** que entrega modelos de datos dimensionales (esquema en estrella) listos para herramientas de Inteligencia de Negocios (BI).

--- 

## 🛠️ Tecnologías y Herramientas 
- **Motor de Base de Datos:** SQL Server Express
- **Cliente de Gestión:** SQL Server Management Studio (SSMS)
- **Diagramas de Arquitectura y ERD:** Draw.io
- **Control de Versiones y Portafolio:** Git &amp; GitHub
  
--- 

## 📁 Estructura del Repositorio 
```text 
├── datasets/ # Archivos CSV crudos (fuentes CRM y ERP) 
├── docs/ # Diagramas de arquitectura y modelos de datos 
└── scripts/ 
    ├── init_database.sql # Script de creación de la base de datos y esquemas 
    ├── bronze/ # DDL y procedimientos almacenados de la capa Bronze 
    ├── silver/ # Limpieza y procedimientos almacenados de la capa Silver 
    └── gold/ # Vistas y modelos de negocio de la capa Gold

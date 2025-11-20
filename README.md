# 🏡 Dreamhouse Baradero & Analytics System

> **Sistema integral de gestión de datos y business intelligence para alquileres temporarios.**

Este proyecto simula un entorno de producción real para "Dreamhouse Baradero", abarcando el ciclo de vida completo del dato: desde el diseño de la arquitectura transaccional en **MySQL** hasta la toma de decisiones estratégicas mediante un dashboard interactivo en **Power BI**.

---

## 📖 Sobre el Proyecto

El objetivo principal de este sistema es resolver problemas comunes en la gestión de propiedades: dispersión de datos, dificultad para calcular rentabilidad real y falta de visibilidad sobre la ocupación futura.

**Soluciones Implementadas:**

- **Centralización:** Base de datos única para reservas, clientes y costos.
- **Multimoneda:** Automatización del cálculo de tarifas en USD y conversión a moneda local (ARS) según tasas de cambio dinámicas.
- **Inteligencia de Negocio:** Visualización de KPIs financieros y operativos en tiempo real.

---

## 🛠️ Arquitectura Técnica

El flujo de datos sigue una arquitectura moderna de Business Intelligence:

### 1. Base de Datos (MySQL)

Diseñada bajo un **Modelo Estrella (Star Schema)** optimizado tanto para integridad transaccional como para lectura analítica.

- **Tablas de Hechos:** \* `fact_reservas`: El corazón transaccional del sistema.
  - `fact_costos`: Registro de gastos operativos para cálculo de margen neto.
- **Dimensiones:** \* `dim_calendario`: Dimensión temporal para análisis de estacionalidad.
  - `dim_canales`: Para medir el rendimiento de fuentes de adquisición (Booking, Airbnb, Web).
- **Automatización (Backend Logic):** * **Triggers:** Lógica compleja *in-database\* para calcular automáticamente los montos a pagar en ARS al momento de insertar o actualizar reservas, reduciendo la carga en la aplicación cliente.
  - **Stored Procedures:** Generación automática y escalable de la dimensión calendario.

### 2. Modelado de Datos (Power BI)

- **DAX:** Creación de medidas para cálculos de agregación dinámica (Promedios, Totales Acumulados, Comparativas).
- **Relaciones:** Modelo relacional 1:N eficiente entre dimensiones y hechos.

---

## 📊 Dashboard & Visualización

El tablero de control permite a los stakeholders responder preguntas clave:

- _¿Cuál es la rentabilidad neta después de comisiones?_
- _¿Qué canales de venta traen los clientes más rentables?_
- _¿Existe estacionalidad en las reservas?_

Hace [**click aca**](/dashboard/dashboard.md) para acceder al dashboard y su explicación

---

## 🗂️ Estructura del Repositorio

- `/sql`: Contiene los scripts de creación de base de datos (`schema.sql`), triggers y procedimientos almacenados.
- `/dashboard`: Archivo `.pbix` de Power BI con el modelo de datos y visualizaciones. Y `dashboard.md` que contiene la imagen del dashboard con su explicación

---

### 👤 Autor

Desarrollado por **Juan Cruz Dauberte**.
_Este proyecto demuestra habilidades en: Diseño de Base de Datos Relacional, SQL (Triggers/SP), Modelado de Datos y Visualización de Datos para toma de decisiones._

[LinkedIn](https://www.linkedin.com/in/juancruzdauberte/) | [Portfolio](https://portfolio-two-zeta-37.vercel.app/)

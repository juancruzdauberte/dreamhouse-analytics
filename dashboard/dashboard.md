# 📊 DreamHouse Analytics Dashboard

Este dashboard interactivo permite la visualización y el análisis del rendimiento financiero y operativo de **DreamHouse**, un sistema de gestión de alquileres temporarios.

El objetivo principal es transformar los datos transaccionales (reservas, costos, canales) en **insigths accionables** para maximizar la ocupación y la rentabilidad.

![alt text](image-1.png)

## 🎯 Objetivos de Negocio & Preguntas Clave

Este tablero fue diseñado para responder a las siguientes preguntas estratégicas de la administración:

1.  **Rentabilidad Neta:** ¿Cuánto dinero estamos ganando realmente después de descontar comisiones de plataformas y costos operativos?
2.  **Estacionalidad y Tendencias:** ¿Cuáles son los meses de mayores ingresos? ¿Cómo se compara la proyección futura con la actualidad?
3.  **Eficiencia de Canales:** ¿Qué porcentaje de nuestras reservas proviene de canales que cobran comisión vs. canales directos?
4.  **Control de Costos:** ¿Qué impacto tienen los costos operativos sobre la facturación bruta?

## 📈 Definición de KPIs (Métricas)

| KPI                           | Definición Técnica                                                | Impacto en Negocio                                       |
| :---------------------------- | :---------------------------------------------------------------- | :------------------------------------------------------- |
| **Total Facturado**           | $\sum$ (Precio Total Cotizado en Reservas Confirmadas)            | Indica el volumen bruto de ventas antes de deducciones.  |
| **Costo Total**               | $\sum$ (Comisiones de Canales + Costos de Limpieza/Mantenimiento) | Permite monitorear la "fuga" de ingresos.                |
| **Ganancia Total**            | _Total Facturado_ - _Costo Total_                                 | La métrica definitiva de éxito financiero (Net Profit).  |
| **% Reservas por Publicidad** | (Reservas vía Ads / Total Reservas) \* 100                        | Mide la dependencia de la inversión publicitaria pagada. |
| **Cantidad de Reservas**      | Conteo de IDs únicos de reservas (Check-in dentro del rango)      | Mide el volumen operativo y la ocupación.                |

## 🧠 Análisis de los Visuales

### 1. Tendencia Temporal (Gráfico de Líneas)

- **Visual:** "Total ganancia en fechas de ingreso en el tiempo".
- **Insight:** Se observa un **pico estacional marcado en Diciembre 2025** ($1872), coincidente con el inicio de la temporada alta de verano y las festividades.
- **Acción:** Preparar la logística operativa (limpieza, insumos) para el pico de diciembre y analizar estrategias de precios dinámicos para levantar la caída proyectada en Enero ($783).

### 2. Mix de Canales (Gráfico de Pastel)

- **Visual:** "Distribución de reservas por canales".
- **Insight:** Existe una **distribución equilibrada** entre canales. Aproximadamente el 22% proviene de canales directos ("web", "referido") que tienen costo cero de adquisición.
- **Acción:** Incentivar el canal "Web" y "Referido" para aumentar el margen de ganancia neta, reduciendo la dependencia de las comisiones de "Booking".

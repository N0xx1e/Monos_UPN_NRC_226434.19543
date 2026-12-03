# Seguridad, respaldo y rendimiento – DIRESA_LL_Vigilancia

Scripts de SQL Server para esta parte del proyecto. Ejecutar en orden, después de los scripts `01`–`03` (que crean la base, los esquemas `vig`, `stg`, `aud` y cargan los datos).

| Orden | Archivo | Qué hace |
|---|---|---|
| 1 | `04_seguridad_roles.sql` | Crea tres roles (administrador, analista, auditor) con privilegios diferenciados, una vista analítica con datos generalizados, auditoría de servidor y cifrado en reposo (TDE). Incluye pruebas de permisos. |
| 2 | `05_respaldo_restauracion.sql` | Define la política de copias (FULL semanal, DIFF diario, LOG cada 30 min) y una prueba de restauración sobre una base `_TEST`. |
| 3 | `06_rendimiento_indice.sql` | Mide una consulta crítica (casos de dengue por provincia, distrito y semana) antes y después de crear el índice `IX_caso_ano_ubigeo_semana`. |

## Antes de ejecutar

- Reemplazar todo lo que esté entre `<<...>>` (contraseñas y rutas). No subir contraseñas reales al repositorio.
- Hacer copia del certificado TDE antes de cifrar; sin ella no se puede restaurar la base.
- La prueba de restauración (`05`, sección C) y los `DBCC` de `06` se ejecutan solo en entorno de pruebas.

## Nota

Los scripts no se han ejecutado contra una instancia real. Las métricas de rendimiento y los resultados de la prueba de restauración deben completarse en el informe tras ejecutarlos.

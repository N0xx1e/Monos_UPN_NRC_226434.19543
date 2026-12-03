Tema 1 y 2 · Ingesta, programación y transacciones

Base de datos: DataSaludPeru. Esta carpeta construye la capa de ingesta y control de calidad de los datos de dengue y zoonosis: tablas, función, procedimientos almacenados y triggers.

Archivos

  Archivo                         Objeto que crea               Descripción
  ------------------------------- ----------------------------- ------------------------------------------------------------------------------------------------------------
  01_SQLQueryTablas.sql           dbo.log_auditoria, dbo.caso   Crea (si no existen) la bitácora de auditoría y la tabla consolidada de casos.
  02_SQLQueryFuncion.sql          dbo.fn_sexo                   Función escalar que normaliza el sexo (M/MASCULINO, F/FEMENINO) a un carácter; devuelve NULL en otro caso.
  03_SQLQueryProcedimiento1.sql   dbo.usp_validar               Cuenta filas inválidas en stg.zoonosis_raw y stg.dengue_raw y registra el resultado en el log.
  04_SQLQueryProcedimiento2.sql   dbo.usp_cargar                Carga dbo.caso desde staging dentro de una transacción con savepoint.
  05_SQLQueryTrigger1.sql         dbo.trg_caso_aud              Trigger de auditoría sobre dbo.caso.
  06_SQLQueryTrigger2.sql         dbo.trg_caso_integ            Trigger de integridad sobre dbo.caso.
  SQLQueryEjecutable.sql          —                             Ejecuta la validación y la carga, y prueba el trigger de integridad.

Detalle

Tablas (01)

-   log_auditoria: id_log, fecha_hora (por defecto la hora del sistema), usuario (por defecto el login original), objeto, operacion, detalle y estado.
-   caso: id_caso, origen, departamento, provincia, distrito, enfermedad, ano, semana, edad y sexo.

Validación (03)

Considera inválida una fila si el año no está entre 2000 y el año actual, la semana no está entre 1 y 53, o la edad no está entre 0 y 120. Escribe el conteo en el log con estado OK; si ocurre un error lo registra con estado ERROR y lo relanza.

Carga (04)

1.  Inicia una transacción y vacía dbo.caso.
2.  Inserta los registros de zoonosis (DISTINCT, solo filas válidas).
3.  Crea el savepoint sp_dengue e inserta los de dengue.
4.  Registra en el log cuántas filas entraron de cada origen y confirma.

Manejo de errores: si falla la fase de dengue, se revierte solo hasta el savepoint, se conserva la zoonosis y se registra una ADVERTENCIA. Cualquier otro error revierte todo, se registra como ERROR y se relanza.

Triggers (05 y 06)

-   trg_caso_aud: tras cada INSERT, UPDATE o DELETE registra en el log la operación y el número de filas afectadas.
-   trg_caso_integ: tras INSERT o UPDATE, si alguna fila tiene año, semana o edad fuera de rango, revierte la transacción, registra el rechazo y lanza el error 50001.

Ejecución (SQLQueryEjecutable.sql)

Corre usp_validar y usp_cargar; intenta insertar una fila inválida (año 1999, semana 60, edad 200) para comprobar que el trigger la rechaza con el error 50001; y finalmente consulta las filas por origen y el contenido del log.

Requisitos previos

Las tablas de staging stg.zoonosis_raw y stg.dengue_raw deben existir y contener los CSV cargados. Ejecuta los scripts en orden numérico.

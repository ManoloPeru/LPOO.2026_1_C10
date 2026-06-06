--1. Definición de Estructura (DDL)
CREATE TABLE UnidadRobotica (
    RobotId INT PRIMARY KEY,
    Alias NVARCHAR(100),
    Ubicacion NVARCHAR(100),
    Estado NVARCHAR(50),
    GradosLibertad INT,
    HorasTrabajo FLOAT
);
/*
Explicación técnica:
Esta sentencia de tipo DDL (Data Definition Language) crea una entidad física (tabla) en la base de datos llamada UnidadRobotica.

Detalle de componentes:
RobotId INT PRIMARY KEY: Define el atributo identificador único de cada robot. Al declararse como PRIMARY KEY, Oracle aplica 
dos restricciones estructurales implícitas: NOT NULL (no puede quedar vacío) y UNIQUE (no admite duplicados). 
Oracle automáticamente crea un índice único (generalmente B-Tree) para optimizar las búsquedas y garantizar la integridad referencial.

NVARCHAR(X): Tipo de dato de longitud variable que almacena caracteres Unicode (permite tildes, la "ñ" o caracteres especiales 
sin corrupción de datos). El número entre paréntesis indica la longitud máxima en caracteres. 
Al no especificar NOT NULL, por defecto todos estos campos permiten valores nulos (NULL).

INT y FLOAT: Tipos numéricos. INT para valores enteros (GradosLibertad). FLOAT para valores con decimales (HorasTrabajo), 
útil para representar horas de trabajo fraccionarias.
*/

--2. Inserción de Datos (DML - Create)
INSERT INTO UnidadRobotica VALUES (1, 'Brazo Antropomórfico A', 'Zona de Pintura', 'Operativo', 6, 1250.5);
INSERT INTO UnidadRobotica VALUES (2, 'Manipulador SCARA B', 'Línea de Ensamble 2', 'Mantenimiento', 4, 850.0);
INSERT INTO UnidadRobotica VALUES (3, 'Robot Cartesiano C', 'Estación de Empaque', 'Operativo', 3, 3100.2);
/*
Explicación técnica: Sentencia de tipo DML (Data Manipulation Language) que materializa la operación Create del CRUD. 
Inserta nuevas filas (registros) en la tabla.

Observación técnica importante: Al escribir INSERT INTO UnidadRobotica VALUES (...) sin especificar el orden de las columnas, 
se depende estrictamente del orden posicional definido en la creación de la tabla (RobotId, Alias, Ubicacion, Estado, 
GradosLibertad, HorasTrabajo).

Buena práctica: En entornos reales, siempre se deben listar explícitamente las columnas objetivo para evitar fallos 
si la estructura de la tabla cambia en el futuro:
INSERT INTO UnidadRobotica (RobotId, Alias, Ubicacion, Estado, GradosLibertad, HorasTrabajo) 
VALUES (1, 'Brazo Antropomórfico A', 'Zona de Pintura', 'Operativo', 6, 1250.5);

Nota específica de Oracle: Oracle maneja las transacciones de forma implícita; después de INSERTs, se requiere COMMIT 
para hacer persistentes los cambios, o ROLLBACK para deshacerlos.
*/

--3. Consultas de Datos (DML - Read)
SELECT * FROM UnidadRobotica;
/*
Explicación técnica: Ejecuta la operación Read del CRUD. El operador * (comodín) indica al motor que debe realizar una proyección 
de todas las columnas existentes en la tabla. Al no contar con un filtro WHERE, Oracle realiza un Full Table Scan 
(recorrido completo de la tabla) o utiliza el índice de la PRIMARY KEY si el optimizador lo considera beneficioso, 
leyendo y devolviendo la totalidad de las filas almacenadas.

Rendimiento: En tablas grandes, SELECT * puede ser ineficiente; es preferible listar solo las columnas necesarias.
*/

--Consulta con Filtro Simple
SELECT * FROM UnidadRobotica WHERE Estado = 'Operativo';
/*
Explicación técnica: Realiza una lectura selectiva utilizando la cláusula WHERE como predicado de filtrado evaluado fila por fila. 
El motor aplica un filtro booleano; solo las filas cuya columna Estado sea exactamente igual al literal de cadena 'Operativo' 
pasarán al conjunto de resultados final.

Optimización: Si la columna Estado tuviera un índice, Oracle podría usarlo para evitar el Full Table Scan. 
Sin índice, evalúa todas las filas aplicando el predicado.
*/

--4. Modificación de Datos (DML - Update)
UPDATE UnidadRobotica SET Estado = 'Falla', HorasTrabajo = 1255.0 WHERE RobotId = 1;
/*
Explicación técnica: Ejecuta la operación Update del CRUD. Modifica los datos existentes dentro de la tabla. 
La cláusula SET define los nuevos valores para las columnas especificadas (Estado y HorasTrabajo en este caso).

Punto crítico de seguridad: La cláusula WHERE RobotId = 1 restringe el impacto de la modificación al registro cuya llave primaria 
sea exactamente 1. Como RobotId es PRIMARY KEY, se garantiza que solo se actualizará UNA fila (o ninguna si no existe dicho ID).

Peligro: Si se omitiera la cláusula WHERE, la sentencia alteraría el estado y las horas de trabajo de TODOS los robots de la tabla, 
lo cual es irreversible sin un backup o una transacción aún no confirmada (en Oracle se podría hacer ROLLBACK si no se ha hecho COMMIT).

Comportamiento en Oracle: Oracle implementa consistencia multiversión (MVCC); mientras se ejecuta el UPDATE, 
los lectores ven el estado anterior de los datos hasta que se confirma el cambio con COMMIT.
*/

--5. Eliminación de Datos (DML - Delete)
DELETE FROM UnidadRobotica WHERE RobotId = 3;
/*
Explicación técnica: Ejecuta la operación Delete del CRUD. Remueve físicamente la fila que cumpla con el predicado del WHERE. 
Al igual que en el UPDATE, el uso de la llave primaria RobotId = 3 garantiza que se elimine únicamente el registro correspondiente al robot 3.

Efectos secundarios: Si existieran otras tablas con una Foreign Key referenciando a UnidadRobotica(RobotId), 
la eliminación podría fallar por violación de integridad referencial o propagarse mediante ON DELETE CASCADE si así se definió.

Peligro: Omitir el WHERE eliminaría TODOS los registros de la tabla UnidadRobotica, dejándola completamente vacía. 
En Oracle, dicha operación se puede deshacer con ROLLBACK solo si aún no se ejecutó COMMIT.

Optimización: DELETE genera undo/redo logs en Oracle; para eliminar todos los registros de forma masiva y más eficiente, 
se recomienda usar TRUNCATE TABLE (DDL), que no genera logs fila por fila pero no puede deshacerse con ROLLBACK.
*/
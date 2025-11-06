-- SOLUCIÓN DE LOS CASOS PLANTEADOS EN EL ARCHIVO
-- Exp1 semana 3 Valeria Sifontes

-- CASO 1 
-- CLIENTES CON RANGO DE RENTA
SELECT
    -- rut cliente
    TO_CHAR(c.numrut_cli, '99G999G999') || '-' || c.dvrut_cli AS "RUT Cliente",

    -- nombre
    INITCAP(c.nombre_cli) || ' ' || INITCAP(c.appaterno_cli) || ' ' || INITCAP(c.apmaterno_cli) AS "Nombre Completo Cliente",

    -- dirección
    c.direccion_cli AS "Direccion Cliente",

    -- renta cliente
    TO_CHAR(c.renta_cli, 'FM9G999G999') AS "Renta Cliente",

    -- celular cliente
    NVL(TO_CHAR(c.celular_cli), 'Sin Celular') AS "Celular Cliente",

    --  tramo renta cliente
    CASE
        WHEN c.renta_cli > 500000 THEN 'TRAMO 1'
        WHEN c.renta_cli BETWEEN 400000 AND 500000 THEN 'TRAMO 2'
        WHEN c.renta_cli BETWEEN 200000 AND 399999 THEN 'TRAMO 3'
        ELSE 'TRAMO 4'
    END AS "Trama Renta Cliente"
FROM
    cliente c
WHERE
    -- filtro 1 rango de renta con variables de sustitución
    c.renta_cli BETWEEN &RENTA_MINIMA AND &RENTA_MAXIMA
    -- filtro 2 solo clientes con celular registrado
    AND c.celular_cli IS NOT NULL
ORDER BY
    -- ordenado de forma ascendente por nombre completo cliente
    "Nombre Completo Cliente" ASC;
    
-- CASO 2
-- sueldo promedio por categoría de empleado
SELECT
    -- código categoria
    ce.id_categoria_emp AS "CODIGO_CATEGORIA",

    -- -- descripción categoría
    CASE ce.id_categoria_emp
        WHEN 1 THEN 'Gerente'
        WHEN 2 THEN 'Supervisor'
        WHEN 3 THEN 'Ejecutivo de Arriendo'
        WHEN 4 THEN 'Auxiliar'
        ELSE 'Desconocida'
    END AS "DESCRIPCION_CATEGORIA",

    -- cantidad empleados
    COUNT(e.numrut_emp) AS "CANTIDAD_EMPLEADOS",

    -- sucursal
    CASE s.id_sucursal
        WHEN 10 THEN 'Las Condes'
        WHEN 20 THEN 'Santiago Centro'
        WHEN 30 THEN 'Providencia'
        WHEN 40 THEN 'Vitacura'
        ELSE 'Otro'
    END AS "SUCURSAL",

    -- sueldo promedio
    TO_CHAR(ROUND(AVG(e.sueldo_emp)), '$99G999G999') AS "SUELDO_PROMEDIO"
FROM
    empleado e
JOIN
    categoria_empleado ce ON e.id_categoria_emp = ce.id_categoria_emp
JOIN
    sucursal s ON e.id_sucursal = s.id_sucursal
GROUP BY
    ce.id_categoria_emp,
    s.id_sucursal,
    s.desc_sucursal
HAVING
    -- filtro 1 el sueldo promedio es mayor o igual al ingresado por el usuario
    AVG(e.sueldo_emp) >= &SUELDO_PROMEDIO_MINIMO
ORDER BY
    -- ordenado descendente por sueldo promedio
    AVG(e.sueldo_emp) DESC;
    
-- CASO 3
-- arriendo promedio por tipo de propiedad
SELECT
    -- código tipo
    tp.id_tipo_propiedad AS "CODIGO_TIPO",

    -- descripción tipo
    CASE tp.id_tipo_propiedad
        WHEN 'A' THEN 'CASA'
        WHEN 'B' THEN 'DEPARTAMENTO'
        WHEN 'C' THEN 'LOCAL'
        WHEN 'D' THEN 'PARCELA SIN CASA'
        WHEN 'E' THEN 'PARCELA CON CASA'
        ELSE 'Otro'
    END AS "DESCRIPCION_TIPO",

    -- total propiedades
    COUNT(p.nro_propiedad) AS "TOTAL_PROPIEDADES",

    -- promedio arriendo
    ROUND(AVG(p.valor_arriendo)) AS "PROMEDIO_ARRIENDO",

    -- promedio superficie
    ROUND(AVG(p.superficie)) AS "PROMEDIO_SUPERFICIE",

    -- valor arriendo
    ROUND(AVG(p.valor_arriendo) / AVG(p.superficie)) AS "VALOR_ARRIENDO_M2",

    -- clasificación basada en valor arriendo
    CASE
        WHEN ROUND(AVG(p.valor_arriendo) / AVG(p.superficie)) > 10000 THEN 'Alto'
        WHEN ROUND(AVG(p.valor_arriendo) / AVG(p.superficie)) BETWEEN 5000 AND 10000 THEN 'Medio'
        ELSE 'Económico'
    END AS "CLASIFICACION"
FROM
    propiedad p
JOIN
    tipo_propiedad tp ON p.id_tipo_propiedad = tp.id_tipo_propiedad
GROUP BY
    tp.id_tipo_propiedad
HAVING
    -- filtro 1 promedio del valor del arriendo debe ser superior a 1000
    ROUND(AVG(p.valor_arriendo) / AVG(p.superficie)) > 1000
ORDER BY
    -- descendente por valor arriendo
    "VALOR_ARRIENDO_M2" DESC;
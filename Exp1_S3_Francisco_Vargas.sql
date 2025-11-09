--caso 1

SELECT 
REPLACE(TO_CHAR(numrut_cli, 'FM999G999G999'), ',', '.') || '-' || dvrut_cli AS "RUT Clientes" ,
INITCAP(nombre_cli ||' '|| appaterno_cli ||' '||apmaterno_cli) AS "Nombre Completo Cliente",
direccion_cli AS "Dirección Cliente",
TO_CHAR(renta_cli, 'FM999G999') AS "Renta Cliente",
SUBSTR(LPAD(celular_cli, 9, '0'), 1, 2) || '-' || SUBSTR(celular_cli, 3, 3) || '-' || SUBSTR (celular_cli , 6) AS "Celular Cliente",
CASE
 WHEN renta_cli > 500000 THEN 'TRAMO 1'
 WHEN renta_cli BETWEEN 400000 AND 500000 THEN 'TRAMO 2'
 WHEN renta_cli BETWEEN 200000 AND 399999 THEN 'TRAMO 3'
 ELSE 'TRAMO 4'
END AS "Tramo Renta Clt"
FROM 
  cliente
WHERE 
  renta_cli BETWEEN &RENTA_MINIMA AND &RENTA_MAXIMA
  AND celular_cli IS NOT NULL
ORDER BY 
  INITCAP(nombre_cli ||''|| appaterno_cli ||''||apmaterno_cli) ASC;
  
  
 -- caso 2
SELECT 
id_categoria_emp AS "CODIGO_CATEGORIA",
CASE 
 WHEN id_categoria_emp = 1 THEN 'Gerente'
 WHEN id_categoria_emp = 2 THEN 'Supervisor'
 WHEN id_categoria_emp = 3 THEN 'Ejecutivo de Arriendo'
 WHEN id_categoria_emp = 4 THEN 'Auxiliar'
 END AS "DESCRIPCION_CATEGORIA",
 COUNT(numrut_emp) AS "CANTIDAD_EMPLEADOS",
  DECODE(id_sucursal, 10, 'Sucursal Las Condes', 20, 'Sucursal Santiago Centro', 30, 'Sucursal Providencia',40, 'Sucursal Vitacura' ) AS "SUCURSAL",
  '$'|| REPLACE(TO_CHAR(AVG(sueldo_emp), 'FM999G999G999'),',','.') AS "SUELDO_PROMEDIO"
FROM 
  empleado
GROUP BY 
  id_categoria_emp, id_sucursal
HAVING 
  AVG(sueldo_emp) > &SUELDO_PROMEDIO_MINIMO
ORDER BY 
  AVG(sueldo_emp) DESC;
  
  --caso 3
  
SELECT 
id_tipo_propiedad AS "CODIGO_TIPO", 
CASE id_tipo_propiedad 
 WHEN 'A' THEN 'CASA' 
 WHEN 'B' THEN 'DEPARTAMENTO' 
 WHEN 'C' THEN 'LOCAL' 
 WHEN 'D' THEN 'PARCELA SIN CASA' 
 WHEN 'E' THEN 'PARCELA CON CASA' 
 END AS "DESCRIPCION_TIPO", 
 COUNT(*) AS "TOTAL_PROPIEDADES", 
 '$'||REPLACE( TO_CHAR(AVG(valor_arriendo), 'FM999G999G999'),',','.') AS "PROMEDIO_ARRIENDO", 
 REPLACE (TO_CHAR(AVG(superficie), 'FM999G999G999D00'),'.',',') AS "PROMEDIO_SUPERFICIE", 
 '$'||REPLACE( TO_CHAR(AVG(valor_arriendo / superficie), 'FM999G999'),',','.') AS "VALOR_ARRIENDO_M2", 
CASE 
 WHEN AVG(valor_arriendo / superficie) < 5000 THEN 'Económico' 
 WHEN AVG(valor_arriendo / superficie) BETWEEN 5000 AND 10000 THEN 'Medio' 
 ELSE 'Alto' 
 END AS "CLASIFICACION" 
FROM propiedad 
GROUP BY id_tipo_propiedad 
HAVING AVG(valor_arriendo / superficie) > 1000 
ORDER BY AVG(valor_arriendo / superficie) DESC;
 
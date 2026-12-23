-- 6, 7

declare @t varchar(255) = 'ne_10m_admin_0_countries';

select
	f_table_name as 'Имя таблицы',
	geometry_type as 'Тип пространств. данных',
	srid as 'SRID',
	coord_dimension as 'Координатная размерность'
from geometry_columns
where f_table_name = @t;

-- 8
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = @t
AND COLUMN_NAME != (SELECT f_geometry_column
FROM geometry_columns
WHERE f_table_name = @t);

-- 9
SELECT geom.ToString() AS wkt
FROM ne_10m_admin_0_countries;

-- 10.1 пересечение геометрий
SELECT a.name, b.name,
		case
			when a.geom.STIntersects(b.geom) = 1 then 'Yes'
			else 'No'
		end as intersects
FROM ne_10m_admin_0_countries a
JOIN ne_10m_admin_0_countries b
  ON a.name = 'Germany' AND b.name = 'Poland';

-- 10.2 объединение геометрий
SELECT a.name, b.name,
	   a.geom.STUnion(b.geom).ToString() as union_wkt
FROM ne_10m_admin_0_countries a
JOIN ne_10m_admin_0_countries b
  ON a.name = 'Germany' AND b.name = 'Poland';

-- 10.3 вложенность
SELECT a.name AS container,
       b.name AS inner_obj,
	   case
			when a.geom.STContains(b.geom) = 1 then 'Yes'
			else 'No' 
	   end AS contains_flag
FROM ne_10m_admin_0_countries a
JOIN ne_10m_admin_0_countries b
  ON a.name = 'Germany' AND b.name = 'Monaco';

SELECT *
FROM (
    SELECT a.name AS container,
           b.name AS inner_obj,
           CASE 
               WHEN a.geom.STContains(b.geom) = 1 THEN 'Yes'
               ELSE 'No'
           END AS contains_flag
    FROM ne_10m_admin_0_countries a
    JOIN ne_10m_admin_0_countries b
      ON a.name <> b.name
) AS sub
WHERE contains_flag = 'Yes';

-- 10.4 упрощение геометрии
SELECT geom.Reduce(0.1).ToString()
FROM ne_10m_admin_0_countries
WHERE name = 'Germany';

-- 10.5 получение вершин геометрии
declare @c int;

SELECT @c = geom.STNumPoints() FROM ne_10m_admin_0_countries WHERE name = 'Germany';

WITH nums AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < @c
)
SELECT c.name, n,
       c.geom.STPointN(n).ToString() AS vertex_wkt
FROM ne_10m_admin_0_countries c
JOIN nums ON n <= c.geom.STNumPoints()
WHERE c.name = 'Germany'
OPTION (MAXRECURSION 10000);

-- 10.6 размерность
SELECT name,
       geom.STDimension() AS dimension
FROM ne_10m_admin_0_countries
WHERE name IN ('Germany', 'Poland');

-- 10.7 площадь и длина
SELECT name,
       geom.STLength() AS obj_length,
       geom.STArea()   AS obj_area
FROM ne_10m_admin_0_countries
WHERE name IN ('Germany', 'Poland');

-- 10.8 расстояние между геометриями
SELECT a.name AS obj1,
       b.name AS obj2,
       a.geom.STDistance(b.geom) AS distance_value
FROM ne_10m_admin_0_countries a
JOIN ne_10m_admin_0_countries b
  ON a.name = 'Germany' AND b.name = 'Russia';


-- 11
-- точка
DECLARE @srid int;
select @srid = SRID from geometry_columns;


DECLARE @pt geometry;
SET @pt = geometry::STGeomFromText('POINT(10 50)', @srid);
SELECT @pt.ToString() AS point_wkt;

-- линия
DECLARE @ln geometry;
SET @ln = geometry::STGeomFromText('LINESTRING(10 50, 11 51, 12 52)', @srid);
SELECT @ln.ToString() AS line_wkt;

-- полигон
DECLARE @poly geometry;
SET @poly = geometry::STGeomFromText('POLYGON((117.80 4.08, 117.82 4.08, 117.82 4.10, 117.80 4.10, 117.80 4.08))', @srid);
SELECT @poly.ToString() AS polygon_wkt;

SELECT 
    name, 
    case
        when geom.STIntersects(@pt) = 1 then 'Point'
        when geom.STIntersects(@ln) = 1 then 'Line'
        when geom.STIntersects(@poly) = 1 then 'Polygon'
        else 'None'
    end as intersects_point,
    geom.ToString() AS country_wkt
FROM ne_10m_admin_0_countries
WHERE geom.STIntersects(@pt) = 1
   OR geom.STIntersects(@ln) = 1
   OR geom.STIntersects(@poly) = 1;
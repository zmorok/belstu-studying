ПРИМЕЧАНИЕ ПО ДАТАСЕТАМ ДЛЯ ЛАБОРАТОРНОЙ РАБОТЫ 05
===================================================

Большие пространственные датасеты (~1.07 ГБ) исключены из репозитория из-за ограничений Git/GitHub.

1. Что нужно для работы lab05.sql
---------------------------------
Для корректного выполнения всех запросов в lab05.sql требуется датасет:
- Natural Earth 1:10m Cultural Vectors — Admin 0 – Countries
- Архив: ne_10m_admin_0_countries.zip
- Скачать: https://www.naturalearthdata.com/downloads/10m-cultural-vectors/10m-admin-0-countries/

2. Как подготовить базу данных в MS SQL Server
----------------------------------------------
1) Распаковать архив ne_10m_admin_0_countries.zip.
2) Импортировать shapefile ne_10m_admin_0_countries.shp в целевую БД MS SQL Server
   (например, через ogr2ogr из пакета GDAL/OSGeo4W или утилиту Shape2SQL) в таблицу
   с именем:
       ne_10m_admin_0_countries
   и геометрическим столбцом:
       geom
3) Убедиться, что в БД создана таблица метаданных geometry_columns со столбцами:
       f_table_name, f_geometry_column, geometry_type, srid, coord_dimension
   (ogr2ogr создаёт её автоматически при импорте пространственных таблиц).
4) После этого все запросы из lab05.sql выполняются без ошибок.

3. Другие датасеты, исключённые из репозитория
----------------------------------------------
Следующие файлы и архивы присутствовали в исходной рабочей папке, но в lab05.sql
напрямую не используются и были исключены из-за большого объёма:
- gm_el_v1-master.zip и распакованная папка gm_el_v1-master/
- wc2.1_cruts4.09_10m_prec_2020-2024.zip
- globalterrorismdb_0522dist.xlsx
- GDEM-10km-colorized.tif (+ GDEM-10km-colorized.tif.aux.xml)

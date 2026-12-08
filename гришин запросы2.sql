-- Задание 1.
-- Выбрать дни недели, в которые почтовые отделения работают больше 8 часов.

SELECT DISTINCT den_nedeli
FROM public.grafiki
WHERE (konec_raboty - nachalo_raboty)
     - COALESCE(konec_pereryva - nachalo_pereryva, INTERVAL '0')
     > INTERVAL '8 hours'
ORDER BY den_nedeli;


-- Задание 2.
-- Выбрать отделы почтовых отделений, которые обслуживают
-- только физических лиц и принимают заказные письма.

SELECT *
FROM otdely
WHERE fizicheskie_lica = TRUE
  AND yuridicheskie_lica = FALSE
  AND funkcii ILIKE '%заказн%';
  -- Задание 3.
-- Создать таблицу с данными запроса 1, включая время начала
-- и окончания работы, время начала и окончания перерывов
-- и данные об отделах.
DROP TABLE IF EXISTS public.rezultaty_22;

 

SELECT
   q.kod_pochty,
   q.den_nedeli,
   q.nachalo_raboty,
   q.konec_raboty,
   q.nachalo_pereryva,
   q.konec_pereryva,
   o.kod_otdela,
   o.nazvanie,
   o.fizicheskie_lica,
   o.yuridicheskie_lica,
   o.funkcii
INTO public.rezultaty_22
FROM (
   SELECT *
   FROM public.grafiki
   WHERE (konec_raboty - nachalo_raboty)
         - COALESCE(konec_pereryva - nachalo_pereryva, INTERVAL '0')
         > INTERVAL '8 hours'
) AS q
JOIN public.otdely AS o
   ON q.kod_otdela = o.kod_otdela;
-- Задание 4.
-- Добавить в созданную таблицу отделы, названия которых состоят из нескольких слов.
INSERT INTO public.rezultaty_22 (
    kod_pochty,
    den_nedeli,
    nachalo_raboty,
    konec_raboty,
    nachalo_pereryva,
    konec_pereryva,
    kod_otdela,
    nazvanie,
    fizicheskie_lica,
    yuridicheskie_lica,
    funkcii
)
SELECT
    g.kod_pochty,
    g.den_nedeli,
    g.nachalo_raboty,
    g.konec_raboty,
    g.nachalo_pereryva,
    g.konec_pereryva,
    o.kod_otdela,
    o.nazvanie,
    o.fizicheskie_lica,
    o.yuridicheskie_lica,
    o.funkcii
FROM public.grafiki AS g
JOIN public.otdely AS o
    ON g.kod_otdela = o.kod_otdela
WHERE TRIM(o.nazvanie) LIKE '% %';

-- Задание 5.
-- Для всех отделов, обслуживающих только юридических лиц, включить опцию обслуживания физических лиц.
UPDATE public.rezultaty_22
SET fizicheskie_lica = TRUE
WHERE yuridicheskie_lica = TRUE
  AND fizicheskie_lica = FALSE;

-- Задание 6.
-- Удалить из созданной таблицы все отделы, перерыв в которых меньше получаса.
DELETE FROM public.rezultaty_22
WHERE COALESCE(konec_pereryva - nachalo_pereryva, INTERVAL '0') < INTERVAL '30 minutes';

-- Задание 7.
-- Посчитать количество отделов для юрлиц и для всех категорий клиентов по дням недели.
SELECT
    g.den_nedeli,
    COUNT(DISTINCT o.kod_otdela) FILTER (
        WHERE o.yuridicheskie_lica = TRUE AND o.fizicheskie_lica = FALSE
    ) AS tolko_yur_lica,
    COUNT(DISTINCT o.kod_otdela) FILTER (
        WHERE o.yuridicheskie_lica = TRUE AND o.fizicheskie_lica = TRUE
    ) AS vse_kategorii
FROM public.grafiki AS g
JOIN public.otdely AS o
    ON g.kod_otdela = o.kod_otdela
GROUP BY g.den_nedeli
ORDER BY g.den_nedeli;



– ЗАДАНИЕ 1.
– Выбрать все почтовые отделения с индексом,
– начинающимся на 150, находящиеся в Москве.


SELECT *
FROM Pochtovye_otdeleniya
WHERE indeks LIKE $$150%$$
AND gorod = $$Москва$$;

– ==========================================
– ЗАДАНИЕ 2.
– Выбрать все отделы, работающие без перерыва
– в промежутке с 12:00 до 14:00.
– ==========================================

SELECT *
FROM Grafiki_raboty
WHERE nachalo_raboty <= make_time(12, 0, 0)
AND konec_raboty >= make_time(14, 0, 0)
AND (
nachalo_pereryva IS NULL
OR nachalo_pereryva >= make_time(14, 0, 0)
OR konec_pereryva <= make_time(12, 0, 0)
);

– ==========================================
– ЗАДАНИЕ 3.
– Создать таблицу, содержащую данные второго
– запроса с указанием почтовых отделений
– и индексов.
– ==========================================

CREATE TABLE Rezultat_21 AS
SELECT
g.id_grafika,
g.kod_pochty,
g.kod_otdela,
g.den_nedeli,
g.nachalo_raboty,
g.konec_raboty,
g.nachalo_pereryva,
g.konec_pereryva,
p.indeks,
p.adres,
p.gorod,
p.raion,
p.telefon
FROM Grafiki_raboty g
JOIN Pochtovye_otdeleniya p
ON g.kod_pochty = p.kod_pochty
WHERE g.nachalo_raboty <= make_time(12, 0, 0)
AND g.konec_raboty >= make_time(14, 0, 0)
AND (
g.nachalo_pereryva IS NULL
OR g.nachalo_pereryva >= make_time(14, 0, 0)
OR g.konec_pereryva <= make_time(12, 0, 0)
);

– ==========================================
– ЗАДАНИЕ 4.
– Добавить в созданную таблицу отделы,
– работающие только по чётным дням недели.
– ==========================================

INSERT INTO Rezultat_21 (
id_grafika,
kod_pochty,
kod_otdela,
den_nedeli,
nachalo_raboty,
konec_raboty,
nachalo_pereryva,
konec_pereryva,
indeks,
adres,
gorod,
raion,
telefon
)
SELECT
g.id_grafika,
g.kod_pochty,
g.kod_otdela,
g.den_nedeli,
g.nachalo_raboty,
g.konec_raboty,
g.nachalo_pereryva,
g.konec_pereryva,
p.indeks,
p.adres,
p.gorod,
p.raion,
p.telefon
FROM Grafiki_raboty g
JOIN Pochtovye_otdeleniya p
ON g.kod_pochty = p.kod_pochty
WHERE g.den_nedeli IN (
$$Вторник$$,
$$Четверг$$,
$$Суббота$$
)
AND NOT EXISTS (
SELECT 1
FROM Grafiki_raboty g2
WHERE g2.kod_pochty = g.kod_pochty
AND g2.kod_otdela = g.kod_otdela
AND g2.den_nedeli NOT IN (
$$Вторник$$,
$$Четверг$$,
$$Суббота$$
)
)
AND NOT EXISTS (
SELECT 1
FROM Rezultat_21 r
WHERE r.id_grafika = g.id_grafika
);

– ==========================================
– ЗАДАНИЕ 5.
– В созданной таблице для всех отделов,
– начинающих работу до 10 утра,
– увеличить время перерыва на час.
– ==========================================

UPDATE Rezultat_21
SET konec_pereryva =
konec_pereryva + make_interval(hours => 1)
WHERE nachalo_raboty < make_time(10, 0, 0)
AND konec_pereryva IS NOT NULL;

– ==========================================
– ЗАДАНИЕ 6.
– Удалить из созданной таблицы все отделы,
– индекс которых больше 6 цифр.
– ==========================================

DELETE FROM Rezultat_21
WHERE LENGTH(indeks) > 6;

– ==========================================
– ЗАДАНИЕ 7.
– Посчитать, сколько отделов работает
– по выходным на каждом из отделений.
– ==========================================

SELECT
p.kod_pochty,
p.adres,
p.gorod,
COUNT(DISTINCT g.kod_otdela) AS kolichestvo_otdelov
FROM Pochtovye_otdeleniya p
LEFT JOIN Grafiki_raboty g
ON p.kod_pochty = g.kod_pochty
AND g.den_nedeli IN (
$$Суббота$$,
$$Воскресенье$$
)
GROUP BY
p.kod_pochty,
p.adres,
p.gorod
ORDER BY p.kod_pochty;

– ==========================================
– ПРОВЕРКА СОЗДАННОЙ ТАБЛИЦЫ
– ==========================================

SELECT *
FROM Rezultat_21;

– Проверка количества записей

SELECT COUNT(*)
FROM Rezultat_21;p.indeks,
p.adres,
p.gorod,
p.raion,
p.telefon
FROM Grafiki_raboty g
JOIN Pochtovye_otdeleniya p
ON g.kod_pochty = p.kod_pochty
WHERE g.nachalo_raboty <= ‘12:00’
AND g.konec_raboty >= ‘14:00’
AND (
g.nachalo_pereryva IS NULL
OR g.nachalo_pereryva >= ‘14:00’
OR g.konec_pereryva <= ‘12:00’
);


– ЗАДАНИЕ 4.
– Добавить в созданную таблицу отделы,
– работающие только по чётным дням недели.


INSERT INTO Rezultat_21 (
id_grafika,
kod_pochty,
kod_otdela,
den_nedeli,
nachalo_raboty,
konec_raboty,
nachalo_pereryva,
konec_pereryva,
indeks,
adres,
gorod,
raion,
telefon
)
SELECT
g.id_grafika,
g.kod_pochty,
g.kod_otdela,
g.den_nedeli,
g.nachalo_raboty,
g.konec_raboty,
g.nachalo_pereryva,
g.konec_pereryva,
p.indeks,
p.adres,
p.gorod,
p.raion,
p.telefon
FROM Grafiki_raboty g
JOIN Pochtovye_otdeleniya p
ON g.kod_pochty = p.kod_pochty
WHERE g.den_nedeli IN (
‘Вторник’,
‘Четверг’,
‘Суббота’
);


– ЗАДАНИЕ 5.
– В созданной таблице для всех отделов,
– начинающих работу до 10 утра,
– увеличить время перерыва на час.


UPDATE Rezultat_21
SET konec_pereryva = konec_pereryva + INTERVAL ‘1 hour’
WHERE nachalo_raboty < ‘10:00’
AND konec_pereryva IS NOT NULL;


– ЗАДАНИЕ 6.
– Удалить из созданной таблицы все отделы,
– индекс которых больше 6 цифр.


DELETE FROM Rezultat_21
WHERE LENGTH(indeks) > 6;


– ЗАДАНИЕ 7.
– Посчитать, сколько отделов работает
– по выходным на каждом из отделений.


SELECT
p.kod_pochty,
p.adres,
p.gorod,
COUNT(DISTINCT r.kod_otdela) AS kolichestvo_otdelov
FROM Pochtovye_otdeleniya p
LEFT JOIN Rezultat_21 r
ON p.kod_pochty = r.kod_pochty
AND r.den_nedeli IN (‘Суббота’, ‘Воскресенье’)
GROUP BY
p.kod_pochty,
p.adres,
p.gorod
ORDER BY p.kod_pochty;


– ПРОВЕРКА РЕЗУЛЬТАТА.
– Вывести все записи созданной таблицы.


SELECT *
FROM Rezultat_21;

– Подсчитать общее количество записей.

SELECT COUNT(*)
FROM Rezultat_21;
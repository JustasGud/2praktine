-- 1.
SELECT COUNT(*) AS miestuKiekis
FROM Miestas;

-- 2.
SELECT
    p.planoPavadinimas,
    p.kaina AS planoKaina,
    ip.intPlanoPavadinimas,
    ip.kiekisMB,
    ip.kaina AS internetoPlanoKaina,
    o.operatoriausPavadinimas
FROM Planas AS p
INNER JOIN InternetoPlanas AS ip
    ON ip.internetoPlanoID = p.internetoPlanoID
INNER JOIN Operatorius AS o
    ON o.operatoriausID = p.operatoriausID
ORDER BY o.operatoriausPavadinimas, p.planoPavadinimas;

-- 3.
SELECT DISTINCT
    o.operatoriausPavadinimas,
    p.planoPavadinimas,
    p.kaina AS planoKaina
FROM Operatorius AS o
INNER JOIN Planas AS p
    ON p.operatoriausID = o.operatoriausID
INNER JOIN PlanoRinkinys AS pr
    ON pr.planoID = p.planoID
INNER JOIN Paslauga AS ps
    ON ps.paslaugosID = pr.paslaugosID
INNER JOIN Lengvata AS l
    ON l.rinkinioID = pr.rinkinioID
WHERE ps.paslaugosPavadinimas = N'Skambučiai į Lietuvos tinklus, Eur/min.'
  AND l.kiekis >= 100
  AND l.kaina = 0
ORDER BY o.operatoriausPavadinimas, p.planoPavadinimas;

-- 4.
SELECT
    m.miestoPavadinimas,
    COUNT(a.asmensID) AS naudotojuKiekis
FROM Miestas AS m
LEFT JOIN Asmuo AS a
    ON a.miestoID = m.miestoID
GROUP BY m.miestoID, m.miestoPavadinimas
ORDER BY m.miestoPavadinimas;

-- 5.
SELECT m.miestoPavadinimas
FROM Miestas AS m
WHERE NOT EXISTS
(
    SELECT 1
    FROM Asmuo AS a
    WHERE a.miestoID = m.miestoID
)
ORDER BY m.miestoPavadinimas;

-- 6.
;WITH MiestuNaudotojai AS
(
    SELECT
        m.miestoID,
        COUNT(a.asmensID) AS naudotojuKiekis
    FROM Miestas AS m
    LEFT JOIN Asmuo AS a
        ON a.miestoID = m.miestoID
    GROUP BY m.miestoID
)
SELECT
    CAST
    (
        AVG
        (
            CASE
                WHEN naudotojuKiekis > 0
                    THEN CAST(naudotojuKiekis AS decimal(10, 2))
            END
        ) AS decimal(10, 2)
    ) AS vidurkisBeTusciuMiestu,
    CAST
    (
        AVG(CAST(naudotojuKiekis AS decimal(10, 2)))
        AS decimal(10, 2)
    ) AS vidurkisSuTusciaisMiestais
FROM MiestuNaudotojai;

-- 7.
;WITH OperatoriuPlanuKiekiai AS
(
    SELECT
        o.operatoriausID,
        o.operatoriausPavadinimas,
        COUNT(p.planoID) AS planuKiekis
    FROM Operatorius AS o
    LEFT JOIN Planas AS p
        ON p.operatoriausID = o.operatoriausID
    GROUP BY o.operatoriausID, o.operatoriausPavadinimas
),
Reitingas AS
(
    SELECT
        operatoriausPavadinimas,
        planuKiekis,
        DENSE_RANK() OVER (ORDER BY planuKiekis DESC) AS vieta
    FROM OperatoriuPlanuKiekiai
)
SELECT
    operatoriausPavadinimas,
    planuKiekis
FROM Reitingas
WHERE vieta = 1;

-- 8.
SELECT
    a.vardas,
    a.pavarde,
    p.planoPavadinimas,
    ab.sutartiesPradzia
FROM Abonentas AS ab
INNER JOIN Asmuo AS a
    ON a.asmensID = ab.asmensID
INNER JOIN Planas AS p
    ON p.planoID = ab.planoID
WHERE ab.sutartiesPradzia >= '20250103'
  AND ab.sutartiesPradzia < '20250111'
ORDER BY ab.sutartiesPradzia, a.pavarde, a.vardas;

-- 9.
SELECT
    o.operatoriausPavadinimas,
    CAST(AVG(CAST(p.kaina AS decimal(10, 2))) AS decimal(10, 2))
        AS vidutinePlanoKaina
FROM Operatorius AS o
INNER JOIN Planas AS p
    ON p.operatoriausID = o.operatoriausID
GROUP BY o.operatoriausID, o.operatoriausPavadinimas
ORDER BY vidutinePlanoKaina DESC;

-- 10.
SELECT
    o.operatoriausPavadinimas,
    COUNT(DISTINCT op.papildomosPaslaugosID) AS papildomuPaslauguKiekis
FROM Operatorius AS o
LEFT JOIN OperatoriausPapildomaPaslauga AS op
    ON op.operatoriausID = o.operatoriausID
GROUP BY o.operatoriausID, o.operatoriausPavadinimas
ORDER BY o.operatoriausPavadinimas;

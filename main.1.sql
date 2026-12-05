SELECT point, date, out
FROM Outcome_o
WHERE out > 2000
ORDER BY date DESC;

SELECT name
FROM Ships
WHERE LENGTH(name) - LENGTH(REPLACE(LOWER(name), 'e', '')) = 2;

SELECT p.maker, p.type, l.speed, l.hd
FROM Laptop l
JOIN Product p ON p.model = l.model
WHERE l.hd >= 10;

SELECT DISTINCT maker
FROM Product
WHERE type = 'PC'
  AND maker NOT IN (SELECT maker FROM Product WHERE type = 'Laptop');

SELECT DISTINCT p.maker
FROM Product p
JOIN Laptop l ON l.model = p.model
WHERE l.speed <= 500;

SELECT ship, battle,
       CASE result
           WHEN 'sunk' THEN 'потоплений'
           WHEN 'damaged' THEN 'пошкоджений'
           WHEN 'OK' THEN 'цілий'
       END AS result
FROM Outcomes;

SELECT model, price
FROM Printer
WHERE price = (SELECT MAX(price) FROM Printer);

SELECT DISTINCT p.maker,
       (SELECT MIN(pc.price)
        FROM PC pc
        JOIN Product p2 ON p2.model = pc.model
        WHERE p2.maker = p.maker) AS min_price
FROM Product p
WHERE p.type = 'PC';

SELECT s.name, c.numGuns, c.bore, c.displacement, c.type, c.country, s.launched, s.class
FROM Ships s
JOIN Classes c ON c.class = s.class
WHERE (CASE WHEN c.numGuns = 12 THEN 1 ELSE 0 END
     + CASE WHEN c.bore = 16 THEN 1 ELSE 0 END
     + CASE WHEN c.displacement = 46000 THEN 1 ELSE 0 END
     + CASE WHEN c.type = 'bc' THEN 1 ELSE 0 END
     + CASE WHEN c.country = 'Gt.Britain' THEN 1 ELSE 0 END
     + CASE WHEN s.launched = 1941 THEN 1 ELSE 0 END
     + CASE WHEN s.class = 'North Carolina' THEN 1 ELSE 0 END) >= 4;

SELECT c.class, COUNT(t.name) AS ship_count
FROM Classes c
LEFT JOIN (SELECT s.name, s.class
           FROM Ships s
           UNION
           SELECT o.ship, o.ship
           FROM Outcomes o
           WHERE EXISTS (SELECT 1 FROM Classes c2 WHERE c2.class = o.ship)
             AND NOT EXISTS (SELECT 1 FROM Ships s2 WHERE s2.name = o.ship)) t
       ON t.class = c.class
GROUP BY c.class;
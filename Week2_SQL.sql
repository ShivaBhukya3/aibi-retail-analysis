-- SQL practice | SQLite | DB Browser for SQLite
-- Run Part A on chinook.db and Part B on sql-murder-mystery.db.
-- Select one statement at a time and run it to see its result grid.
-- The two databases are independent. No ATTACH or write access is needed.
-- Part A | https://www.kaggle.com/datasets/alaasedeeq/chinook
-- Use the download with singular table names (Customer, Invoice, Track).

-- Query 1: Which customers are based in Germany?
SELECT CustomerId, FirstName, LastName, City
FROM Customer
WHERE Country = 'Germany';

-- Query 2: Which US invoices reached 15 dollars?
SELECT InvoiceId, BillingCity, Total
FROM Invoice
WHERE BillingCountry = 'USA' AND Total >= 15;

-- Query 3: Show the five largest invoices, breaking ties by ID.
SELECT InvoiceId, BillingCountry, Total
FROM Invoice
ORDER BY Total DESC, InvoiceId
LIMIT 5;

-- Query 4: Rank countries by billed sales and count invoices.
SELECT BillingCountry, COUNT(*) AS invoices,
       ROUND(SUM(Total), 2) AS sales
FROM Invoice
GROUP BY BillingCountry
ORDER BY sales DESC, BillingCountry;

-- Query 5: What was the average invoice by year?
SELECT strftime('%Y', InvoiceDate) AS year,
       COUNT(*) AS invoices, ROUND(AVG(Total), 2) AS avg_bill
FROM Invoice
GROUP BY strftime('%Y', InvoiceDate)
ORDER BY year;

-- Query 6: Which countries have at least 20 invoices?
SELECT BillingCountry, COUNT(*) AS invoices
FROM Invoice
GROUP BY BillingCountry
HAVING COUNT(*) >= 20
ORDER BY invoices DESC, BillingCountry;

-- Query 7: Link the five largest invoices to their customers.
SELECT i.InvoiceId, c.FirstName, c.LastName, i.Total
FROM Invoice AS i
INNER JOIN Customer AS c ON c.CustomerId = i.CustomerId
ORDER BY i.Total DESC, i.InvoiceId
LIMIT 5;

-- Query 8: Which five genres earned the most from track sales?
SELECT g.Name AS genre, SUM(l.Quantity) AS units,
       ROUND(SUM(l.Quantity * l.UnitPrice), 2) AS sales
FROM InvoiceLine AS l
INNER JOIN Track AS t ON l.TrackId = t.TrackId
INNER JOIN Genre AS g ON t.GenreId = g.GenreId
GROUP BY g.GenreId, g.Name
ORDER BY sales DESC, genre
LIMIT 5;

-- Query 9: Keep artists without albums and count only matched IDs.
SELECT a.Name AS artist, COUNT(b.AlbumId) AS albums
FROM Artist AS a
LEFT JOIN Album AS b ON a.ArtistId = b.ArtistId
GROUP BY a.ArtistId, a.Name
ORDER BY albums, artist
LIMIT 5;

-- Query 10: Which invoices exceed the overall average bill?
SELECT InvoiceId, BillingCountry, Total
FROM Invoice
WHERE Total > (SELECT AVG(Total) FROM Invoice)
ORDER BY Total, InvoiceId;

-- Part B | Switch databases before running the statements below.
-- https://mystery.knightlab.com/sql-murder-mystery.db
-- Knight Lab, SQL Murder Mystery | https://mystery.knightlab.com/

-- A: Find the report and the directions to both witnesses.
SELECT description
FROM crime_scene_report
WHERE type = 'murder' AND city = 'SQL City' AND date = 20180115;

-- B: Find the last house and the named witness, then read both interviews.
SELECT p.name, i.transcript
FROM person AS p JOIN interview AS i ON i.person_id = p.id
WHERE (p.address_street_name = 'Northwestern Dr'
       AND p.address_number = (SELECT MAX(address_number) FROM person
                               WHERE address_street_name = 'Northwestern Dr'))
   OR (p.address_street_name = 'Franklin Ave' AND p.name LIKE 'Annabel%');

-- SQL Murder Mystery Solution
-- C: Match the gold bag, gym visit and partial plate to one person.
SELECT p.id, p.name, m.id AS gym_id, d.plate_number
FROM person AS p
JOIN get_fit_now_member AS m ON m.person_id = p.id
JOIN get_fit_now_check_in AS c ON c.membership_id = m.id
JOIN drivers_license AS d ON d.id = p.license_id
WHERE m.id LIKE '48Z%' AND m.membership_status = 'gold'
  AND c.check_in_date = 20180109 AND d.plate_number LIKE '%H42W%';

-- D: Read the suspect's interview using the ID returned by C.
SELECT transcript FROM interview WHERE person_id = 67318;

-- E: Who hired the killer? Count distinct concert dates in December.
SELECT p.id, p.name, COUNT(DISTINCT f.date) AS visits
FROM person AS p
JOIN drivers_license AS d ON d.id = p.license_id
JOIN facebook_event_checkin AS f ON f.person_id = p.id
WHERE d.gender = 'female' AND d.hair_color = 'red'
  AND d.height BETWEEN 65 AND 67
  AND d.car_make = 'Tesla' AND d.car_model = 'Model S'
  AND f.event_name = 'SQL Symphony Concert'
  AND f.date BETWEEN 20171201 AND 20171231
GROUP BY p.id, p.name
HAVING COUNT(DISTINCT f.date) = 3;

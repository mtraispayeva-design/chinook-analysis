--1. Top 5 artists by playlist inclusion

SELECT a.name AS artist_name, COUNT(pt.trackid) AS track_qty
FROM da-nfactorial.chinook.track t
JOIN da-nfactorial.chinook.playlisttrack pt
  ON pt.trackid = t.trackid
JOIN da-nfactorial.chinook.album l
  ON l.albumid = t.albumid
JOIN da-nfactorial.chinook.artist a
  ON a.artistid = l.artistid
GROUP BY a.name
ORDER BY track_qty DESC
LIMIT 5;


--2. Artists with >30 unsold tracks

SELECT 
  a.name AS artist_name, 
  COUNT(t.trackid) AS track_qty
FROM da-nfactorial.chinook.track t
LEFT JOIN da-nfactorial.chinook.invoiceline l ON l.trackid = t.trackid
JOIN da-nfactorial.chinook.album b ON b.albumid = t.albumid
JOIN da-nfactorial.chinook.artist a ON a.artistid = b.artistid
WHERE l.invoiceid IS NULL
GROUP BY a.artistid, a.name
HAVING track_qty > 30
ORDER BY track_qty DESC;


-- 3. Monthly Business KPIs (AOV, ARPU, Revenue)

SELECT 
  DATE(DATE_TRUNC(i.invoicedate, MONTH)) AS month,
  ROUND(SUM(i.total)/COUNT(i.invoiceid), 2) AS aov, 
  ROUND(SUM(i.total)/COUNT(DISTINCT i.customerid), 2) AS arpu, 
  SUM(l.quantity) AS quantity_sold, 
  ROUND(SUM(i.total), 2) AS revenue
FROM da-nfactorial.chinook.invoice i
JOIN da-nfactorial.chinook.invoiceline l ON i.invoiceid = l.invoiceid
GROUP BY month
ORDER BY month;


--4. Employee sales performance by month

SELECT 
  e.firstname, 
  e.lastname, 
  DATE(DATE_TRUNC(invoicedate, MONTH)) AS month, 
  ROUND(SUM(i.total), 2) AS revenue_generated
FROM da-nfactorial.chinook.employee e
JOIN da-nfactorial.chinook.customer c ON c.supportrepid = e.employeeid
JOIN da-nfactorial.chinook.invoice i ON i.customerid = c.customerid
GROUP BY e.firstname, e.lastname, month
ORDER BY month, revenue_generated DESC;


--5. Employees outperforming company average check
SELECT 
  e.firstname, 
  e.lastname, 
  ROUND(SUM(i.total), 2) AS revenue_generated, 
  AVG(i.total) AS avg_revenue
FROM da-nfactorial.chinook.employee e
JOIN da-nfactorial.chinook.customer c ON c.supportrepid = e.employeeid
JOIN da-nfactorial.chinook.invoice i ON i.customerid = c.customerid
GROUP BY e.firstname, e.lastname
HAVING avg_revenue > (SELECT AVG(i.total) FROM da-nfactorial.chinook.invoice i)
ORDER BY revenue_generated DESC;


-- 6. Popularity by Media Type

SELECT 
  m.name AS mediatype_name, 
  SUM(l.quantity) AS quantity_sold
FROM da-nfactorial.chinook.mediatype m
JOIN da-nfactorial.chinook.track t ON m.mediatypeid = t.mediatypeid
JOIN da-nfactorial.chinook.invoiceline l ON l.trackid = t.trackid
GROUP BY m.name
ORDER BY quantity_sold DESC;


-- 7. Count of invoices per country

SELECT BillingCountry, COUNT(DISTINCT invoiceid) AS Invoices
FROM da-nfactorial.chinook.invoice
GROUP BY BillingCountry
ORDER BY Invoices DESC;


-- 8. City with the highest total sales (Best place for a music festival)

SELECT BillingCity, ROUND(SUM(total), 2) AS invoice_totals
FROM da-nfactorial.chinook.invoice
GROUP BY BillingCity
ORDER BY invoice_totals DESC
LIMIT 1;


-- 9. Top customer by total spending

SELECT
  c.firstname, 
  c.lastname, 
  ROUND(SUM(i.total), 2) AS total_spent
FROM da-nfactorial.chinook.customer c
JOIN da-nfactorial.chinook.invoice i
  ON i.customerid = c.customerid
GROUP BY c.firstname, c.lastname
ORDER BY total_spent DESC
LIMIT 1;


-- 10. Tracks longer than the average song length

SELECT TrackID, Name, Milliseconds
FROM da-nfactorial.chinook.track
WHERE milliseconds > (SELECT AVG(milliseconds) FROM da-nfactorial.chinook.track)
ORDER BY milliseconds DESC;


-- 11. Customer contact list for Rock music listeners

SELECT c.email, c.firstname, c.lastname, g.name AS genre_name
FROM da-nfactorial.chinook.customer c
JOIN da-nfactorial.chinook.invoice i
  ON c.customerid = i.customerid
JOIN da-nfactorial.chinook.invoiceline l
  ON l.invoiceid = i.invoiceid
JOIN da-nfactorial.chinook.track t
  ON l.trackid = t.trackid
JOIN da-nfactorial.chinook.genre g
  ON g.genreid = t.genreid
WHERE g.name = 'Rock'
GROUP BY c.email, c.firstname, c.lastname, g.name
ORDER BY email;


-- 12. Top 10 artists by track count in Rock genre

SELECT a.name AS artist, g.name AS genre, COUNT(t.trackid) AS track_qty
FROM da-nfactorial.chinook.artist a
JOIN da-nfactorial.chinook.album b
  ON a.artistid = b.artistid
JOIN da-nfactorial.chinook.track t
  ON b.albumid = t.albumid
JOIN da-nfactorial.chinook.genre g
  ON t.genreid = g.genreid
WHERE g.name = 'Rock'
GROUP BY a.name, g.name
ORDER BY track_qty DESC
LIMIT 10;


-- 13. Top customer for the artist who earned the most

WITH
  top_artist AS (
    SELECT a.artistid, a.name AS artist, SUM(l.unitprice * l.quantity) AS earned
    FROM da-nfactorial.chinook.artist a
    JOIN da-nfactorial.chinook.album b
      ON a.artistid = b.artistid
    JOIN da-nfactorial.chinook.track t
      ON b.albumid = t.albumid
    JOIN da-nfactorial.chinook.invoiceline l
      ON l.trackid = t.trackid
    GROUP BY a.artistid, a.name
    ORDER BY earned DESC
    LIMIT 1
  )
SELECT a.name AS artist, CONCAT(c.firstname, ' ', c.lastname) AS customer, SUM(l.unitprice * l.quantity) AS total_spent
FROM da-nfactorial.chinook.customer c
JOIN da-nfactorial.chinook.invoice i
  ON c.customerid = i.customerid
JOIN da-nfactorial.chinook.invoiceline l
  ON i.invoiceid = l.invoiceid
JOIN da-nfactorial.chinook.track t
  ON l.trackid = t.trackid
JOIN da-nfactorial.chinook.album b
  ON b.albumid = t.albumid
JOIN da-nfactorial.chinook.artist a
  ON a.artistid = b.artistid
JOIN top_artist ta
  ON a.artistid = ta.artistid
WHERE a.name = ta.artist
GROUP BY a.name, c.firstname, c.lastname
ORDER BY total_spent DESC
LIMIT 1;


-- 14. Most popular music genre per country

WITH 
top_genre AS (
  SELECT 
    i.billingcountry AS country, 
    g.name AS genre_name, 
    COUNT(l.invoicelineid) AS genre_qty
  FROM da-nfactorial.chinook.genre g
  JOIN da-nfactorial.chinook.track t
    ON g.genreid = t.genreid
  JOIN da-nfactorial.chinook.invoiceline l
    ON l.trackid = t.trackid
  JOIN da-nfactorial.chinook.invoice i
    ON i.invoiceid = l.invoiceid
  GROUP BY i.billingcountry, g.genreid, g.name
  ORDER BY i.billingcountry, genre_qty DESC
),
top_genre_ranked AS (
  SELECT 
    *, 
    RANK() OVER (PARTITION BY country ORDER BY genre_qty DESC) AS rank
  FROM top_genre
)
SELECT 
  country, 
  genre_name, 
  genre_qty
FROM top_genre_ranked
WHERE rank = 1
ORDER BY genre_qty DESC;


-- 15. Top spender per country

WITH 
top_spenders AS (
  SELECT c.country, CONCAT(c.firstname, ' ', c.lastname) AS full_name, ROUND(SUM(i.total), 2) AS total_spent
  FROM da-nfactorial.chinook.customer c
  JOIN da-nfactorial.chinook.invoice i ON c.customerid = i.customerid
  GROUP BY c.country, full_name
  ORDER BY c.country, total_spent DESC
),
ranked_spenders AS (
  SELECT *, RANK() OVER (PARTITION BY country ORDER BY total_spent DESC) AS rank
  FROM top_spenders
)
SELECT country, full_name, total_spent
FROM ranked_spenders
WHERE rank = 1
ORDER BY total_spent DESC;



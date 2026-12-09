use sakila;
/* SUBCONSULTAS
parte1:
tipo 1-> devuelve una tabla
tipo 2 -> Devuelve un unico valor : SELECT COUNT(*) FROM film;
tipo 3 -> devuelve una columna: SELECT name FROM actor;
parte2:
SELECT
FROM tabla | tipo1
WHERE category_id - 7 |tipo2
	OR NAME IN lista | tipo3
 */   
    
-- CONSULTAS DE PRACTICA PARA SUBCONSULTAS.
-- 1)

SELECT category_id, COUNT(distinct film_id)
FROM film_category
GROUP BY category_id
HAVING COUNT(distinct film_id) >= 65;

-- subconsulta ->
SELECT film_id, title, length
FROM film join film_category USING(film_id)
WHERE category_id IN (
SELECT category_id FROM film_category
GROUP BY category_id
HAVING COUNT(distinct film_id) >= 65)
GROUP BY title, film_id
ORDER BY title, film_id;

-- 2)
SELECT customer_id
FROM payment
GROUP BY customer_id 
HAVING sum(amount) > 180;

SELECT customer_id, payment_id, payment_date, amount
from payment
WHERE customer_id IN (
SELECT customer_id
FROm payment
GROUP BY customer_id
HAVING sum(amount) > 180)
ORDER BY customer_id, payment_id,payment_date;

-- 3)
SELECT num_alquileres, count(customer_id)
FROM 
(SELECT customer_id, COUNT(rental_id) as num_alquileres
FROM rental
GROUP BY customer_id) as num_alquileres_por_clientes
GROUP BY num_alquileres
ORDER BY num_alquileres ASC;


WITH num_alquileres_por_clientes AS
(SELECT customer_id, COUNT(rental_id) as num_alquileres
FROM rental
GROUP BY customer_id)
SELECT nun_alquileres, COUNT(customer_id)
FROM num_alquileres_por_clientes
GROUP BY num_alquileres
ORDER BY num_alquileres ASC;

-- 4)
/* SELECT store_id, SUM(amount) AS tota_pagado_clientes, COUNT(DISTINCT inventory_id) AS num_copias
FROM inventory JOIN store USING(store_id) 
LEFT JOIN customer USING(store_id)
JOIN payment USING(customer_id)
GROUP BY store_id, amount
ORDER BY store_id;
 ERROR A LA HORA DE DECLARAR ALIAS
*/
with pagos as(SELECT c.store_id, SUM(amount) AS total_pagado_clientes
FROM customer c JOIN payment p USING(customer_id)
GROUP BY store_id
ORDER BY store_id),
copias AS (SELECT store_id, COUNT(DISTINCT inventory_id) AS num_copias
FROM inventory
GROUP BY store_id)
SELECT *
FROM pagos JOIN copias USING(store_id);

-- 5)
WITH duracion_superior AS (select film_id,title, length AS duracion
FROM film
WHERE length > (SELECT avg(length) from film)
order by length DESC, film_id ASC)
SELECT *
FROM duracion_superior;

-- 6)
SELECT customer_id, first_name,last_name,SUM(amount) AS total_pagado
FROM customer JOIN payment USING(customer_id)
GROUP BY customer_id
having SUM(amount) > (SELECT SUM(amount) from payment) / (SELECT COUNT(customer_id) FROM customer)
ORDER BY total_pagado DESC, customer_id ASC;

-- 7)
WITH coste_medio AS (SELECT film_id, title,rating, replacement_cost
FROM film
WHERE replacement_cost > (SELECT AVG(replacement_cost) FROM film)
GROUP by film_id
ORDER BY rating, replacement_cost DESC, film_id)
SELECT *
FROM coste_medio;
-- mi intento...

-- el del profe:
WITH media_por_rating AS (select RATING, avg(replacement_cost) AS media_subq
	From FILM
	group by rating)
SELECT film_id, title, rating, replacement_cost,media_por_rating.media_subq
FROM film JOIN media_por_rating USING(rating)
WHERE replacement_cost > media_por_rating.media_subq
ORDER BY rating, replacement_cost DESC, film_id;

-- 8)
with total_importe AS(



/* BLOQUE 2
Consulta 1
Obtén los actores que hayan participado en al menos una película alquilada 30 veces o
más en total. Cuenta cada rental_id una vez, en cualquier tienda y tanto si está devuelto
como si no. Muestra actor_id, first_name y last_name, una sola vez por actor aunque
varias de sus películas cumplan la condición. Las películas sin alquileres no cumplen.
Ordena por last_name, first_name y actor_id.
*/
WITH actores_part AS
(SELECT actor_id,first_name,last_name, COUNT(DISTINCT rental_id) AS num_copias
FROM actor JOIN film_actor USING(actor_id)
JOIN film USING(film_id) JOIN inventory USING(film_id)
LEFT JOIN rental USING(inventory_id)
GROUP BY last_name, actor_id, first_name
HAVING COUNT(DISTINCT rental_id) >= 30)
	SELECT distinct actor_id,first_name,last_name
	FROM actores_part
	ORDER BY last_name,first_name, actor_id;

WITH actores_alq AS (
	select film_id FROM inventory
    LEFT JOIN rental USING(inventory_id)
    GROUP BY film_id
    HAVING COUNT(DISTINCT rental_id) >= 30)
Select distinct actor_id, first_name,last_name
FROM actor JOIN film_actor USING(actor_id)
JOIN actores_alq USING(film_id)
ORDER BY last_name ASC, first_name ASC, actor_id;

USE sakila;
-- Consulta 21 — Copias en la tienda 1
SELECT film.film_id,film.title,film.rating,COUNT(inventory.inventory_id) AS num_ejemplares
FROM film LEFT JOIN inventory ON film.film_id = inventory.film_id AND inventory.store_id = 1
WHERE film.rating IN ('PG', 'PG-13')
GROUP BY film.film_id, film.title, film.rating
HAVING COUNT(inventory.inventory_id) < 3
ORDER BY num_ejemplares ASC, film.title ASC;
-- Consulta 22 — Películas sin copias en la tienda 2
SELECT film.film_id, film.title,film.length, COUNT(inventory.inventory_id) AS num_ejemplares
FROM inventory RIGHT JOIN film ON inventory.film_id = film.film_id AND inventory.store_id = 2
WHERE film.length >= 120
GROUP BY film.film_id, film.title, film.length
HAVING COUNT(inventory.inventory_id) = 0
ORDER BY film.title ASC;
-- Consulta 23:
SELECT customer.customer_id, CONCAT(first_name,' ',last_name), COUNT(rental.rental_id) AS num_alquileres
FROM customer LEFT JOIN rental ON customer.customer_id = rental.customer_id AND YEAR(rental.rental_date) = 2005 AND MONTH(rental.rental_date) = 5
WHERE customer.store_id = 1 AND customer.active = 1
GROUP BY customer.customer_id, customer.first_name, customer.last_name
HAVING COUNT(rental.rental_id) < 3
ORDER BY num_alquileres ASC, customer.customer_id ASC;
-- Consulta 24:
SELECT customer.customer_id, customer.first_name, customer.last_name, COUNT(payment.payment_id) AS num_pagos, SUM(payment.amount) AS importe_total
FROM customer LEFT JOIN payment
    ON customer.customer_id = payment.customer_id AND payment.amount >= 6
GROUP BY customer.customer_id, customer.first_name, customer.last_name
ORDER BY num_pagos DESC, customer.customer_id ASC;
-- Consulta 25:
SELECT film.film_id, film.title, film.rating,count(inventory.inventory_id),COUNT(distinct inventory.inventory_id), COUNT(distinct rental.rental_id) AS num_alquileres
FROM film LEFT JOIN inventory
ON film.film_id = inventory.film_id AND inventory.store_id = 1
LEFT JOIN rental
ON inventory.inventory_id = rental.inventory_id AND YEAR(rental.rental_date) = 2005 AND MONTH(rental.rental_date) = 05
WHERE film.rating = 'PG-13' AND film.length >= 90
GROUP BY film.film_id, film.title, film.rating, film.length
HAVING COUNT(rental.rental_id) < 5
ORDER BY num_alquileres ASC, film.title ASC;
-- Consulta 26:
SELECT actor.actor_id, CONCAT(first_name,' ',last_name), COUNT(film.film_id) AS num_peliculas_r
FROM film RIGHT JOIN film_actor
ON film.film_id = film_actor.film_id
AND film.rating = 'R' RIGHT JOIN actor
ON film_actor.actor_id = actor.actor_id
WHERE actor.last_name LIKE 'B%'
GROUP BY actor.actor_id, actor.first_name, actor.last_name
HAVING COUNT(film.film_id) >= 4
ORDER BY num_peliculas_r DESC, actor.actor_id ASC;
-- Consulta 27:
SELECT film.film_id,film.title,COUNT(DISTINCT rental.rental_id) AS num_alquileres, COUNT(payment.payment_id) AS num_pagos, SUM(payment.amount) AS importe_total
FROM film LEFT JOIN inventory USING (film_id)
LEFT JOIN rental USING (inventory_id)
LEFT JOIN payment USING (rental_id)
WHERE film.rating = 'R' AND film.length >= 120 AND (inventory.store_id = 2 OR inventory.store_id IS NULL)
AND (
(YEAR(rental_date) >= '2005' AND MONTH(rental_date) < '2005-06-01')
OR rental_id IS NULL
)
AND (payment.amount >= 4 OR payment.payment_id IS NULL)
GROUP BY film.film_id, film.title
HAVING COUNT(DISTINCT rental.rental_id) < 3
ORDER BY num_alquileres DESC, film.title ASC;
/*
He tenido algunos problemas a la hora de cambiar de ON a Using y he tenido que recibir una ayudita de mi becario porque no me salia igual como lo hacia en clase aunque tuviera el resultado
correcto salia más columnas que lo que tendria que salir en los resultados esperados
*/
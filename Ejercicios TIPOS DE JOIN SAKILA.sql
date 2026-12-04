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
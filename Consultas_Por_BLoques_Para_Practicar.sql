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
/*with datos_cliente AS (Select store_id, COUNT(customer_id), first_name, last_name 
FROM customer
GROUP BY store_id, customer_id),
total_importe AS(SELECT customer_id, SUM(amount) AS total_pagado from payment
group by customer_id)
SELECT *
from datos_cliente JOIN total_importe USING(customer_id)
ORDER BY store_id, customer_id;

with total_clientes AS (SELECT store_id, customer_id, first_name, last_name, SUM(amount) as total_pagado
FROM customer
LEFT JOIN payment USING(customer_id)
GROUP BY store_id, customer_id),
todo_tienda AS(SELECT store_id, MAX(total_pagado), COUNT(customer_id) AS num_clientes
FROM total_clientes
GROUP BY store_id)
SELECT store_id, customer_id, first_name, last_name, total_pagado
FROM total_clientes JOIN todo_tienda USING(store_id)
WHERE 
*/


/* BLOQUE 2
-- Consulta 1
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
-- mi intento
WITH actores_alq AS (
	select film_id FROM inventory
    LEFT JOIN rental USING(inventory_id)
    GROUP BY film_id
    HAVING COUNT(DISTINCT rental_id) >= 30)
Select distinct actor_id, first_name,last_name
FROM actor JOIN film_actor USING(actor_id)
JOIN actores_alq USING(film_id)
ORDER BY last_name ASC, first_name ASC, actor_id;
-- intento mio ayudado
/*
-- Consulta 2
Obtén las copias físicas de películas en cuyo reparto participe al menos un actor cuya
filmografía tenga una duración media estrictamente superior a 130 minutos. Para calcular la media de un actor, cuenta cada uno de sus títulos una vez, aunque no tenga
copias ni alquileres, e ignora duraciones nulas; un actor sin duración conocida no cumple.
Muestra inventory_id, film_id y store_id, una fila por copia, aunque varios actores del
título cumplan la condición. Incluye las copias nunca alquiladas. Ordena por film_id,
store_id e inventory_id
*/
/*with actores_part AS (SELECT inventory_id,film_id,store_id
from film 
JOIN inventory USING(film_id)
RIGHT JOIN rental USING(inventory_id)
GROUP BY inventory_id)
SELECT inventory_id, film_id, store_id, duracion,
duracion_prom AS (SELECT AVG(length) AS duracion
FROM film
WHERE length > (SELECT * FROM actor JOIN film_actor USING(actor_id) WHERE COUNT(film_id) >= 1) 
from actores_part
ORDER BY film_id, inventory_id, store_id);
*/

SELECT DISTINCT inventory_id, film_id, store_id
FROM inventory JOIN film USING(film_id)
JOIN film_actor USING(film_id)
WHERE actor_id IN (select actor_id 
					FROM film_actor JOIN film USING(film_id)
					GROUP BY actor_id
					HAVING AVG(length) > 130)
ORDER BY film_id, store_id,inventory_id;

/*
duracion_media AS(SELECT ROUND(length) AS duracion
FROM film
WHERE length > (SELECT * FROM actor JOIN film_actor USING(actor_id) WHERE COUNT(film_id) >= 1)
*/
/*
Consulta 3
Para cada clasificación por edades (rating) presente en el catálogo, muestra rating,
minimo_actores, maximo_actores y numero_peliculas. Los dos primeros valores son el
menor y el mayor número de actores distintos en el reparto de una película de esa
clasificación; el último es su número de títulos. Cada película cuenta una vez, tenga o
no inventario o alquileres; las películas sin reparto tienen cero actores. Si hay películas
con rating nulo, reúne esas películas en una fila propia. No muestres clasificaciones sin
películas. Ordena primero la fila de valor nulo si existe y después las clasificaciones en el
orden de Sakila: G, PG, PG-13, R y NC-17
*/
with num_actor_por_peli_rating AS (
SELECT film_id,rating,COUNT(actor_id) AS num_actores
FROM film_actor RIGHT JOIN film USING(film_id)
GROUP BY film_id)
SELECT film.rating,COUNT(film_id),MIN(num_actores),MAX(num_actores)
FROM film LEFT JOIN num_actor_por_peli_rating USING(film_id)
GROUP BY rating;

/*
Bloque 3
Consulta 1
Obtén los clientes residentes en países donde exista al menos un cliente registrado cuyo importe total pagado sea igual o superior a 200. 
Ese cliente de referencia puede ser el propio cliente mostrado y puede estar activo o inactivo. 
Su total incluye todos sus pagos, también los que no tienen alquiler asociado. 
La residencia se determina mediante customer.address_id, address.city_id y city.country_id. 
Muestra customer_id, first_name, last_name y country, una sola vez por cliente, aunque en su país existan varios clientes que alcancen 200.
El cliente mostrado no necesita tener pagos ni alquileres.
Excluye a quienes no tengan un país identificable. Ordena por country y customer_id.
*/
WITH pagos_superiores AS(SELECT customer_id, SUM(amount)
FROM payment
GROUP BY customer_id
HAVING SUM(amount) >= 200),
paises_distintos AS (SELECT DISTINCT country_id
FROM pagos_superiores JOIN customer USING(customer_id)
JOIN address USING(address_id)
JOIN city USING(city_id))
SELECT customer_id, first_name, last_name, country
FROM customer JOIN address USING(address_id)
JOIN city USING(city_id)
JOIN country USING(country_id)
RIGHT JOIN paises_distintos USING(country_id)
WHERE customer.active = 1 or 0
ORDER BY country, customer_id;
/*
Consulta 3
Construye la distribución de copias físicas según su número de alquileres. Muestra
numero_alquileres y numero_copias, con una fila por cada cantidad que tenga al menos una copia. 
Incluye todas las filas de inventory, asignando cero a las copias nunca alquiladas. Cada rental_id cuenta una vez, esté devuelto o pendiente. 
Si el inventario está vacío, el resultado estará vacío. 
Ordena por numero_alquileres ascendente.
*/
/*WITH numero_alquil AS (SELECT COUNT(inventory_id) AS numero_alquileres, rental_id FROM inventory
JOIN rental USING(inventory_id)
GROUP BY rental_id),
numero_copias AS(SELECT COUNT(DISTINCT rental_id) AS numero_copy FROM rental
GROUP BY inventory_id
HAVING COUNT(inventory_id) = 1)
SELECT numero_alquileres, numero_copy
FROM numero_alquil JOIN numero_copias USING(rental_id)
ORDER BY numero_alquileres ASC;
ERROR al aplicar la subconsulta
*/
WITH alquileres_copias AS (
SELECT inventory_id, COUNT(DISTINCT rental_id) AS numero_alquileres
FROM inventory LEFT JOIN rental USING(inventory_id)
GROUP BY inventory_id)
SELECT numero_alquileres, COUNT(inventory_id) AS numero_copias
FROM alquileres_copias
GROUP BY numero_alquileres
ORDER BY numero_alquileres;
/*
Consulta 5
Obtén los clientes que hayan realizado al menos un pago cuyo amount sea igual al mayor importe de pago individual registrado en todo el sistema.
Para cada uno muestra customer_id, first_name, last_name y total_pagado, que debe sumar todos sus pagos,
no solo los de importe máximo, incluidos los que no tienen alquiler asociado.
Incluye todos los clientes empatados en haber abonado ese importe máximo, una vez por cliente.
Si no hay pagos, el resultado estará vacío. Ordena por total_pagado descendente y customer_id ascendente.
*/
SELECT


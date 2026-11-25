USE sakila;
# 20 ejercicios de 

#Todos los ejercicios producen filas y contienen al menos una fila con un NULL generado por el JOIN,
#según los recuentos contrastados contra el volcado de Sakila.

#Indicación: muestra los campos que se piden, ordena según lo especificado
#y no modifiques los datos. Practica las consultas, tanto con 

### 1. Idiomas y películas 

Muestra el identificador y nombre de todos los idiomas, junto con el identificador y título de sus películas. Incluye los idiomas que no tengan películas. Ordena por idioma y título.

### 2. Películas y ejemplares 

Muestra el identificador y título de todas las películas y el identificador de cada ejemplar del inventario. Incluye las películas sin ejemplares. Ordena por título y ejemplar.

### 3. Películas y reparto 

# Muestra el identificador y título de todas las películas, junto con los identificadores de los actores que participan en ellas. Incluye las películas sin actores. Ordena por título y actor.
SELECT *
FROM film_actor RIGHT JOIN film USING(film_id)
WHERE film_actor.actor_id is null;

### 4. Ciudades y direcciones 

# Muestra el identificador y nombre de todas las ciudades, junto con el identificador y texto de las direcciones registradas. Incluye ciudades sin direcciones. Ordena por ciudad y dirección.
SELECT city_id, city, address_id, address, country.*
FROM city LEFT JOIN address USING(city_id)
JOIN country USING(country_id)
WHERE address_id is null
ORDER BY address_id;

-- mucho cuidao de cara a un futuro examen.

### 5. Ejemplares y alquileres 

## Muestra el identificador de todos los ejemplares, su película y el identificador de cada alquiler registrado. Incluye los ejemplares nunca alquilados. Ordena por identificador de ejemplar y alquiler.


### 6. Inventario de la tienda 1 

#Muestra todas las películas y los identificadores de los ejemplares disponibles en la tienda 1. Incluye las películas sin ejemplares en esa tienda, aunque tengan en otra. Ordena por título y ejemplar.

### 7. Alquileres de mayo de 2005 

# Muestra el identificador, nombre y apellidos de todos los clientes y los alquileres que realizaron en mayo de 2005, con su fecha. Incluye clientes sin alquileres ese mes. Ordena por cliente y fecha.
SELECT customer_id, CONCAT(first_name,' ',last_name),rental_date
FROM customer RIGHT JOIN rental USING(customer_id)
WHERE YEAR(rental_date) = 2005 AND MONTH(rental_date) = 05
ORDER BY customer_id;

-- comprobar un ejemplo:
SELECT *
FROM rental r JOIN customer c ON r.rental_id = c.customer_id
WHERE YEAR(rental_date) = 2005 AND MONTH(rental_date) = 05;

-- QUEREMOS MVOER el filtro
SELECT *
FROM rental r RIGHT JOIN customer c ON (r.rental_id = c.customer_id AND YEAR(rental_date) = 2005 AND MONTH(rental_date) = 05);


### 8. Películas por idioma 

#Muestra todos los idiomas y las películas asociadas a cada uno, incluyendo los idiomas sin películas. Esta vez la tabla de películas debe aparecer a la izquierda del JOIN. Ordena por idioma y título.



### 9. Películas y copias 

#Muestra todas las películas y sus identificadores de inventario, incluyendo las que no tienen copias. Sitúa la tabla de inventario a la izquierda del JOIN. Ordena por película y ejemplar.

### 10. Películas y asociaciones con actores 

#Muestra todas las películas y sus identificadores de actores asociados, incluidas las que no tienen ninguno. Sitúa la tabla intermedia de actores a la izquierda. Ordena por título.

### 11. Ciudades y direcciones 

#Muestra todas las ciudades y sus direcciones, incluidas las ciudades sin direcciones. Sitúa la tabla de direcciones a la izquierda del JOIN. Ordena por ciudad y dirección.

### 12. Alquileres por ejemplar 

# Muestra cada ejemplar del inventario y los identificadores de sus alquileres, incluyendo los nunca alquilados. Sitúa rental a la izquierda del JOIN. Ordena por ejemplar y alquiler.

### 13. Ejemplares de la tienda 2 

#Muestra todas las películas y sus ejemplares de la tienda 2, incluyendo las películas que no tengan ejemplares en esa tienda. Sitúa inventory a la izquierda del JOIN. Ordena por título y ejemplar.

### 14. Idiomas sin películas 

#Muestra exclusivamente el identificador y nombre de los idiomas que no tienen películas asociadas. Incluye el identificador de la película en la salida para apreciar el valor nulo. Ordena por idioma.

### 15. Películas sin inventario 

#Muestra exclusivamente el identificador y título de las películas que carecen de ejemplares. Incluye también inventory_id en la salida. Utiliza 

### 16. Películas sin actores 

#Muestra exclusivamente las películas sin actores asociados. Devuelve identificador, título y el identificador del actor, y ordena por título.

### 17. Ejemplares nunca alquilados 

#Muestra exclusivamente los ejemplares que nunca se han alquilado. Devuelve el identificador del ejemplar, su película y el identificador del alquiler (nulo). Utiliza 

### 18. Ciudades sin direcciones (agrupación) 

#Muestra las ciudades que no tienen ninguna dirección registrada, junto con el número de direcciones y el máximo identificador de dirección. Ordena por ciudad.

### 19. Películas con menos de 3 copias en tienda 1 

## Muestra el identificador y título de las películas que tienen menos de tres ejemplares en la tienda 1, incluidos los que tienen cero. Añade el recuento de ejemplares y el máximo identificador de ejemplar. Ordena por recuento y título.
SELECT f.film_id, f.title, COUNT(i.inventory_id)
FROM inventory i RIGHT JOIN film f ON i.film_id = f.film_id  AND i.store_id = 1
GROUP BY f.film_id
HAVING count(i.inventory_id) < 3; 

-- ¿Pork no con WHERE y si con ON?
-- otra solucion:
SELECT f.film_id, f.title, COUNT(i.inventory_id)
FROM inventory i RIGHT JOIN film f ON i.film_id = f.film_id  AND i.store_id = 1 OR i.store_id is NULL;

-- otra posible solución:
SELECT f.film_id,f.title,i.inventory_id,i.store_id
FROM inventory i RIGHT JOIN film f ON i.film_id = f.film_id
WHERE store_id = 1 OR store_id is null;
-- Aquí entra al cóctel toda la tabla film y toda la tabla inventory.
-- Esto da lugar a filas con store_id 1,2 o null. Como filtro en el where,
-- esas filas con store_id = 2 van a desaparecer. Si la peli no tenía copias
-- en la tienda 1, al desaparecer han desaparecido y el count no va a poder
-- contarlas porque no están.

/* como having ni where esta correcto para filtrar store_id de inventory ya que nos cargarmos el resultado de la clave primaria, colocamos
un 'AND i.store_id = 1' dentro del ON para filtrarlo dentro del propio JOIN y que salgan algunas peliculas que tengan valor 0 de peliculas
hay distintas soluciones posibles pero no suelen salir algunos identificadores ya que su ID podria ser o null o directamente 0
se puede apreciar como diferentes resultados salen como por ejemplo, sin group by, el 2 y 3 salen null y 
CON un group by sale con 0 directamente sin contar que sea null y en algunos casos 
*/

### 20. Películas jamás alquiladas (varios JOIN) 
##Muestra las películas que nunca se han alquilado, considerando todos sus ejemplares en las dos tiendas. Devuelve identificador, título, número de alquileres y máximo identificador de alquiler. Ordena por título.
SELECT f.film_id, f.title, COUNT(i.inventory_id), MAX(i.inventory_id) AS max_identificador
FROM inventory i RIGHT JOIN film f ON (i.inventory_id = f.film_id AND i.inventory_id IS NULL)
GROUP BY f.film_id, i.inventory_id
ORDER BY f.title;


SELECT f.film_id, f.title,(i.inventory_id),(i.inventory_id) AS max_identificador
FROM inventory i RIGHT JOIN film f ON (i.inventory_id = f.film_id and i.inventory_id < 0);
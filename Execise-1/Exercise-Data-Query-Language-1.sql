-- Overview
-- Seorang manager toko, baru saja direkrut oleh toko DVD Shakila. 
-- Manager tersebut diminta untuk terlebih dahulu memahami proses bisnis yang ada. Bantulah manager tersebut.

-- 1
-- Manager ingin mengetahui siapa saja customer (customer_id, first_name, last_name, active) yang aktif (active).

select customer_id, first_name, last_name, active
from customer
where active = 1;

-- 2
-- Manager ingin melihat data customer (customer_id, first_name, last_name, active) yang nama depannya berawalan dengan huruf Y.

select customer_id, first_name, last_name, active
from customer
where first_name like 'Y%';

-- 3
-- Kali ini dia ingin mengetahui pelanggan yang menyewa DVD dari toko yang berada di Queensland (store_id = 2), Urutkan berdasarkan abjad nama depan pelanggan.

select *
from customer
where store_id = 2
order by first_name;

-- 4
-- Manager Toko ingin memberikan penghargaan pegawai terbaik pada pegawai yang paling sering melayani customer. Pegawai dengan id apakah yang berhak menjadi pegawai terbaik?

select staff_id, count(amount)
from payment
group by staff_id;

-- 5
-- Manager Toko rental film ingin memberikan benefit pada customer yang telah banyak melakukan rental film dengan memberikan status membership. Bagi customer yang telah meminjam lebih dari $175 akan mendapatkan member eksklusif. 
-- Customer dengan id apa saja yang berhak mendapatkan membership eksklusif?

select customer_id, sum(amount)
from payment
group by customer_id
having sum(amount) > 175
order by sum(amount) desc;

-- 6
-- Manager ingin melakukan perangkingan durasi terhadap film dengan rating PG. Perangkingan tersebut ingin dilakukan tanpa adanya gap. Film apa yang memiliki durasi paling lama?

select title, length, rating, dense_rank() over(partition by rating order by length desc)
from film
where rating = 'PG';

-- 7
-- Berapa banyak stok film Alone Trip yang tersedia di inventory?

select film.title, count(inventory.inventory_id)
from film
inner join inventory on film.film_id = inventory.film_id
group by film.title
having film.title = 'ALONE TRIP';

-- 8
-- Siapa sajakah aktor yang memiliki peran pada film Academy Dinosaur

select actor.actor_id, actor.first_name , actor.last_name
from actor
inner join film_actor on actor.actor_id = film_actor.actor_id
where film_actor.film_id = 1;

-- 9
-- Tampilkan Top 10 kategori film yang paling banyak di rental.

select name, COUNT(category_id) AS number_rent
from rental
join inventory using (inventory_id)
join film using (film_id)
join film_category using (film_id)
join category using (category_id)
group by 1
order by 2 desc
limit 10;

-- 10
-- Kategori film apakah yang paling banyak menghasilkan sales?

select name as category, sum(amount) as total_sales
from payment
join rental using (rental_id)
join inventory using (inventory_id)
join film_category using (film_id)
join category using (category_id)
group by name
order by 2 desc;

-- 11
-- Siapakah 5 customer yang paling banyak total pembayarannya?

select customer_id, first_name || ' ' || last_name as full_name, sum(amount) as Total_Amount
from customer
join payment using (customer_id)
group by customer_id
order by 3 desc
limit 5;

-- 12
-- Manager toko ingin mengetahui tanggal dan jumlah transaksi pertama yang dilakukan oleh customer yang berasal dari Sulawesi Utara, West Java, Central Java, Jakarta Raya.

with customer_first_rent as (
select 
first_name || ' ' || last_name as full_name,
first_value(payment_date) over(partition by first_name || ' ' || last_name order by payment_date) as first_date_ranting,
first_value(amount) over(partition by first_name || ' ' || last_name order by payment_date) as amount_of_first_rent,
row_number() over(partition by first_name || ' ' || last_name order by payment_date) as rn
from payment
join customer on payment.customer_id = customer.customer_id 
join address on customer.address_id = address.address_id
WHERE district IN ('Sulawesi Utara', 'West Java', 'Central Java', 'Jakarta Raya')
)

select full_name, first_date_ranting, amount_of_first_rent
from customer_first_rent
where rn = 1
-- group by 1,2,3
order by first_date_ranting
;

-- 13
-- Manager toko berencana untuk membuat promo diskon tiap bulannya selama 5 hari. Untuk itu dia ingin mengetahui pada tanggal berapa rental banyak dilakukan oleh customer.

select to_char(rental_date, 'DD') as tanggal, count(rental_id) as n_rental
from rental
group by 1
order by 2 desc;

-- 14
-- Pada hari dimana promo discount akan dilakukan, Manager toko ingin memberikan skema diskon yang berbeda pada customernya yang ada didalam database. 
-- Skema ini bergantung pada frekuensi customer dalam menyewa film di toko tersebut.
-- Jika customer telah menyewa lebih dari 30 kali maka mendapat diskon 20%
-- Jika customer telah menyewa lebih dari 20 kali maka mendapat diskon 15%
-- Jika customer telah menyewa lebih dari 15 kali maka mendapat diskon 10%
-- Jika dibawah itu maka tidak mendapat diskon
-- Bantulah Manager toko, tampilkan informasi nama_customer, n_rent (frekuensi sewa), percent_discount.

select 
first_name || ' ' || last_name as full_name, 
count(rental_id) as n_rent,
case
when count(rental_id) > 30 then 20
when count(rental_id) > 20 and count(rental_id) <= 30 then 15
when count(rental_id) > 15 and count(rental_id) <= 20 then 10
end as percent_discount
from rental
join customer using (customer_id)
group by 1
order by 2 desc;

-- 15
-- Untuk persiapan menghadapi tanggal promo, Manager toko berencana memperbanyak film yang populer. 
-- Karena itu, Anda diminta untuk mencari film terakhir yang ditonton oleh tiap customer. 
-- Kemudian, dari informasi tersebut, film apakah yang paling banyak di sewa?

WITH last_film_rent AS(
SELECT CONCAT(first_name,' ', last_name) full_name,
	   rental_date,
       title,
       LAST_VALUE(title) OVER(PARTITION BY CONCAT(first_name,' ', last_name) ORDER BY rental_date
							  RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) last_film_rent
FROM customer
JOIN payment USING(customer_id)
JOIN rental USING(rental_id)
JOIN inventory USING(inventory_id)
JOIN film USING(film_id)
)
    
SELECT last_film_rent, 
	   COUNT(*) n_rent
FROM last_film_rent
GROUP BY 1
ORDER BY 2 DESC;

-- Overview
-- Toko Cars merupakan toko mainan miniatur kendaraan. Toko tersebut memiliki database yang menyimpan informasi mengenai proses bisnis tokonya.
-- Pemilik toko, ingin menganalisis database yang dipunyai tersebut. Mari kita bantu!

-- Part 1
-- Case 1.1
-- Toko berencana membuat strategi untuk mempercepat penjualan barang yang belum laku sama sekali lewat skema diskon. 
-- Karena itu, Pemilik toko meminta anda untuk mencari data barang yang belum pernah dibeli oleh customer manapun.

select products.*
from products
left join orderdetails using (productcode)
where orderdetails.ordernumber is null;

-- Case 1.2
-- Melanjutkan strategi percepatan penjualan dengan skema diskon. Pemilik toko juga akan memberikan diskon untuk produk yang persentase jumlah penjualannya di bawah 30% dari total stock yang ada.
-- Carilah barang yang persentase terjualnya di bawah 20%
-- Note: total_stock = quantityInStock + n_of_items_sold

with products_sold as (
select productcode, sum(quantityordered) as qtysold
from orderdetails
group by 1
)

select pd.productname, pd.quantityinstock, ps.qtysold as n_item_sold, (pd.quantityinstock + ps.qtysold) as total_quantity, ((ps.qtysold::float / (pd.quantityinstock + ps.qtysold)) * 100) as percent_items_sold
from products_sold ps
join products pd on ps.productcode = pd.productcode
where ((ps.qtysold::float / (pd.quantityinstock + ps.qtysold)) * 100) < 30
order by 5 ;

-- Case 1.3
-- Kebijakan toko yang baru menetapkan bahwa harga jual minimum penjualan tiap produk adalah 20% di bawah MSRP. 
-- Pemilik toko ingin mengetahui apakah terdapat produk yang telah dijual di bawah harga minimum tersebut?

select pd.productname, pd.msrp, od.priceeach, (pd.msrp * 0.8) as harga_minimum, ((od.priceeach / pd.msrp) * 100) as percent_priceeach_msrp
from products pd
join orderdetails od on pd.productcode = od.productcode
where ((od.priceeach / pd.msrp) * 100) < 80;

-- Case 1.4
-- Dari penjualan yang telah dilakukan, pemilik toko ingin mengetahui kategori produk mana yang penjualannya di atas rata-rata.
-- Carilah kategori produk yang penjualannya di atas rata-rata.

with productline_rev as (
select pd.productline, sum(od.priceeach * od.quantityordered) as total_sales_category
from products pd
join orderdetails od on pd.productcode = od.productcode
group by 1
)

select *
from productline_rev
where total_sales_category > (select avg(total_sales_category) from productline_rev);

-- Case 2
-- Case 2.1
-- Kali ini pemilik toko ingin mengetahui perilaku konsumen dalam bertransaksi di toko tersebut.
-- Pertama, dia ingin mengetahui berapa rata-rata payments yang dilakukan oleh tiap customer.

select customername, round(avg(amount),3) as rata2payments
from customers c
join payments p on c.customernumber = p.customernumber
group by 1
order by 2 desc;

-- Case 2.2
-- Selanjutnya pemilik toko ingin melihat produk apa saja yang telah diorder oleh setiap customer dan berapa banyak kuantitas produk tersebut saat diorder.

select c.customername, p.productname, sum(od.quantityordered) as jumlah_produk
from customers c
join orders o on c.customernumber = o.customernumber
join orderdetails od on o.ordernumber = od.ordernumber
join products p on od.productcode = p.productcode
group by 1,2
order by 1,2;

-- Case 2.3
-- Pemilik toko ingin melihat seberapa baik penjualan yang ada di Asia-Australia.
-- Ia meminta untuk mencari customer yang total payments-nya di atas rata-rata total payments tiap customer dan customer tersebut berasal dari negara:
-- New Zealand, Australia, Singapore, Japan, Hong Kong, Philippines

with total_payments_customer as (
select customernumber, customername, country, sum(amount) as totalpayments
from customers c
join payments p using (customernumber)
group by 1
)

select *
from total_payments_customer
where country in ('New Zealand','Australia','Singapore','Japan','Hong Kong','Philippines')
and totalpayments > (select avg(totalpayments) from total_payments_customer);

-- Case 2.4 
-- Untuk mengapresiasi penjualan yang telah dilakukan oleh toko selama tahun 2004, pemilik toko berencana memberikan bonus pada top 5 pegawai yang menghasilkan sales terbanyak di tahun 2004.
-- Note: pastikan status order barang shipped.

with sales_per_employee as (
select salesrepemployeenumber as employeenumber, sum(priceeach * quantityordered) as totalsales
from customers c
join orders o on c.customernumber = o.customernumber
join orderdetails od on o.ordernumber = od.ordernumber
where extract(year from orderdate) = 2004 and status = 'Shipped'
group by 1
)

select firstname || ' ' || lastname as employeename, totalsales as total_sales
from sales_per_employee
join employees using (employeenumber)
order by totalsales desc
limit 5;

-- Part 2
-- Case 1.1
-- Memasuki tahun ke-3 toko beroperasi sejak tahun 2003, pemilik toko ingin melihat tren penjualan dan transaksi tahunannya.

select extract(Year from paymentdate) as tahun, sum(amount) as total_sales, count(*) as jumlah_transaksi
from payments
group by 1
order by 1;

-- Case 1.2
-- Dari transaksi yang telah dilakukan di toko tersebut, pemilik toko tertarik untuk mengetahui berapa banyak total payments customer yang berada di atas rata-rata atau di bawah rata-rata total payments.

with total_payments as (
select customernumber as number_of_payments, sum(amount) as total_amount  
from payments
group by 1)
, customer_category as (
select *,
case 
when total_amount < (select avg(total_amount) from total_payments) then 'below_avg'
when total_amount > (select avg(total_amount) from total_payments) then 'above_avg'
end as payments_category
from total_payments
)

select payments_category, count(number_of_payments) as number_of_payments
from customer_category
group by 1;

-- Case 1.3
-- Pemilik toko berencana membuat customer loyalty program dengan memberikan fasilitas khusus kepada customer yang masuk kategori Loyal customer. Sebelum menjalankannya ia meminta anda untuk mengkategorikan customer berdasarkan frekuensi order.
-- Jika 1 kali order maka dikategorikan sebagai One-time Customer
-- Jika 2 kali order maka dikategorikan sebagai Repeated Customer
-- Jika 3 kali order maka dikategorikan sebagai Frequent Customer
-- Jika minimum 4 kali order maka dikategorikan sebagai Loyal Customer

with customercount as (
select customernumber, count(ordernumber) as ordercount
from orders
group by 1),
customercategory as (
select cs.customername, cc.ordercount,
case
when ordercount = 1 then 'One-time Customer'
when ordercount = 2 then 'Repeated Customer'
when ordercount = 3 then 'Frequent Customer'
when ordercount = 4 then 'Loyal Customer'
end as customertype
from customercount cc
join customers cs using (customernumber)
)

select *
from customercategory
where customertype = 'Loyal Customer';

-- Case 1.4 
-- Pemilik toko tertarik untuk mengetahui tren pembelian produk di tiap negara. Ia meminta untuk mencari tahu category product yang paling banyak di order di tiap negara.
-- Note: Buatlah query tersebut kedalam views

with country_order as (
select country, productline, sum(quantityordered) as sum_qty
from customers
join orders using (customernumber)
join orderdetails using (ordernumber)
join products using (productcode)
group by 1, 2
order by 1, 3 desc
),
favorite as (
select *, first_value(productline) over(partition by country) as favorite_category
from country_order
)

select distinct country, favorite_category
from favorite
;-- pakai group by atau distinct juga bisa

-- Case 2.1
-- Pemilik toko ingin mengetahui berapa rata-rata waktu yang dibutuhkan oleh customer untuk melakukan repeat order?

with table1 as (
select customernumber, orderdate, lead(orderdate) over(partition by customernumber order by orderdate) as nextdate
from orders
order by 1, orderdate
),
table2 as (
select *, nextdate-orderdate as duration
from table1
where nextdate is not null
)

select customername, avg(duration)::int as avg_duration
from table2
join customers using (customernumber)
group by 1
order by 2;

-- Case 2.2
-- Pemilik toko ingin melihat tanggal dan jumlah transaksi yang dilakukan customer saat melakukan payment pertama kali.

with first_payment_date as (
select customernumber, customername, paymentdate, first_value(paymentdate) over(partition by customername order by paymentdate) as firstpaymentdate, amount, first_value(amount) over(partition by customername order by paymentdate) as firstpaymentamount
from customers
join payments using (customernumber)
)

select customername, firstpaymentdate, firstpaymentamount
from first_payment_date
group by 1,2,3
order by 2;-- pakai group by atau distinct juga bisa karena hasil dari cte sudah hanya 1 nilai, tapi jumlah barisnya masih sejumlah transaksi yg dilakukan per customer
-- jadi kalau di distinct hasilnya hanya akan menyisakan satu customer 1 nilai (satu baris per customer)

-- Case 2.3
-- Kali ini pemilik toko ingin melihat customer yang melakukan order pertama dan terakhir di tiap negara.

with first_last_customer as (
select country, customername, orderdate, 
first_value(customername) over(partition by country order by orderdate) as firstcustomer,
last_value(customername) over(partition by country order by orderdate range between unbounded preceding and unbounded following) as lastcustomer
from customers
join orders using (customernumber)
)

select country, firstcustomer, lastcustomer
from first_last_customer
group by 1,2,3;-- ini juga sama, bisa pakai group by atau distinct

-- Case 2.4
-- Pemilik toko tertarik untuk mengetahui produk termahal ke-N yang diorder tiap customer.
-- Buatlah query tersebut kedalam procedure.

with customers_products_ordered as (
select customername, productname, priceeach, nth_value(productname, 2) over(partition by customername order by priceeach)
from customers
join orders using (customernumber)
join orderdetails using (ordernumber)
join products using (productcode)
),
second_most_expensive as (
select *, nth_value(productname, 2) over(partition by customername order by priceeach desc range between unbounded preceding and unbounded following) as second_most_expensive_products
from customers_products_ordered
)

select distinct customername, second_most_expensive_products
from second_most_expensive
order by 1;

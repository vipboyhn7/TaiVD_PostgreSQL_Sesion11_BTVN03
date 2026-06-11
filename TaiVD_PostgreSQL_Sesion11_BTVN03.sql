create database session11;

create schema btvn03;

set search_path to btvn03;


create table products
(
    product_id   serial primary key,
    product_name varchar(100),
    stock        int,
    price        numeric(10, 2)
);

create table orders
(
    order_id      serial primary key,
    customer_name varchar(100),
    total_amount  numeric(10, 2),
    created_at    timestamp default now()
);

create table order_items
(
    order_item_id serial primary key,
    order_id      int references orders (order_id),
    product_id    int references products (product_id),
    quantity      int,
    subtotal      numeric(10, 2)
);

insert into products (product_name, stock, price)
values ('macbook pro 16-inch', 10, 50000.00),
       ('chuột không dây', 20, 500.00);

--1. Viết Transaction thực hiện toàn bộ quy trình đặt hàng cho khách "Nguyen Van A" gồm:
--a. Mua 2 sản phẩm:
--i. product_id = 1, quantity = 2
--ii. product_id = 2, quantity = 1
--b. Nếu một trong hai sản phẩm không đủ hàng, toàn bộ giao dịch phải bị ROLLBACK
--c. Nếu thành công, COMMIT và cập nhật chính xác số lượng tồn kho
begin;

update products
set stock = stock - 2
where product_id = 1;

update products
set stock = stock - 1
where product_id = 2;

insert into orders (customer_name, total_amount)
values ('nguyen van a', 0);

insert into order_items (order_id, product_id, quantity, subtotal)
values (1, 1, 2, 2 * 50000.00),
       (1, 2, 1, 1 * 500.00);
commit;

-- kiểm tra kho: macbook còn 8, chuột còn 19. đơn hàng cập nhật đúng 100.500
select *
from products;
select *
from orders;

--2. Mô phỏng lỗi:
--a. Giảm tồn kho của một sản phẩm xuống 0, sau đó chạy Transaction đặt hàng
update products
set stock = 0
where product_id = 1;

--b. Kiểm tra kết quả khi có và không có Transaction
begin;

update products
set stock = stock - 2
where product_id = 1;

update products
set stock = stock - 1
where product_id = 2;

rollback;

update products
set stock = stock - 2
where product_id = 1;

update products
set stock = stock - 1
where product_id = 2;
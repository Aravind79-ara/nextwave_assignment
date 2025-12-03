create table  users(
user_id varchar(50) primary key,
name varchar(100) not null,
phone_number varchar(20),
mail_id varchar(100),
billing_address varchar(255));

create table bookings(
booking_id varchar(50) primary key,
booking_date datetime not null,
room_n0 varchar(20) not null,
user_id varchar(50),

foreign key(user_id) references users(user_id));


alter table bookings change room_n0 room_no varchar(20) not null;


create table booking_commercials(
id varchar(50)primary key,
booking_id varchar(50),
bill_id varchar(50),
bill_date datetime not null,
item_id varchar(50),
item_quantity decimal(10,2) not null,

foreign key(booking_id) references bookings(booking_id),
foreign key(item_id) references items(item_id));

create table items(
item_id varchar(50) primary key,
item_name varchar(100) not null,
item_rate decimal(10,2) not null
);


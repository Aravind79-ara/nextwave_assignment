create table clinics(
cid varchar(20)primary key,
clinic_name varchar(255) NOT NULL,
city varchar(100)not  null,
state varchar(100)not null,
country varchar(100)not null);


create table customer(
uid varchar(20)primary key,
name varchar(255)not null,
mobile varchar(20)not null);

create table clinic_sales(
oid varchar(20)primary key,
uid varchar(20)not null,
cid varchar(20) not null,
amount numeric(12,2)not null,
datetime timestamp not null,
sales_channel varchar(50)not null,
foreign key(uid) references customer(uid),
foreign key(cid) references clinics(cid));

create table expenses(
eid varchar(20)primary key,
cid varchar(20)not null,
description varchar(255),
amount numeric(12,2)not null,
datetime timestamp not null,
foreign key(cid) references clinics(cid));


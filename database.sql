create table employees(
emp_id number primary key,
emp_name varchar2(100),
designation varchar2(100),
salary number(10,2) check(salary>0),
hire_date date
);

create table attendance(
att_id number primary key,
emp_id number,
present_days number check(present_days between 0 and 31),
month number check(month between 1 and 12),
year number check(year>2000),
constraint fk_emp foreign key(emp_id) references employees(emp_id),
constraint uq_att unique(emp_id,month,year)
);

create table payroll(
payroll_id number primary key,
emp_id number,
base_salary number(10,2),
bonus number(10,2),
deductions number(10,2),
net_salary number(10,2),
pay_month number,
pay_year number,
constraint fk_pay foreign key(emp_id) references employees(emp_id)
);

create table backup_payroll(
backup_id number primary key,
payroll_id number,
emp_id number,
base_salary number(10,2),
bonus number(10,2),
deductions number(10,2),
net_salary number(10,2),
pay_month number,
pay_year number,
operation varchar2(20),
operation_date date
);


create or replace procedure manage_payroll_insert(
p_payroll_id in number,
p_emp_id in number,
p_month in number,
p_year in number
)
is
v_salary number(10,2);
v_days number;
v_bonus number(10,2) := 0;
v_deduction number(10,2) := 0;
v_net number(10,2);

begin

select salary into v_salary
from employees
where emp_id=p_emp_id;

select present_days into v_days
from attendance
where emp_id=p_emp_id
and month=p_month
and year=p_year;

if v_days > 25 then
v_bonus := 1000;
elsif v_days < 20 and v_days >= 15 then
v_deduction := 500;
elsif v_days < 15 then
v_deduction := 1000;
end if;

v_net := v_salary + v_bonus - v_deduction;

insert into payroll
values(p_payroll_id,p_emp_id,v_salary,v_bonus,v_deduction,v_net,p_month,p_year);

dbms_output.put_line('Payroll Inserted');

end;



create or replace procedure manage_payroll_update(
p_emp_id in number,
p_month in number,
p_year in number,
p_bonus in number,
p_deduction in number,
p_net_salary in number
)
is
begin

update payroll
set bonus=p_bonus,
deductions=p_deduction,
net_salary=p_net_salary
where emp_id=p_emp_id
and pay_month=p_month
and pay_year=p_year;

dbms_output.put_line('Payroll Updated');

end;



create or replace procedure manage_payroll_delete(
p_emp_id in number,
p_month in number,
p_year in number
)
is
begin

delete from payroll
where emp_id=p_emp_id
and pay_month=p_month
and pay_year=p_year;

dbms_output.put_line('Payroll Deleted');

end;


create or replace procedure manage_payroll_show(
p_emp_id in number
)
is
v_base number(10,2);
v_bonus number(10,2);
v_deduction number(10,2);
v_net number(10,2);

begin

select base_salary,bonus,deductions,net_salary
into v_base,v_bonus,v_deduction,v_net
from payroll
where emp_id=p_emp_id;

dbms_output.put_line('Base Salary : '||v_base);
dbms_output.put_line('Bonus : '||v_bonus);
dbms_output.put_line('Deduction : '||v_deduction);
dbms_output.put_line('Net Salary : '||v_net);

end;


create or replace trigger payroll_insert
after insert on payroll
for each row
begin

insert into backup_payroll
values(
:new.payroll_id,
:new.payroll_id,
:new.emp_id,
:new.base_salary,
:new.bonus,
:new.deductions,
:new.net_salary,
:new.pay_month,
:new.pay_year,
'INSERT',
sysdate
);

dbms_output.put_line('backup successful');

end;


create or replace trigger payroll_update
before update on payroll
for each row
begin

insert into backup_payroll
values(
:old.payroll_id,
:old.payroll_id,
:old.emp_id,
:old.base_salary,
:old.bonus,
:old.deductions,
:old.net_salary,
:old.pay_month,
:old.pay_year,
'UPDATE',
sysdate
);

dbms_output.put_line('emp history.....');

end;



create or replace trigger payroll_delete
before delete on payroll
for each row
begin

insert into backup_payroll
values(
:old.payroll_id,
:old.payroll_id,
:old.emp_id,
:old.base_salary,
:old.bonus,
:old.deductions,
:old.net_salary,
:old.pay_month,
:old.pay_year,
'DELETE',
sysdate
);

dbms_output.put_line('deleted...');

end;



select e.emp_id,e.emp_name,e.designation,p.base_salary,p.net_salary
from employees e
inner join payroll p
on e.emp_id=p.emp_id;



select emp_id
from employees
where emp_id in(
select emp_id
from attendance
group by emp_id
having avg(present_days) >
(select avg(present_days) from attendance)
);

select emp_id,sum(deductions)
from payroll
group by emp_id;


insert into employees
values(101,'Rahul','Manager',50000,TO_DATE('01-01-2025','DD-MM-YYYY'));

insert into attendance
values(1,101,28,7,2025);




1# Write your MySQL query statement below
2select d.name as Department,
3e. name as Employee,
4e.salary
5from Employee as e join department as d
6on e.departmentId = d.id
7where 3> (select count(distinct e1.salary) from Employee as e1
8where e1.salary>e.salary and e1.departmentId = e.departmentId )
9order by 1, 3 desc
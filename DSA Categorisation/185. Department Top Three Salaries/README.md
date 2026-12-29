<h2><a href="https://leetcode.com/problems/department-top-three-salaries">185. Department Top Three Salaries</a></h2>

<p>Table: <code>Employee</code></p>

<pre>+--------------+---------+
| Column Name  | Type    |
+--------------+---------+
| id           | int     |
| name         | varchar |
| salary       | int     |
| departmentId | int     |
+--------------+---------+
id is the primary key (column with unique values) for this table.
departmentId is a foreign key (reference column) of the ID from the <code>Department </code>table.
Each row of this table indicates the ID, name, and salary of an employee. It also contains the ID of their department.
</pre>

<p>&nbsp;</p>

<p>Table: <code>Department</code></p>

<pre>+-------------+---------+
| Column Name | Type    |
+-------------+---------+
| id          | int     |
| name        | varchar |
+-------------+---------+
id is the primary key (column with unique values) for this table.
Each row of this table indicates the ID of a department and its name.
</pre>

<p>&nbsp;</p>

<p>A company's executives are interested in seeing who earns the most money in each of the company's departments. A <strong>high earner</strong> in a department is an employee who has a salary in the <strong>top three unique</strong> salaries for that department.</p>

<p>Write a solution to find the employees who are <strong>high earners</strong> in each of the departments.</p>

<p>Return the result table <strong>in any order</strong>.</p>

<p>The&nbsp;result format is in the following example.</p>

<p>&nbsp;</p>
<p><strong class="example">Example 1:</strong></p>

<pre><strong>Input:</strong> 
Employee table:
+----+-------+--------+--------------+
| id | name  | salary | departmentId |
+----+-------+--------+--------------+
| 1  | Joe   | 85000  | 1            |
| 2  | Henry | 80000  | 2            |
| 3  | Sam   | 60000  | 2            |
| 4  | Max   | 90000  | 1            |
| 5  | Janet | 69000  | 1            |
| 6  | Randy | 85000  | 1            |
| 7  | Will  | 70000  | 1            |
+----+-------+--------+--------------+
Department table:
+----+-------+
| id | name  |
+----+-------+
| 1  | IT    |
| 2  | Sales |
+----+-------+
<strong>Output:</strong> 
+------------+----------+--------+
| Department | Employee | Salary |
+------------+----------+--------+
| IT         | Max      | 90000  |
| IT         | Joe      | 85000  |
| IT         | Randy    | 85000  |
| IT         | Will     | 70000  |
| Sales      | Henry    | 80000  |
| Sales      | Sam      | 60000  |
+------------+----------+--------+
<strong>Explanation:</strong> 
In the IT department:
- Max earns the highest unique salary
- Both Randy and Joe earn the second-highest unique salary
- Will earns the third-highest unique salary

In the Sales department:
- Henry earns the highest salary
- Sam earns the second-highest salary
- There is no third-highest salary as there are only two employees
</pre>

<p>&nbsp;</p>
<p><strong>Constraints:</strong></p>

<ul>
	<li>There are no employees with the <strong>exact</strong> same name, salary <em>and</em> department.</li>
</ul>


---

# 🛍️ Department-Top-Three-Salaries | Explained

## Approach 1: Correlated Subquery with Distinct Count
### Intuition
Imagine ranking runners in a race where ties share the same podium level. An athlete finishes in the top three tiers if and only if fewer than three distinct times were faster than their own. 

This query applies the same logic: an employee earns a top-three salary in their department if strictly fewer than three distinct salaries in that same department are greater than their salary.

### Algorithm Visualized
```mermaid
graph TD
    A["Join Employee and Department tables"] --> B["Evaluate each employee record"]
    B --> C["Count higher unique salaries in department"]
    C --> D["Filter where count is under three"]
    D --> E["Sort and output final columns"]
```

### Approach
1. **Join Tables:** Combine the `Employee` and `Department` tables on matching department IDs so department names can be retrieved alongside employee data.
2. **Correlate and Count:** For every candidate employee row, run a correlated subquery against the `Employee` table (`e1`) restricted to the exact same department.
3. **Filter Distinct Salaries:** Count how many unique salaries strictly exceed the candidate's salary (`e1.salary > e.salary`).
4. **Enforce Top 3 Condition:** Keep only candidates where this count is strictly less than `3` (meaning `0`, `1`, or `2` distinct salaries are higher).
5. **Sort Output:** Order the final records by Department name ascending, then by Salary descending.

### Detailed Code Analysis
The query begins by joining `Employee` aliased as `e` with `Department` aliased as `d` on `e.departmentId = d.id`. It selects the department name, employee name, and salary. This establishes the base relation before filtering.

The core filtering occurs in the `WHERE` clause via a correlated subquery: `3 > (SELECT COUNT(DISTINCT e1.salary) FROM Employee e1 WHERE e1.salary > e.salary AND e1.departmentId = e.departmentId)`. For every individual row evaluated in the outer query, the subquery scans rows belonging to the same department and counts how many unique salaries are higher. If that count is `0`, `1`, or `2`, the condition evaluates to `TRUE`.

Finally, `ORDER BY 1, 3 DESC` sorts the output first by the first projected column (`Department`) ascending, and then by the third column (`salary`) descending, satisfying the presentation requirements.

### Code
```sql
select 
    d.name as Department,
    e.name as Employee,
    e.salary
from Employee as e 
join department as d
    on e.departmentId = d.id
where 3 > (
    select count(distinct e1.salary) 
    from Employee as e1
    where e1.salary > e.salary 
      and e1.departmentId = e.departmentId
)
order by 1, 3 desc
```

### Complexity
- **Time:** $O(N \cdot M)$ where $N$ is the total number of employees and $M$ is the average number of employees per department. In the worst case where all employees belong to a single department, the correlated subquery runs an $O(N)$ check for every row, yielding $O(N^2)$ overall time.
- **Space:** $O(N)$ working space in the database engine to store intermediate rows and handle the distinct counts and final sorting.

## 🕵️‍♂️ Follow-up Questions (Optional)

1. **How would you optimize this query for production environments with millions of records?**
   - Correlated subqueries scale poorly ($O(N^2)$). In modern SQL engines (MySQL 8.0+, PostgreSQL), using window functions like `DENSE_RANK() OVER (PARTITION BY departmentId ORDER BY salary DESC)` is significantly more efficient, reducing execution time to $O(N \log N)$ by sorting once per partition.

2. **What indexes would best optimize the provided query?**
   - A composite index on `Employee(departmentId, salary)` would allow the correlated subquery to perform an index seek/range scan to count salaries instead of scanning the full table for each row.
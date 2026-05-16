create database customers_transactions;
update customers set Gender = NULL WHERE Gender = ''; 
update customers set Age = NULL WHERE Age = ''; 
ALTER TABLE Customers MODIFY Age INT NULL;

select * from Customers;



create table Transactions
(date_new DATE,
Id_check INT,
ID_client INT,
Count_products DECIMAL (10.3),
Sum_payment DECIMAL (10.2));



LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\TRANSACTIONS_final.csv"
INTO TABLE Transactions
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


SHOW VARIABLES LIKE 'secure_file_priv';

select * from Transactions;

SHOW TABLES;



SELECT ID_client
FROM Transactions
WHERE date_new >= '2015-06-01'
  AND date_new < '2016-06-01'
GROUP BY ID_client
HAVING COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) = 12;



SELECT 
    t.ID_client,
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,

    COUNT(t.Id_check) AS total_operations,
    SUM(t.Sum_payment) AS total_amount,

    AVG(t.Sum_payment) AS avg_check,

    SUM(t.Sum_payment) / 12 AS avg_monthly_spent

FROM Transactions t

WHERE t.date_new >= '2015-06-01'
  AND t.date_new < '2016-06-01'

  AND t.ID_client IN (
      SELECT ID_client
      FROM Transactions
      WHERE date_new >= '2015-06-01'
        AND date_new < '2016-06-01'
      GROUP BY ID_client
      HAVING COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) = 12
  )

GROUP BY 
    t.ID_client,
    DATE_FORMAT(t.date_new, '%Y-%m')

ORDER BY 
    t.ID_client,
    month;
    
    
    
  средняя сумма чека в месяц;
 
    SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    AVG(Sum_payment) AS avg_check
FROM transactions
GROUP BY DATE_FORMAT(date_new, '%Y-%m')
ORDER BY month;


среднее количество операций в месяц;

SELECT 
    AVG(monthly_operations) AS avg_operations_per_month
FROM (
    SELECT 
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        COUNT(Id_check) AS monthly_operations
    FROM transactions
    GROUP BY DATE_FORMAT(date_new, '%Y-%m')
) t;


среднее количество клиентов, которые совершали операции;

SELECT 
    AVG(monthly_clients) AS avg_clients_per_month
FROM (
    SELECT 
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        COUNT(DISTINCT ID_client) AS monthly_clients
    FROM transactions
    GROUP BY DATE_FORMAT(date_new, '%Y-%m')
) t;


долю от общего количества операций за год и долю в месяц от общей суммы операций;

SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,

    COUNT(Id_check) AS monthly_operations,
    SUM(Sum_payment) AS monthly_amount,

    -- доля операций
    COUNT(Id_check) / (
        SELECT COUNT(*)
        FROM transactions
        WHERE date_new >= '2015-06-01'
          AND date_new < '2016-06-01'
    ) AS operations_share,

    -- доля суммы
    SUM(Sum_payment) / (
        SELECT SUM(Sum_payment)
        FROM transactions
        WHERE date_new >= '2015-06-01'
          AND date_new < '2016-06-01'
    ) AS amount_share

FROM transactions
WHERE date_new >= '2015-06-01'
  AND date_new < '2016-06-01'

GROUP BY month
ORDER BY month;


вывести % соотношение M/F/NA в каждом месяце с их долей затрат;

SELECT 
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    c.Gender,

    COUNT(DISTINCT t.ID_client) AS clients_count,
    SUM(t.Sum_payment) AS total_amount,

    -- % клиентов
    COUNT(DISTINCT t.ID_client) * 100.0 / 
        SUM(COUNT(DISTINCT t.ID_client)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')) 
        AS clients_pct,

    -- доля затрат
    SUM(t.Sum_payment) * 100.0 / 
        SUM(SUM(t.Sum_payment)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')) 
        AS amount_pct

FROM transactions t
JOIN customers c 
    ON t.ID_client = c.Id_client

WHERE t.date_new >= '2015-06-01'
  AND t.date_new < '2016-06-01'

GROUP BY 
    month, c.Gender

ORDER BY 
    month, c.Gender;
    
    
возрастные группы клиентов;

SELECT 
    age_group,
    year_quarter,

    COUNT(Id_check) AS total_operations,
    SUM(Sum_payment) AS total_amount,

    AVG(Sum_payment) AS avg_check,

    -- % операций в квартале
    COUNT(Id_check) * 100.0 /
        SUM(COUNT(Id_check)) OVER (PARTITION BY year_quarter) AS operations_pct,

    -- % суммы
    SUM(Sum_payment) * 100.0 /
        SUM(SUM(Sum_payment)) OVER (PARTITION BY year_quarter) AS amount_pct

FROM (
    SELECT 
        t.Id_check,
        t.Sum_payment,
        CONCAT(YEAR(t.date_new), '-Q', QUARTER(t.date_new)) AS year_quarter,

        CASE 
            WHEN c.Age IS NULL THEN 'NA'
            WHEN c.Age BETWEEN 0 AND 9 THEN '0-9'
            WHEN c.Age BETWEEN 10 AND 19 THEN '10-19'
            WHEN c.Age BETWEEN 20 AND 29 THEN '20-29'
            WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
            WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
            WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
            ELSE '60+'
        END AS age_group

    FROM transactions t
    JOIN customers c 
        ON t.ID_client = c.Id_client

    WHERE t.date_new >= '2015-06-01'
      AND t.date_new < '2016-06-01'
) t

GROUP BY age_group, year_quarter
ORDER BY year_quarter, age_group;
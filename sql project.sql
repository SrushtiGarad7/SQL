//Revenue     
    
CREATE OR REPLACE VIEW station_revenue AS
SELECT 
    station_id, 
    SUM(cost) AS total_revenue
FROM 
    swaps_log
GROUP BY 
    station_id;
/


//Expense

CREATE OR REPLACE VIEW station_expense AS
SELECT 
    station_id, 
    SUM(expense) AS total_expense
FROM 
    maintenance_log
GROUP BY 
    station_id;
/


//NetProfit

CREATE OR REPLACE VIEW station_financial_report AS
SELECT 
    si.station_id,
    si.location,
    si.operator,
    NVL(sr.total_revenue, 0) AS total_revenue,
    NVL(se.total_expense, 0) AS total_expense,
    NVL(sr.total_revenue, 0) - NVL(se.total_expense, 0) AS net_profit
FROM 
    station_info si
LEFT JOIN 
    (SELECT station_id, SUM(cost) AS total_revenue FROM swaps_log GROUP BY station_id) sr
    ON si.station_id = sr.station_id
LEFT JOIN 
    (SELECT station_id, SUM(expense) AS total_expense FROM maintenance_log GROUP BY station_id) se
    ON si.station_id = se.station_id;
/


//3 outputs:

SELECT * FROM station_expense;
SELECT * FROM station_revenue;
SELECT * FROM station_financial_report;


//Rank of stations

SELECT 
    station_id,
    location,
    operator,
    total_revenue,
    total_expense,
    net_profit,
    RANK() OVER (ORDER BY net_profit DESC) AS profit_rank
FROM 
    station_financial_report
ORDER BY 
    net_profit DESC;


//Loss making stations

SELECT * FROM (
    SELECT 
        station_id,
        location,
        operator,
        total_revenue,
        total_expense,
        net_profit,
        RANK() OVER (ORDER BY net_profit DESC) AS profit_rank
    FROM 
        station_financial_report
)
WHERE net_profit < 0;




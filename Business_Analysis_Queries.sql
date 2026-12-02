SELECT
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    COUNT(DISTINCT Customer_Key) AS Total_Customers,
    AVG(Discount) AS Average_Discount,
    AVG(Shipping_Cost) AS Average_Shipping_Cost,
    SUM(Profit) / NULLIF(SUM(Sales), 0) * 100 AS Profit_Margin_Percentage
FROM Fact_Sales;


SELECT
    D.Year,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit,
    COUNT(DISTINCT F.Order_ID) AS Total_Orders
FROM Fact_Sales F
JOIN Dim_Date D
    ON F.Order_Date_Key = D.Date_Key
GROUP BY D.Year
ORDER BY D.Year;


SELECT
    D.Year,
    D.Month,
    D.Month_Name,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit
FROM Fact_Sales F
JOIN Dim_Date D
    ON F.Order_Date_Key = D.Date_Key
GROUP BY
    D.Year,
    D.Month,
    D.Month_Name
ORDER BY
    D.Year,
    D.Month;


SELECT
    L.Market,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit,
    COUNT(DISTINCT F.Order_ID) AS Total_Orders,
    RANK() OVER (
        ORDER BY SUM(F.Sales) DESC
    ) AS Sales_Rank
FROM Fact_Sales F
JOIN Dim_Location L
    ON F.Location_Key = L.Location_Key
GROUP BY L.Market
ORDER BY Total_Sales DESC;


SELECT
    L.Region,
    L.Country,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit,
    SUM(F.Quantity) AS Total_Quantity
FROM Fact_Sales F
JOIN Dim_Location L
    ON F.Location_Key = L.Location_Key
GROUP BY
    L.Region,
    L.Country
ORDER BY Total_Sales DESC;


SELECT
    P.Category,
    P.Sub_Category,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit,
    SUM(F.Quantity) AS Total_Quantity,
    AVG(F.Discount) AS Average_Discount
FROM Fact_Sales F
JOIN Dim_Product P
    ON F.Product_Key = P.Product_Key
GROUP BY
    P.Category,
    P.Sub_Category
ORDER BY Total_Profit DESC;


SELECT TOP 10
    P.Product_ID,
    P.Product_Name,
    P.Category,
    P.Sub_Category,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit
FROM Fact_Sales F
JOIN Dim_Product P
    ON F.Product_Key = P.Product_Key
GROUP BY
    P.Product_ID,
    P.Product_Name,
    P.Category,
    P.Sub_Category
ORDER BY Total_Sales DESC;


SELECT TOP 10
    C.Customer_ID,
    C.Customer_Name,
    C.Segment,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit,
    COUNT(DISTINCT F.Order_ID) AS Total_Orders
FROM Fact_Sales F
JOIN Dim_Customer C
    ON F.Customer_Key = C.Customer_Key
GROUP BY
    C.Customer_ID,
    C.Customer_Name,
    C.Segment
ORDER BY Total_Sales DESC;


SELECT
    C.Segment,
    COUNT(DISTINCT C.Customer_Key) AS Total_Customers,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit,
    COUNT(DISTINCT F.Order_ID) AS Total_Orders,
    AVG(F.Sales) AS Average_Line_Sales
FROM Fact_Sales F
JOIN Dim_Customer C
    ON F.Customer_Key = C.Customer_Key
GROUP BY C.Segment
ORDER BY Total_Sales DESC;


SELECT
    S.Ship_Mode,
    COUNT(DISTINCT F.Order_ID) AS Total_Orders,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit,
    AVG(F.Shipping_Cost) AS Average_Shipping_Cost,
    SUM(F.Shipping_Cost) AS Total_Shipping_Cost
FROM Fact_Sales F
JOIN Dim_Ship_Mode S
    ON F.Ship_Mode_Key = S.Ship_Mode_Key
GROUP BY S.Ship_Mode
ORDER BY Total_Orders DESC;


SELECT
    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.10 THEN 'Low Discount'
        WHEN Discount <= 0.30 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS Discount_Level,

    COUNT(*) AS Total_Records,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    AVG(Profit) AS Average_Profit,
    AVG(Discount) AS Average_Discount

FROM Fact_Sales
GROUP BY
    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.10 THEN 'Low Discount'
        WHEN Discount <= 0.30 THEN 'Medium Discount'
        ELSE 'High Discount'
    END
ORDER BY Total_Sales DESC;


SELECT
    P.Product_ID,
    P.Product_Name,
    P.Category,
    P.Sub_Category,
    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit,
    SUM(F.Quantity) AS Total_Quantity
FROM Fact_Sales F
JOIN Dim_Product P
    ON F.Product_Key = P.Product_Key
GROUP BY
    P.Product_ID,
    P.Product_Name,
    P.Category,
    P.Sub_Category
HAVING SUM(F.Profit) < 0
ORDER BY Total_Profit ASC;


SELECT
    CASE
        WHEN D.Is_Weekend = 1 THEN 'Weekend'
        ELSE 'Weekday'
    END AS Day_Type,

    SUM(F.Sales) AS Total_Sales,
    SUM(F.Profit) AS Total_Profit,
    COUNT(DISTINCT F.Order_ID) AS Total_Orders,
    SUM(F.Quantity) AS Total_Quantity

FROM Fact_Sales F
JOIN Dim_Date D
    ON F.Order_Date_Key = D.Date_Key
GROUP BY
    CASE
        WHEN D.Is_Weekend = 1 THEN 'Weekend'
        ELSE 'Weekday'
    END;


SELECT
    S.Ship_Mode,
    AVG(
        CAST(
            DATEDIFF(
                DAY,
                OrderDate.Full_Date,
                ShipDate.Full_Date
            ) AS FLOAT
        )
    ) AS Average_Shipping_Days,

    MIN(
        DATEDIFF(
            DAY,
            OrderDate.Full_Date,
            ShipDate.Full_Date
        )
    ) AS Minimum_Shipping_Days,

    MAX(
        DATEDIFF(
            DAY,
            OrderDate.Full_Date,
            ShipDate.Full_Date
        )
    ) AS Maximum_Shipping_Days

FROM Fact_Sales F

JOIN Dim_Date OrderDate
    ON F.Order_Date_Key = OrderDate.Date_Key

JOIN Dim_Date ShipDate
    ON F.Ship_Date_Key = ShipDate.Date_Key

JOIN Dim_Ship_Mode S
    ON F.Ship_Mode_Key = S.Ship_Mode_Key

GROUP BY S.Ship_Mode
ORDER BY Average_Shipping_Days;



WITH ProductSales AS
(
    SELECT
        P.Category,
        P.Product_ID,
        P.Product_Name,
        SUM(F.Sales) AS Total_Sales,
        SUM(F.Profit) AS Total_Profit
    FROM Fact_Sales F
    JOIN Dim_Product P
        ON F.Product_Key = P.Product_Key
    GROUP BY
        P.Category,
        P.Product_ID,
        P.Product_Name
),
RankedProducts AS
(
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY Category
            ORDER BY Total_Sales DESC
        ) AS Product_Rank
    FROM ProductSales
)
SELECT
    Category,
    Product_ID,
    Product_Name,
    Total_Sales,
    Total_Profit,
    Product_Rank
FROM RankedProducts
WHERE Product_Rank <= 5
ORDER BY Category, Product_Rank;
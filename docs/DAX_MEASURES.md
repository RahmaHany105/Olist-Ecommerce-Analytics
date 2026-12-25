# DAX measures (table `_Measures`)

## Total Sales
```DAX
SUM(OrderItems[price])
```

## Total Freight
```DAX
SUM(OrderItems[freight_value])
```

## Total Revenue
```DAX
[Total Sales] + [Total Freight]
```

## Total Orders
```DAX
SWITCH(
    TRUE(),
    ISCROSSFILTERED(Products) || ISCROSSFILTERED(Sellers) || ISFILTERED(OrderItems[Price Band]) || ISFILTERED(OrderItems[Freight Band]),
        CALCULATE(COUNTROWS(Orders), CROSSFILTER(OrderItems[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Payments[payment_type]) || ISFILTERED(Payments[payment_installments]) || ISFILTERED(Payments[Value Band]),
        CALCULATE(COUNTROWS(Orders), CROSSFILTER(Payments[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Reviews[review_score]),
        CALCULATE(COUNTROWS(Orders), CROSSFILTER(Reviews[order_id], Orders[order_id], BOTH)),
    COUNTROWS(Orders)
)
```

## Orders With Items
```DAX
DISTINCTCOUNT(OrderItems[order_id])
```

## Average Order Value
```DAX
DIVIDE([Total Sales], [Orders With Items])
```

## Average Freight
```DAX
AVERAGE(OrderItems[freight_value])
```

## Average Product Price
```DAX
AVERAGE(OrderItems[price])
```

## Delivered Orders
```DAX
CALCULATE([Total Orders], KEEPFILTERS(Orders[order_status] = "delivered"))
```

## Canceled Orders
```DAX
CALCULATE([Total Orders], KEEPFILTERS(Orders[order_status] = "canceled"))
```

## Other Orders
```DAX
[Total Orders] - [Delivered Orders] - [Canceled Orders]
```

## Delivery Rate
```DAX
DIVIDE([Delivered Orders], [Total Orders])
```

## Cancellation Rate
```DAX
DIVIDE([Canceled Orders], [Total Orders])
```

## Total Order Items
```DAX
COUNTROWS(OrderItems)
```

## Average Items Per Order
```DAX
DIVIDE([Total Order Items], [Orders With Items])
```

## Total Customers
```DAX
SWITCH(
    TRUE(),
    ISCROSSFILTERED(Products) || ISCROSSFILTERED(Sellers) || ISFILTERED(OrderItems[Price Band]) || ISFILTERED(OrderItems[Freight Band]),
        CALCULATE(CALCULATE(DISTINCTCOUNT(Customers[customer_unique_id]), CROSSFILTER(Orders[customer_id], Customers[customer_id], BOTH)), CROSSFILTER(OrderItems[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Payments[payment_type]) || ISFILTERED(Payments[payment_installments]) || ISFILTERED(Payments[Value Band]),
        CALCULATE(CALCULATE(DISTINCTCOUNT(Customers[customer_unique_id]), CROSSFILTER(Orders[customer_id], Customers[customer_id], BOTH)), CROSSFILTER(Payments[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Reviews[review_score]),
        CALCULATE(CALCULATE(DISTINCTCOUNT(Customers[customer_unique_id]), CROSSFILTER(Orders[customer_id], Customers[customer_id], BOTH)), CROSSFILTER(Reviews[order_id], Orders[order_id], BOTH)),
    CALCULATE(DISTINCTCOUNT(Customers[customer_unique_id]), CROSSFILTER(Orders[customer_id], Customers[customer_id], BOTH))
)
```

## Customer Records
```DAX
COUNTROWS(Customers)
```

## Average Orders Per Customer
```DAX
DIVIDE([Total Orders], [Total Customers])
```

## One-Time Customers
```DAX
COUNTROWS(FILTER(VALUES(Customers[customer_unique_id]), CALCULATE(COUNTROWS(Orders)) = 1))
```

## Repeat Customers
```DAX
COUNTROWS(FILTER(VALUES(Customers[customer_unique_id]), CALCULATE(COUNTROWS(Orders)) > 1))
```

## Repeat Customer Rate
```DAX
DIVIDE([Repeat Customers], [One-Time Customers] + [Repeat Customers])
```

## Total Products
```DAX
IF(ISFILTERED(Dim_Date) || ISFILTERED(Customers), DISTINCTCOUNT(OrderItems[product_id]), COUNTROWS(Products))
```

## Total Sellers
```DAX
COUNTROWS(Sellers)
```

## Total Product Categories
```DAX
CALCULATE(DISTINCTCOUNT(Products[product_category_name]), KEEPFILTERS(Products[product_category_name] <> "unknown"))
```

## Total Payments
```DAX
SUM(Payments[payment_value])
```

## Total Payment Transactions
```DAX
COUNTROWS(Payments)
```

## Average Payment Value
```DAX
AVERAGE(Payments[payment_value])
```

## Payment Methods
```DAX
CALCULATE(DISTINCTCOUNT(Payments[payment_type]), KEEPFILTERS(Payments[payment_type] <> "not_defined"))
```

## Orders By Payment
```DAX
DISTINCTCOUNT(Payments[order_id])
```

## Total Reviews
```DAX
COUNTROWS(Reviews)
```

## Orders With Reviews
```DAX
DISTINCTCOUNT(Reviews[order_id])
```

## Average Review Score
```DAX
AVERAGE(Reviews[review_score])
```

## Positive Reviews
```DAX
CALCULATE([Total Reviews], KEEPFILTERS(Reviews[review_score] >= 4))
```

## Negative Reviews
```DAX
CALCULATE([Total Reviews], KEEPFILTERS(Reviews[review_score] <= 2))
```

## Positive Review Rate
```DAX
DIVIDE([Positive Reviews], [Total Reviews])
```

## Negative Review Rate
```DAX
DIVIDE([Negative Reviews], [Total Reviews])
```

## Delivered With Date
```DAX
SWITCH(
    TRUE(),
    ISCROSSFILTERED(Products) || ISCROSSFILTERED(Sellers) || ISFILTERED(OrderItems[Price Band]) || ISFILTERED(OrderItems[Freight Band]),
        CALCULATE(CALCULATE(COUNTROWS(Orders), KEEPFILTERS(FILTER(ALL(Orders[order_status], Orders[order_delivered_customer_date]), Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date])))), CROSSFILTER(OrderItems[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Payments[payment_type]) || ISFILTERED(Payments[payment_installments]) || ISFILTERED(Payments[Value Band]),
        CALCULATE(CALCULATE(COUNTROWS(Orders), KEEPFILTERS(FILTER(ALL(Orders[order_status], Orders[order_delivered_customer_date]), Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date])))), CROSSFILTER(Payments[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Reviews[review_score]),
        CALCULATE(CALCULATE(COUNTROWS(Orders), KEEPFILTERS(FILTER(ALL(Orders[order_status], Orders[order_delivered_customer_date]), Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date])))), CROSSFILTER(Reviews[order_id], Orders[order_id], BOTH)),
    CALCULATE(COUNTROWS(Orders), KEEPFILTERS(FILTER(ALL(Orders[order_status], Orders[order_delivered_customer_date]), Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date]))))
)
```

## On-Time Deliveries
```DAX
SWITCH(
    TRUE(),
    ISCROSSFILTERED(Products) || ISCROSSFILTERED(Sellers) || ISFILTERED(OrderItems[Price Band]) || ISFILTERED(OrderItems[Freight Band]),
        CALCULATE(COUNTROWS(FILTER(Orders, Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date]) && Orders[order_delivered_customer_date] <= Orders[order_estimated_delivery_date])), CROSSFILTER(OrderItems[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Payments[payment_type]) || ISFILTERED(Payments[payment_installments]) || ISFILTERED(Payments[Value Band]),
        CALCULATE(COUNTROWS(FILTER(Orders, Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date]) && Orders[order_delivered_customer_date] <= Orders[order_estimated_delivery_date])), CROSSFILTER(Payments[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Reviews[review_score]),
        CALCULATE(COUNTROWS(FILTER(Orders, Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date]) && Orders[order_delivered_customer_date] <= Orders[order_estimated_delivery_date])), CROSSFILTER(Reviews[order_id], Orders[order_id], BOTH)),
    COUNTROWS(FILTER(Orders, Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date]) && Orders[order_delivered_customer_date] <= Orders[order_estimated_delivery_date]))
)
```

## Late Deliveries
```DAX
[Delivered With Date] - [On-Time Deliveries]
```

## On-Time Delivery Rate
```DAX
DIVIDE([On-Time Deliveries], [Delivered With Date])
```

## Average Delivery Time
```DAX
SWITCH(
    TRUE(),
    ISCROSSFILTERED(Products) || ISCROSSFILTERED(Sellers) || ISFILTERED(OrderItems[Price Band]) || ISFILTERED(OrderItems[Freight Band]),
        CALCULATE(AVERAGEX(FILTER(Orders, Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date])), Orders[order_delivered_customer_date] - Orders[order_purchase_timestamp]), CROSSFILTER(OrderItems[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Payments[payment_type]) || ISFILTERED(Payments[payment_installments]) || ISFILTERED(Payments[Value Band]),
        CALCULATE(AVERAGEX(FILTER(Orders, Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date])), Orders[order_delivered_customer_date] - Orders[order_purchase_timestamp]), CROSSFILTER(Payments[order_id], Orders[order_id], BOTH)),
    ISFILTERED(Reviews[review_score]),
        CALCULATE(AVERAGEX(FILTER(Orders, Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date])), Orders[order_delivered_customer_date] - Orders[order_purchase_timestamp]), CROSSFILTER(Reviews[order_id], Orders[order_id], BOTH)),
    AVERAGEX(FILTER(Orders, Orders[order_status] = "delivered" && NOT ISBLANK(Orders[order_delivered_customer_date])), Orders[order_delivered_customer_date] - Orders[order_purchase_timestamp])
)
```

## Monthly Sales
```DAX
[Total Sales]
```

## Current Month Sales
```DAX
VAR LastDay = MIN(MAX(Dim_Date[Date]), DATE(2018, 8, 31))
RETURN CALCULATE([Total Sales], DATESMTD(FILTER(ALL(Dim_Date[Date]), Dim_Date[Date] = LastDay)))
```

## Sales Previous Month
```DAX
VAR LastDay = MIN(MAX(Dim_Date[Date]), DATE(2018, 8, 31))
RETURN CALCULATE([Total Sales], PREVIOUSMONTH(FILTER(ALL(Dim_Date[Date]), Dim_Date[Date] = LastDay)))
```

## Sales Growth
```DAX
IF(NOT ISBLANK([Sales Previous Month]), [Current Month Sales] - [Sales Previous Month])
```

## Sales Growth %
```DAX
DIVIDE([Sales Growth], [Sales Previous Month])
```

## Yearly Sales
```DAX
VAR LastDay = MIN(MAX(Dim_Date[Date]), DATE(2018, 8, 31))
RETURN CALCULATE([Total Sales], DATESYTD(FILTER(ALL(Dim_Date[Date]), Dim_Date[Date] = LastDay)))
```

## Sales YoY Growth %
```DAX
VAR LastDay = MIN(MAX(Dim_Date[Date]), DATE(2018, 8, 31))
VAR Cur = [Yearly Sales]
VAR Prev = CALCULATE([Total Sales], SAMEPERIODLASTYEAR(DATESYTD(FILTER(ALL(Dim_Date[Date]), Dim_Date[Date] = LastDay))))
RETURN IF(YEAR(LastDay) = 2018, DIVIDE(Cur - Prev, Prev))
```

## Title Sales Trend
```DAX
"Monthly Sales  •  latest month growth " & IF(ISBLANK([Sales Growth %]), "n/a", FORMAT([Sales Growth %], "+0.0%;-0.0%"))
```

## Insight Loyalty
```DAX
"Loyalty: " & FORMAT([Repeat Customer Rate], "0.0%") & " of customers ordered more than once."
```

## Insight Satisfaction
```DAX
FORMAT([Positive Review Rate], "0.0%") & " positive vs " & FORMAT([Negative Review Rate], "0.0%") & " negative reviews."
```

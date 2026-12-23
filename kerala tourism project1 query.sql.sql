
/*
PROJECT: KERALA TOURISM ANALYTICS

PERIOD: 2015–2024

TOOLS:
- PostgreSQL
- Power BI

OBJECTIVE:
To analyse domestic and foreign tourism trends,
tourism earnings, COVID-19 impact, recovery,
and foreign tourist source markets.

SQL ANALYSIS
*/
--===================================================================================================================
/*
QUERY 1: DOMESTIC TOURISM GROWTH ANALYSIS

Business Question:
How has domestic tourism in Kerala changed year by year?

Purpose:
To identify annual growth trends and major declines
in domestic tourist visits.
*/
with s1 as(
select
	visit.year,flow.no_of_tourists,earning.foreign_earning,per_of_variation_over_year,kerala_visit,india_visit
	from visit
	join flow
	on visit.year=flow.year
	join earning
	on flow.year=earning.year        
s2 as(
select 
year,no_of_tourists,per_of_variation_over_year,
lag(no_of_tourists) over(order by year) as previous
from s1
),
s3 as(
select
year,no_of_tourists,per_of_variation_over_year,
round((no_of_tourists-previous)*100.0/previous,2) as per
from s2
),
---------------------------------------------------------------------------------------------------------------------
/*
QUERY 2: HIGHEST AND LOWEST DOMESTIC TOURIST VISITS

Business Question
Which years recorded the highest and lowest
domestic tourist visits in Kerala?

Purpose:
To identify highest and lowest domestic tourism years.
*/
s4 as(
select( 
select year                 
from s3
order by no_of_tourists desc limit 1) highyear,
max(no_of_tourists) as highest,
(select year
from s3
order by no_of_tourists asc limit 1) as lowestyear,
min(no_of_tourists) as lowest
from s3
),

---------------------------------------------------------------------------------------------------------------------
/*
QUERY 3: FOREIGN TOURISM GROWTH ANALYSIS

Business Question:
How has foreign tourist visitation to Kerala
changed year by year?

Purpose:
To identify annual growth trends and major declines
in foreign tourist visits.
*/
s5 as(
select
year,kerala_visit,      --query 3 foreign tourism yoy analysis
lag(kerala_visit) over( order by year) as prevoius
from s1
),
s6 as(
select
year,
round((kerala_visit-prevoius)*100.0/prevoius,2) as per 
from s5
),

---------------------------------------------------------------------------------------------------------------------
/*
QUERY 4: HIGHEST AND LOWEST FOREIGN TOURIST VISITS

Business Question:
Which years recorded the highest and lowest
foreign tourist visits to Kerala?

Purpose:
To identify peak and lowest foreign tourism years.
*/

s7 as (
select(
select year     
from s5
order by kerala_visit desc limit 1) as highyear,
max(kerala_visit) as highest,
(select year
from s5
order by kerala_visit asc limit 1) as lowyear,
min(kerala_visit) as lowest
from s5
),
--------------------------------------------------------------------------------------------------------------------
/*
QUERY 5: INDIA VS KERALA FOREIGN TOURISM GROWTH

Business Question:
How does Kerala's foreign tourism growth compare
with India's foreign tourism growth?

Purpose:
To compare annual growth rates and understand
Kerala's performance against the national trend.
*/

s8 as(
select
year,india_visit,kerala_visit,    --query 5 INDIA VS KERALA TOURISM GROWTH
lag(india_visit) over (order by year) as indprevious,
lag(kerala_visit) over (order by year ) as keralaprevious
from s1
),
s9 as(
select
year,
round((india_visit-indprevious)*100.0/indprevious,2) as indgrowth,
round((kerala_visit-keralaprevious)*100.0/keralaprevious,2) as keralarowth
from s8
),
s10 as (
select
year,indgrowth ,keralarowth,
case
when  keralarowth >indgrowth then 'kerala'
when keralarowth <indgrowth then 'india'
else 'equal' 
end as status
from s9
),
--------------------------------------------------------------------------------------------------------------------
/*
QUERY 6: COVID-19 IMPACT ON TOURISM

Business Question:
How severely did COVID-19 affect domestic
and foreign tourism in Kerala?

Purpose:
To compare the decline in tourist visits
during the pandemic.
*/

-- ALREADY INCLUDED IN THE QUERY 5 
------------------------------------------------------------------------------------------------------------------

/*
QUERY 7: TOURISM RECOVERY TO PRE-PANDEMIC LEVELS

Business Question:
When did domestic and foreign tourism recover
to their 2019 pre-pandemic visitor levels?

Purpose:
To identify the recovery status of both
tourism segments.
*/

s11 as(
select-- domestic tourist recoverd 2019 impact
year 
from flow
where no_of_tourists >=(
select
no_of_tourists
from flow
where year>2019
) 
limit 1
)
----------------------------------------------------------------------------------------------------------------------
--QUERY 7
select     -- foreign tourist recoverd 2019 impact
year ,kerala_visit,
case
when kerala_visit >=(
select
kerala_visit
from visit
where year =2019)
then  'above 2019'
else 'not above 2019'
end as status
from visit
where year> 2019
order by year asc ;

--------------------------------------------------------------------------------------------------------------------
/*
QUERY 8: TOURISM EARNINGS GROWTH ANALYSIS

Business Question:
How have domestic tourism earnings and foreign
exchange earnings changed over the years?

Purpose:
To analyse annual earnings growth and identify
the impact of COVID-19.
*/
with w1 as(
SELECT year,foreign_earning,domestic_earning,        ----------query 8 tourism earning analysis
lag(foreign_earning) over(order by year) as earningforeignprevious,
lag(domestic_earning) over(order by year ) as earningdomesticprevious
FROM EARNING
)
select
year,
round((foreign_earning-earningforeignprevious)*100.0/earningforeignprevious,2) as foreign_earn_per,
round((domestic_earning-earningdomesticprevious)*100.0/earningdomesticprevious,2) as domestic_earn_per
from w1
order by year ;
-------------------------------------------------------------------------------------------------------------------

/*
QUERY 9: AVERAGE EARNINGS PER TOURIST

Business Question:
What is the average earning generated per
domestic and foreign tourist?

Purpose:
To compare average earnings per tourist
for both tourism segments.
*/

with a1 as(  -----------query 9 average earning per tourist
select
earning.foreign_earning,earning.domestic_earning,flow.no_of_tourists,visit.kerala_visit
from earning
join flow
on earning.year=flow.year
join visit
on flow.year=visit.year
)
select 
round((foreign_earning/kerala_visit)*10000000,2) as foreign_avg_earning,
round((domestic_earning/no_of_tourists)*10000000,2) as domestic_avg_earning
from a1;
































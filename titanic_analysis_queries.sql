-- ==============================================================================
-- TITANIC SURVIVAL ANALYSIS: END-TO-END SQL ANALYTICAL QUERIES
-- Database Engine Compatibility: SQLite, PostgreSQL, MySQL, SQL Server
-- Table Name: titanic_passengers (Cleaned Titanic Dataset)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- QUERY 1: Overall Fleet Survival Metrics
-- Question: What were the total passenger count, total survivors, total casualties,
--           and the fleet-wide survival rate?
-- Functions Used: COUNT, SUM, ROUND, Aggregate Functions
-- ------------------------------------------------------------------------------
SELECT 
    COUNT(*) AS total_passengers,
    SUM(Survived) AS total_survivors,
    COUNT(*) - SUM(Survived) AS total_casualties,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS overall_survival_rate_pct,
    ROUND(AVG(Age), 2) AS average_passenger_age,
    ROUND(AVG(Fare), 2) AS average_ticket_fare
FROM titanic_passengers;


-- ------------------------------------------------------------------------------
-- QUERY 2: Gender-Based Survival Disparity ("Women and Children First" Protocol)
-- Question: How did survival rates differ between male and female passengers?
-- Clauses Used: SELECT, GROUP BY, ORDER BY, Aggregate Functions
-- ------------------------------------------------------------------------------
SELECT 
    Sex,
    COUNT(*) AS total_passengers,
    SUM(Survived) AS survived_count,
    COUNT(*) - SUM(Survived) AS deceased_count,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct
FROM titanic_passengers
GROUP BY Sex
ORDER BY survival_rate_pct DESC;


-- ------------------------------------------------------------------------------
-- QUERY 3: Socio-Economic Class Disparity
-- Question: What was the survival probability and average fare across Passenger Classes?
-- Clauses Used: SELECT, GROUP BY, ORDER BY, Aggregate Functions
-- ------------------------------------------------------------------------------
SELECT 
    Pclass AS passenger_class,
    COUNT(*) AS total_passengers,
    SUM(Survived) AS survived_count,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct,
    ROUND(AVG(Fare), 2) AS average_fare,
    ROUND(AVG(Age), 2) AS average_age
FROM titanic_passengers
GROUP BY Pclass
ORDER BY Pclass ASC;


-- ------------------------------------------------------------------------------
-- QUERY 4: Intersection of Gender and Socio-Economic Class
-- Question: How did the combination of passenger class and gender impact survival?
-- Clauses Used: SELECT, GROUP BY, ORDER BY
-- ------------------------------------------------------------------------------
SELECT 
    Pclass AS passenger_class,
    Sex,
    COUNT(*) AS total_passengers,
    SUM(Survived) AS survived_count,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct
FROM titanic_passengers
GROUP BY Pclass, Sex
ORDER BY Pclass ASC, survival_rate_pct DESC;


-- ------------------------------------------------------------------------------
-- QUERY 5: Age Demographic Cohort Survival Analysis
-- Question: How did survival rates vary across distinct developmental age stages?
-- Clauses Used: CASE WHEN, GROUP BY, ORDER BY
-- ------------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN Age < 12 THEN '1. Child (0-11)'
        WHEN Age BETWEEN 12 AND 17 THEN '2. Adolescent (12-17)'
        WHEN Age BETWEEN 18 AND 35 THEN '3. Young Adult (18-35)'
        WHEN Age BETWEEN 36 AND 59 THEN '4. Middle-Aged (36-59)'
        ELSE '5. Senior (60+)'
    END AS age_cohort,
    COUNT(*) AS total_passengers,
    SUM(Survived) AS survived_count,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct,
    ROUND(AVG(Fare), 2) AS average_fare
FROM titanic_passengers
GROUP BY age_cohort
ORDER BY age_cohort ASC;


-- ------------------------------------------------------------------------------
-- QUERY 6: Ticket Fare Economic Dispersion by Class
-- Question: What were the minimum, average, and maximum fares per class?
-- Clauses Used: MIN, MAX, AVG, GROUP BY, WHERE
-- ------------------------------------------------------------------------------
SELECT 
    Pclass AS passenger_class,
    COUNT(*) AS ticket_count,
    ROUND(MIN(Fare), 2) AS minimum_fare,
    ROUND(AVG(Fare), 2) AS average_fare,
    ROUND(MAX(Fare), 2) AS maximum_fare
FROM titanic_passengers
WHERE Fare > 0
GROUP BY Pclass
ORDER BY Pclass ASC;


-- ------------------------------------------------------------------------------
-- QUERY 7: Impact of Family Dynamics on Survival (Solo vs Small vs Large Families)
-- Question: Did travelling with family improve or impair survival chances?
-- Clauses Used: CASE WHEN, GROUP BY, ORDER BY
-- ------------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN (SibSp + Parch) = 0 THEN 'Solo Traveler (1)'
        WHEN (SibSp + Parch) BETWEEN 1 AND 3 THEN 'Small Family (2-4)'
        ELSE 'Large Family (5+)'
    END AS family_category,
    COUNT(*) AS total_passengers,
    SUM(Survived) AS survived_count,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct,
    ROUND(AVG(Fare), 2) AS average_fare
FROM titanic_passengers
GROUP BY family_category
ORDER BY survival_rate_pct DESC;


-- ------------------------------------------------------------------------------
-- QUERY 8: Port of Embarkation Survival & Economic Profile
-- Question: What were the passenger demographics and survival rates by port of departure?
-- Clauses Used: CASE WHEN, GROUP BY, ORDER BY
-- ------------------------------------------------------------------------------
SELECT 
    Embarked AS port_code,
    CASE 
        WHEN Embarked = 'C' THEN 'Cherbourg, France'
        WHEN Embarked = 'Q' THEN 'Queenstown, Ireland'
        WHEN Embarked = 'S' THEN 'Southampton, England'
        ELSE 'Unknown Port'
    END AS port_name,
    COUNT(*) AS passengers_embarked,
    SUM(Survived) AS survived_count,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct,
    ROUND(AVG(Fare), 2) AS average_fare
FROM titanic_passengers
GROUP BY Embarked
ORDER BY survival_rate_pct DESC;


-- ------------------------------------------------------------------------------
-- QUERY 9: Social Honorifics & Title Impact on Survival
-- Question: How did honorific titles (Mr, Mrs, Miss, Master, Rare) correlate with survival?
-- Clauses Used: SELECT, GROUP BY, HAVING, ORDER BY
-- ------------------------------------------------------------------------------
SELECT 
    Title,
    COUNT(*) AS passenger_count,
    SUM(Survived) AS survived_count,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct,
    ROUND(AVG(Age), 1) AS average_age
FROM titanic_passengers
GROUP BY Title
HAVING COUNT(*) >= 5
ORDER BY survival_rate_pct DESC;


-- ------------------------------------------------------------------------------
-- QUERY 10: Filtering Elite Fare Classes using HAVING
-- Question: Which passenger classes had an average fare higher than the fleet-wide average?
-- Clauses Used: GROUP BY, HAVING, Subquery
-- ------------------------------------------------------------------------------
SELECT 
    Pclass AS passenger_class,
    COUNT(*) AS passenger_count,
    ROUND(AVG(Fare), 2) AS class_average_fare,
    ROUND((SELECT AVG(Fare) FROM titanic_passengers), 2) AS fleet_average_fare,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct
FROM titanic_passengers
GROUP BY Pclass
HAVING AVG(Fare) > (SELECT AVG(Fare) FROM titanic_passengers)
ORDER BY class_average_fare DESC;


-- ------------------------------------------------------------------------------
-- QUERY 11: High-Performing Embarkation Ports Filtered by Volume & Survival Rate
-- Question: Which embarkation ports achieved >= 40% survival rate with at least 50 passengers?
-- Clauses Used: GROUP BY, HAVING, Aggregate Conditions
-- ------------------------------------------------------------------------------
SELECT 
    Embarked AS port_code,
    COUNT(*) AS total_passengers,
    SUM(Survived) AS survivors,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct
FROM titanic_passengers
GROUP BY Embarked
HAVING COUNT(*) >= 50 
   AND (SUM(Survived) * 100.0 / COUNT(*)) >= 40.0
ORDER BY survival_rate_pct DESC;


-- ------------------------------------------------------------------------------
-- QUERY 12: Traveling Alone Flag Evaluation
-- Question: What was the exact survival disparity between solitary and non-solitary travelers?
-- Clauses Used: CASE WHEN, GROUP BY, Aggregate Functions
-- ------------------------------------------------------------------------------
SELECT 
    CASE WHEN IsAlone = 1 THEN 'Traveling Alone' ELSE 'Traveling with Companions' END AS companionship_status,
    COUNT(*) AS total_passengers,
    SUM(Survived) AS survivors,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct,
    ROUND(AVG(Fare), 2) AS average_fare
FROM titanic_passengers
GROUP BY IsAlone
ORDER BY survival_rate_pct DESC;


-- ------------------------------------------------------------------------------
-- QUERY 13: Top 10% Wealthiest Travelers vs Fleet Survival
-- Question: What was the survival rate of passengers paying fares in the top 10% tier (> $77.96)?
-- Clauses Used: WHERE, Subquery, Aggregate Functions
-- ------------------------------------------------------------------------------
SELECT 
    'Top 10% Wealth Tier (Fare >= $77.96)' AS passenger_cohort,
    COUNT(*) AS cohort_count,
    SUM(Survived) AS survivors,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct,
    ROUND(AVG(Fare), 2) AS average_fare_paid
FROM titanic_passengers
WHERE Fare >= 77.96
UNION ALL
SELECT 
    'Remaining 90% Passengers (Fare < $77.96)' AS passenger_cohort,
    COUNT(*) AS cohort_count,
    SUM(Survived) AS survivors,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct,
    ROUND(AVG(Fare), 2) AS average_fare_paid
FROM titanic_passengers
WHERE Fare < 77.96;


-- ------------------------------------------------------------------------------
-- QUERY 14: Cabin Deck Location & Spatial Survival Analysis
-- Question: How did physical location / deck assignment impact evacuation success?
-- Clauses Used: GROUP BY, ORDER BY, Aggregate Functions
-- ------------------------------------------------------------------------------
SELECT 
    Deck,
    COUNT(*) AS passengers_on_deck,
    SUM(Survived) AS survivors,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct,
    ROUND(AVG(Fare), 2) AS average_deck_fare
FROM titanic_passengers
GROUP BY Deck
ORDER BY 
    CASE WHEN Deck = 'Unknown' THEN 1 ELSE 0 END ASC,
    survival_rate_pct DESC;


-- ------------------------------------------------------------------------------
-- QUERY 15: Composite Demographic Risk Profiling Matrix
-- Question: What were the most vulnerable vs most protected demographic segments across the ship?
-- Clauses Used: SELECT, CASE WHEN, GROUP BY, HAVING, ORDER BY
-- ------------------------------------------------------------------------------
SELECT 
    Pclass AS passenger_class,
    Sex,
    CASE 
        WHEN Age < 18 THEN 'Minor (<18)'
        WHEN Age BETWEEN 18 AND 50 THEN 'Adult (18-50)'
        ELSE 'Older Adult (50+)'
    END AS age_bracket,
    COUNT(*) AS segment_size,
    SUM(Survived) AS survivors,
    ROUND(SUM(Survived) * 100.0 / COUNT(*), 2) AS survival_rate_pct
FROM titanic_passengers
GROUP BY Pclass, Sex, age_bracket
HAVING COUNT(*) >= 10
ORDER BY survival_rate_pct DESC;

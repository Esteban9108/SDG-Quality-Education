USE education_data;

-- 1. Region type vs average test score and graduation rate
-- Compares the regions types on school outcomes 
SELECT 
    r.region_type,
    ROUND(AVG(sp.avg_test_score), 1) AS avg_test_score,
    ROUND(AVG(sp.graduation_rate), 1) AS avg_grad_rate
FROM regions r
JOIN schools s ON r.region_id = s.region_id
JOIN school_performance sp ON s.school_id = sp.school_id
GROUP BY r.region_type;

-- 2. Class size groups vs average test score
-- Groups teachers by class size and shows the average school test score for each group
SELECT 
    CASE 
        WHEN t.class_size <= 20 THEN 'Small (≤20)'
        WHEN t.class_size <= 26 THEN 'Medium (21-26)'
        ELSE 'Large (27+)'
    END AS class_size_group,
    ROUND(AVG(sp.avg_test_score), 1) AS avg_test_score
FROM teachers t
JOIN school_performance sp ON t.school_id = sp.school_id
GROUP BY class_size_group;

-- 3. Teacher experience groups vs average test score
-- Groups teachers by tehir years of experience and shows the average school test score.
SELECT 
    CASE 
        WHEN t.years_experience < 5 THEN '0-4 years'
        WHEN t.years_experience < 12 THEN '5-11 years'
        ELSE '12+ years'
    END AS experience_group,
    ROUND(AVG(sp.avg_test_score), 1) AS avg_test_score
FROM teachers t
JOIN school_performance sp ON t.school_id = sp.school_id
GROUP BY experience_group;

-- 4. salary vs class size 
-- Shows the teacher's average salary for each class sizes.
SELECT 
    CASE 
        WHEN class_size <= 20 THEN 'Small (≤20)'
        WHEN class_size <= 26 THEN 'Medium (21-26)'
        ELSE 'Large (27+)'
    END AS class_size_group,
    ROUND(AVG(salary), 0) AS avg_salary
FROM teachers
GROUP BY class_size_group;

--5. salary vs test scores
-- Groups teacher's average salary and shows the average school test score.
SELECT 
    CASE 
        WHEN t.salary < 60000 THEN 'Under 60k'
        WHEN t.salary < 75000 THEN '60k-75k'
        ELSE '75k+'
    END AS salary_group,
    ROUND(AVG(sp.avg_test_score), 1) AS avg_test_score
FROM teachers t
JOIN school_performance sp ON t.school_id = sp.school_id
GROUP BY salary_group
ORDER BY avg_test_score DESC;

-- 6. Homework load vs average test score
--
SELECT 
    t.homework_load,
    ROUND(AVG(sp.avg_test_score), 1) AS avg_test_score,
    COUNT(*) AS num_teachers
FROM teachers t
JOIN school_performance sp ON t.school_id = sp.school_id
GROUP BY t.homework_load
ORDER BY avg_test_score DESC;

-- 7. Turnover rate vs school test scores
-- Groups teacher turnover rate and shows average test score.
SELECT 
    CASE 
        WHEN s.turnover_rate < 12 THEN 'Low (<12%)'
        WHEN s.turnover_rate < 18 THEN 'Medium (12-18%)'
        ELSE 'High (18%+)'
    END AS turnover_group,
    ROUND(AVG(sp.avg_test_score), 1) AS avg_test_score,
    COUNT(*) AS num_schools
FROM schools s
JOIN school_performance sp ON s.school_id = sp.school_id
GROUP BY turnover_group
ORDER BY avg_test_score DESC;
USE FIFA_World_Cup;
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES;

SELECT COUNT(*) AS Total_Matches
FROM dbo.matches_cleaned;


--unique team participited

SELECT COUNT(*) AS Total_Teams
FROM
(
    SELECT Home_Team
    FROM dbo.matches_cleaned

    UNION

    SELECT Away_Team
    FROM dbo.matches_cleaned
) AS Teams;


--How many total goal in Tournament.

SELECT
    SUM(home_score + away_score) AS Total_Goals
FROM dbo.matches_cleaned;


--Average Goals Per Match

SELECT
    AVG(home_score + away_score) AS Average_Goals_Per_Match
FROM dbo.matches_cleaned;

-- Lowest scoring match in Tournament.

SELECT TOP 1
    Home_Team,
    Away_Team,
    home_score,
    away_score,
    (home_score + away_score) AS Total_Goals
FROM dbo.matches_cleaned
ORDER BY Total_Goals ASC;


-- Business Problem 
-- Match Result Distribution

SELECT
    CASE
        WHEN home_score > away_score THEN 'Home Win'
        WHEN home_score < away_score THEN 'Away Win'
        ELSE 'Draw'
    END AS Match_Result,

    COUNT(*) AS Total_Matches

FROM dbo.matches_cleaned

GROUP BY
    CASE
        WHEN home_score > away_score THEN 'Home Win'
        WHEN home_score < away_score THEN 'Away Win'
        ELSE 'Draw'
    END

ORDER BY Total_Matches DESC;





--Find the Top 10 teams with the highest number of goals
--scored in the tournament.


SELECT TOP 10
    Team_Name,
    SUM(Goals_Scored) AS Total_Goals
FROM
(
    -- Goals scored as Home Team
    SELECT
        Home_Team AS Team_Name,
        home_score AS Goals_Scored
    FROM dbo.matches_cleaned

    UNION ALL

    -- Goals scored as Away Team
    SELECT
        Away_Team AS Team_Name,
        away_score AS Goals_Scored
    FROM dbo.matches_cleaned

) AS TeamGoals

GROUP BY Team_Name

ORDER BY Total_Goals DESC;



--Find the Top 10 teams that conceded the fewest goals
--during the tournament.



SELECT TOP 10
    Team_Name,
    SUM(Goals_Conceded) AS Total_Goals_Conceded
FROM
(
    -- Goals conceded while playing at home
    SELECT
        Home_Team AS Team_Name,
        away_score AS Goals_Conceded
    FROM dbo.matches_cleaned

    UNION ALL

    -- Goals conceded while playing away
    SELECT
        Away_Team AS Team_Name,
        home_score AS Goals_Conceded
    FROM dbo.matches_cleaned

) AS DefensiveStats

GROUP BY Team_Name

ORDER BY Total_Goals_Conceded ASC;



--Calculate the Goal Difference for every team and rank them.

--Formula:
--Goal Difference = Goals Scored - Goals Conceded



WITH GoalsScored AS
(
    SELECT
        Team_Name,
        SUM(Goals_Scored) AS Goals_Scored
    FROM
    (
        SELECT
            Home_Team AS Team_Name,
            home_score AS Goals_Scored
        FROM dbo.matches_cleaned

        UNION ALL

        SELECT
            Away_Team,
            away_score
        FROM dbo.matches_cleaned
    ) AS GS

    GROUP BY Team_Name
),

GoalsConceded AS
(
    SELECT
        Team_Name,
        SUM(Goals_Conceded) AS Goals_Conceded
    FROM
    (
        SELECT
            Home_Team AS Team_Name,
            away_score AS Goals_Conceded
        FROM dbo.matches_cleaned

        UNION ALL

        SELECT
            Away_Team,
            home_score
        FROM dbo.matches_cleaned
    ) AS GC

    GROUP BY Team_Name
)

SELECT
    gs.Team_Name,
    gs.Goals_Scored,
    gc.Goals_Conceded,
    (gs.Goals_Scored - gc.Goals_Conceded) AS Goal_Difference

FROM GoalsScored gs

INNER JOIN GoalsConceded gc
ON gs.Team_Name = gc.Team_Name

ORDER BY Goal_Difference DESC;



--Rank all teams based on Goal Difference.


WITH GoalsScored AS
(
    SELECT
        Team_Name,
        SUM(Goals_Scored) AS Goals_Scored
    FROM
    (
        SELECT Home_Team AS Team_Name,
               home_score AS Goals_Scored
        FROM dbo.matches_cleaned

        UNION ALL

        SELECT Away_Team,
               away_score
        FROM dbo.matches_cleaned
    ) AS GS

    GROUP BY Team_Name
),

GoalsConceded AS
(
    SELECT
        Team_Name,
        SUM(Goals_Conceded) AS Goals_Conceded
    FROM
    (
        SELECT Home_Team AS Team_Name,
               away_score AS Goals_Conceded
        FROM dbo.matches_cleaned

        UNION ALL

        SELECT Away_Team,
               home_score
        FROM dbo.matches_cleaned
    ) AS GC

    GROUP BY Team_Name
)

SELECT

    RANK() OVER
    (
        ORDER BY
        (gs.Goals_Scored - gc.Goals_Conceded) DESC
    ) AS Team_Rank,

    gs.Team_Name,

    gs.Goals_Scored,

    gc.Goals_Conceded,

    (gs.Goals_Scored - gc.Goals_Conceded) AS Goal_Difference

FROM GoalsScored gs

INNER JOIN GoalsConceded gc
ON gs.Team_Name = gc.Team_Name

ORDER BY Team_Rank;


--Create complete team statistics for every match.


SELECT
    Home_Team AS Team_Name,

    1 AS Matches_Played,

    CASE
        WHEN home_score > away_score THEN 1
        ELSE 0
    END AS Wins,

    CASE
        WHEN home_score = away_score THEN 1
        ELSE 0
    END AS Draws,

    CASE
        WHEN home_score < away_score THEN 1
        ELSE 0
    END AS Losses,

    home_score AS Goals_Scored,

    away_score AS Goals_Conceded

FROM dbo.matches_cleaned

UNION ALL

SELECT

    Away_Team,

    1,

    CASE
        WHEN away_score > home_score THEN 1
        ELSE 0
    END,

    CASE
        WHEN away_score = home_score THEN 1
        ELSE 0
    END,

    CASE
        WHEN away_score < home_score THEN 1
        ELSE 0
    END,

    away_score,

    home_score

FROM dbo.matches_cleaned;



--Calculate the Win Percentage of every team.

SELECT

    Team_Name,

    COUNT(*) AS Matches_Played,

    SUM(Win) AS Wins,

    CAST(
        (SUM(Win) * 100.0) / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Win_Percentage

FROM
(
    -- Home Team
    SELECT
        Home_Team AS Team_Name,

        CASE
            WHEN home_score > away_score THEN 1
            ELSE 0
        END AS Win

    FROM dbo.matches_cleaned

    UNION ALL

    -- Away Team
    SELECT
        Away_Team,

        CASE
            WHEN away_score > home_score THEN 1
            ELSE 0
        END

    FROM dbo.matches_cleaned

) AS TeamResults

GROUP BY Team_Name

ORDER BY Win_Percentage DESC;


--Find the teams with the highest number of draws.


SELECT

    Team_Name,

    COUNT(*) AS Matches_Played,

    SUM(Draws) AS Total_Draws

FROM
(
    -- Home Team
    SELECT

        Home_Team AS Team_Name,

        CASE
            WHEN home_score = away_score THEN 1
            ELSE 0
        END AS Draws

    FROM dbo.matches_cleaned

    UNION ALL

    -- Away Team
    SELECT

        Away_Team,

        CASE
            WHEN away_score = home_score THEN 1
            ELSE 0
        END

    FROM dbo.matches_cleaned

) AS DrawAnalysis

GROUP BY Team_Name

ORDER BY Total_Draws DESC,
         Matches_Played DESC;


--Find the number of matches played in each tournament stage.

SELECT

    stage_id,

    COUNT(*) AS Total_Matches

FROM dbo.matches_cleaned

GROUP BY stage_id

ORDER BY Total_Matches DESC;




--Find the average goals scored per match
--in each tournament stage.

--Formula:
--Average Goals = Total Goals / Total Matches


SELECT

    stage_id,

    COUNT(*) AS Total_Matches,

    SUM(home_score + away_score) AS Total_Goals,

    CAST(
        SUM(home_score + away_score) * 1.0
        / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Avg_Goals_Per_Match

FROM dbo.matches_cleaned

GROUP BY stage_id

ORDER BY Avg_Goals_Per_Match DESC;



--Find the number of matches played
--at each venue.


SELECT

    venue_id,

    COUNT(*) AS Total_Matches

FROM dbo.matches_cleaned

GROUP BY venue_id

ORDER BY Total_Matches DESC;



--Find the total goals scored
--at each venue.


SELECT

    venue_id,

    SUM(home_score + away_score) AS Total_Goals

FROM dbo.matches_cleaned

GROUP BY venue_id

ORDER BY Total_Goals DESC;

--Find the highest-scoring venue
--in the tournament.


SELECT TOP 1

    venue_id,

    COUNT(*) AS Total_Matches,

    SUM(home_score + away_score) AS Total_Goals,

    CAST(
        SUM(home_score + away_score) * 1.0
        / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Avg_Goals_Per_Match

FROM dbo.matches_cleaned

GROUP BY venue_id

ORDER BY Total_Goals DESC;



--Find the Top 3 highest-scoring teams using
--the ROW_NUMBER() window function.


WITH TeamGoals AS
(
    SELECT
        Team_Name,
        SUM(Goals_Scored) AS Total_Goals
    FROM
    (
        SELECT
            Home_Team AS Team_Name,
            home_score AS Goals_Scored
        FROM dbo.matches_cleaned

        UNION ALL

        SELECT
            Away_Team,
            away_score
        FROM dbo.matches_cleaned
    ) AS Goals

    GROUP BY Team_Name
),

RankedTeams AS
(
    SELECT
        Team_Name,
        Total_Goals,

        ROW_NUMBER() OVER
        (
            ORDER BY Total_Goals DESC
        ) AS Team_Rank

    FROM TeamGoals
)

SELECT *

FROM RankedTeams

WHERE Team_Rank <= 3

ORDER BY Team_Rank;


--Rank teams based on total goals scored
--using the RANK() window function.


WITH TeamGoals AS
(
    SELECT
        Team_Name,
        SUM(Goals_Scored) AS Total_Goals
    FROM
    (
        SELECT
            Home_Team AS Team_Name,
            home_score AS Goals_Scored
        FROM dbo.matches_cleaned

        UNION ALL

        SELECT
            Away_Team,
            away_score
        FROM dbo.matches_cleaned
    ) AS Goals

    GROUP BY Team_Name
)

SELECT

    Team_Name,

    Total_Goals,

    RANK() OVER
    (
        ORDER BY Total_Goals DESC
    ) AS Team_Rank

FROM TeamGoals

ORDER BY Team_Rank;



--Rank teams based on total goals scored
--using the DENSE_RANK() window function.


WITH TeamGoals AS
(
    SELECT
        Team_Name,
        SUM(Goals_Scored) AS Total_Goals
    FROM
    (
        SELECT
            Home_Team AS Team_Name,
            home_score AS Goals_Scored
        FROM dbo.matches_cleaned

        UNION ALL

        SELECT
            Away_Team,
            away_score
        FROM dbo.matches_cleaned
    ) AS Goals

    GROUP BY Team_Name
)

SELECT

    Team_Name,

    Total_Goals,

    DENSE_RANK() OVER
    (
        ORDER BY Total_Goals DESC
    ) AS Team_Rank

FROM TeamGoals

ORDER BY Team_Rank;





--Compare each match's total goals with
--the previous match in the same stage.



SELECT

    stage_id,

    DATEFROMPARTS([year], [month], [day]) AS Match_Date,

    Home_Team,

    Away_Team,

    Total_Goals,

    LAG(Total_Goals)
    OVER
    (
        PARTITION BY stage_id
        ORDER BY DATEFROMPARTS([year], [month], [day])
    ) AS Previous_Match_Goals

FROM dbo.matches_cleaned

ORDER BY
    stage_id,
    Match_Date;



--Compare each match's total goals
--with the next match in the same stage.

SELECT

    stage_id,

    DATEFROMPARTS([year], [month], [day]) AS Match_Date,

    Home_Team,

    Away_Team,

    Total_Goals,

    LEAD(Total_Goals)
    OVER
    (
        PARTITION BY stage_id
        ORDER BY DATEFROMPARTS([year], [month], [day])
    ) AS Next_Match_Goals

FROM dbo.matches_cleaned

ORDER BY
    stage_id,
    Match_Date;





--Create a reusable view that shows
--the performance of every team.

DROP VIEW IF EXISTS vw_TeamPerformance;
GO

CREATE VIEW vw_TeamPerformance
AS

SELECT
    Team_Name,
    COUNT(*) AS Matches_Played,
    SUM(Goals_Scored) AS Goals_Scored,
    SUM(Goals_Conceded) AS Goals_Conceded
FROM
(
    SELECT
        Home_Team AS Team_Name,
        home_score AS Goals_Scored,
        away_score AS Goals_Conceded
    FROM dbo.matches_cleaned

    UNION ALL

    SELECT
        Away_Team,
        away_score,
        home_score
    FROM dbo.matches_cleaned
) AS TeamStats
GROUP BY Team_Name;
GO

SELECT *
FROM vw_TeamPerformance;



--Create a Stored Procedure to display
--the performance of every team.

DROP PROCEDURE IF EXISTS sp_TeamPerformance;
GO
CREATE PROCEDURE sp_TeamPerformance
AS
BEGIN

    SELECT *

    FROM vw_TeamPerformance

    ORDER BY Goals_Scored DESC;

END;
GO



--Display the performance of a specific team
--using a parameterized Stored Procedure.



CREATE PROCEDURE sp_TeamDetails

    @TeamName NVARCHAR(100)

AS
BEGIN

    SELECT *

    FROM vw_TeamPerformance

    WHERE Team_Name = @TeamName;

END;
GO


--Create an Executive Summary Report.


SELECT

    (SELECT COUNT(*)
     FROM dbo.matches_cleaned) AS Total_Matches,

    (SELECT COUNT(*)
     FROM
     (
         SELECT Home_Team AS Team
         FROM dbo.matches_cleaned

         UNION

         SELECT Away_Team
         FROM dbo.matches_cleaned
     ) AS Teams
    ) AS Total_Teams,

    (SELECT SUM(home_score + away_score)
     FROM dbo.matches_cleaned) AS Total_Goals,

    (SELECT CAST(AVG(home_score + away_score) AS DECIMAL(5,2))
     FROM dbo.matches_cleaned) AS Avg_Goals_Per_Match;



--Find the Top 5 Goal Scoring Teams.


SELECT TOP 5

    Team_Name,
    Goals_Scored

FROM vw_TeamPerformance

ORDER BY Goals_Scored DESC;




--Find the Top 5 Defensive Teams.


SELECT TOP 5

    Team_Name,
    Goals_Conceded

FROM vw_TeamPerformance

ORDER BY Goals_Conceded ASC;
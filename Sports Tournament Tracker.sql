CREATE DATABASE IF NOT EXISTS sports_tournament_db;
USE sports_tournament_db;

CREATE TABLE Teams (
    team_id INT AUTO_INCREMENT PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL UNIQUE,
    coach VARCHAR(100) NOT NULL,
    home_ground VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Players (
    player_id INT AUTO_INCREMENT PRIMARY KEY,
    team_id INT,
    player_name VARCHAR(100) NOT NULL,
    age INT CHECK (age >= 15 AND age <= 50),
    position VARCHAR(50) NOT NULL,
    jersey_number INT,
    FOREIGN KEY (team_id) REFERENCES Teams(team_id) ON DELETE SET NULL
);

CREATE TABLE Matches (
    match_id INT AUTO_INCREMENT PRIMARY KEY,
    match_date DATE NOT NULL,
    home_team_id INT NOT NULL,
    away_team_id INT NOT NULL,
    home_team_score INT DEFAULT 0 CHECK (home_team_score >= 0),
    away_team_score INT DEFAULT 0 CHECK (away_team_score >= 0),
    stadium VARCHAR(100) NOT NULL,
    FOREIGN KEY (home_team_id) REFERENCES Teams(team_id) ON DELETE CASCADE,
    FOREIGN KEY (away_team_id) REFERENCES Teams(team_id) ON DELETE CASCADE,
    CONSTRAINT chk_different_teams CHECK (home_team_id <> away_team_id)
);

CREATE TABLE Stats (
    stat_id INT AUTO_INCREMENT PRIMARY KEY,
    match_id INT NOT NULL,
    player_id INT NOT NULL,
    goals INT DEFAULT 0 CHECK (goals >= 0),
    assists INT DEFAULT 0 CHECK (assists >= 0),
    minutes_played INT DEFAULT 0 CHECK (minutes_played >= 0 AND minutes_played <= 120),
    yellow_cards INT DEFAULT 0 CHECK (yellow_cards >= 0 AND yellow_cards <= 2),
    red_cards INT DEFAULT 0 CHECK (red_cards >= 0 AND red_cards <= 1),
    FOREIGN KEY (match_id) REFERENCES Matches(match_id) ON DELETE CASCADE,
    FOREIGN KEY (player_id) REFERENCES Players(player_id) ON DELETE CASCADE,
    CONSTRAINT unique_match_player UNIQUE (match_id, player_id)
);

INSERT INTO Teams (team_name, coach, home_ground) VALUES
('Strikers FC', 'Alex Ferguson', 'Old Trafford Stadium'),
('Titans United', 'Pep Guardiola', 'Etihad Arena'),
('Apex Rangers', 'Jurgen Klopp', 'Anfield Park'),
('Shadow Knights', 'Jose Mourinho', 'Stamford Bridge');

INSERT INTO Players (team_id, player_name, age, position, jersey_number) VALUES
(1, 'Marcus Rashford', 26, 'Forward', 10),
(1, 'Bruno Fernandes', 29, 'Midfielder', 8),
(1, 'Andre Onana', 28, 'Goalkeeper', 24),
(2, 'Erling Haaland', 23, 'Forward', 9),
(2, 'Kevin De Bruyne', 32, 'Midfielder', 17),
(2, 'Ederson Moraes', 30, 'Goalkeeper', 31),
(3, 'Mohamed Salah', 31, 'Forward', 11),
(3, 'Alexis Mac Allister', 25, 'Midfielder', 10),
(3, 'Alisson Becker', 31, 'Goalkeeper', 1),
(4, 'Cole Palmer', 22, 'Forward', 20),
(4, 'Enzo Fernandez', 23, 'Midfielder', 8),
(4, 'Robert Sanchez', 26, 'Goalkeeper', 1);

INSERT INTO Matches (match_date, home_team_id, away_team_id, home_team_score, away_team_score, stadium) VALUES
('2026-06-01', 1, 2, 2, 3, 'Old Trafford Stadium'),
('2026-06-03', 3, 4, 1, 0, 'Anfield Park'),
('2026-06-05', 2, 3, 2, 2, 'Etihad Arena'),
('2026-06-07', 4, 1, 1, 2, 'Stamford Bridge'),
('2026-06-09', 1, 3, 0, 0, 'Old Trafford Stadium'),
('2026-06-11', 2, 4, 4, 1, 'Etihad Arena');

INSERT INTO Stats (match_id, player_id, goals, assists, minutes_played, yellow_cards, red_cards) VALUES
(1, 1, 2, 0, 90, 0, 0),
(1, 2, 0, 1, 90, 1, 0),
(1, 4, 2, 1, 90, 0, 0),
(1, 5, 1, 2, 90, 0, 0),
(2, 7, 1, 0, 90, 0, 0),
(2, 8, 0, 1, 85, 1, 0),
(2, 10, 0, 0, 90, 0, 0),
(3, 4, 1, 0, 90, 1, 0),
(3, 5, 1, 1, 90, 0, 0),
(3, 7, 2, 0, 90, 0, 0),
(4, 10, 1, 0, 90, 0, 0),
(4, 11, 0, 1, 75, 0, 0),
(4, 1, 1, 0, 90, 0, 0),
(4, 2, 1, 1, 90, 0, 0),
(5, 1, 0, 0, 90, 0, 0),
(5, 2, 0, 0, 90, 1, 0),
(5, 7, 0, 0, 90, 0, 0),
(5, 8, 0, 0, 90, 0, 0),
(6, 4, 3, 0, 90, 0, 0),
(6, 5, 1, 2, 80, 0, 0),
(6, 10, 1, 0, 90, 1, 0);

SELECT 
    m.match_id,
    m.match_date,
    t1.team_name AS home_team,
    t2.team_name AS away_team,
    CONCAT(m.home_team_score, ' - ', m.away_team_score) AS scoreline,
    m.stadium
FROM Matches m
JOIN Teams t1 ON m.home_team_id = t1.team_id
JOIN Teams t2 ON m.away_team_id = t2.team_id
ORDER BY m.match_date ASC;

SELECT 
    p.player_name,
    t.team_name,
    SUM(s.goals) AS total_goals_scored,
    SUM(s.assists) AS total_assists_made
FROM Stats s
JOIN Players p ON s.player_id = p.player_id
JOIN Teams t ON p.team_id = t.team_id
GROUP BY p.player_id, p.player_name, t.team_name
HAVING total_goals_scored > 0
ORDER BY total_goals_scored DESC;

CREATE OR REPLACE VIEW view_player_leaderboard AS
SELECT 
    ROW_NUMBER() OVER (ORDER BY SUM(s.goals) DESC, SUM(s.assists) DESC, p.player_name ASC) AS ranking,
    p.player_name,
    t.team_name,
    p.position,
    SUM(s.goals) AS goals,
    SUM(s.assists) AS assists,
    SUM(s.goals) + SUM(s.assists) AS goal_contributions
FROM Players p
LEFT JOIN Stats s ON p.player_id = s.player_id
JOIN Teams t ON p.team_id = t.team_id
GROUP BY p.player_id, p.player_name, t.team_name, p.position;

CREATE OR REPLACE VIEW view_points_table AS
SELECT
    t.team_name,
    COUNT(m.match_id) AS matches_played,
    SUM(CASE WHEN m.goals_for > m.goals_against THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN m.goals_for = m.goals_against THEN 1 ELSE 0 END) AS draws,
    SUM(CASE WHEN m.goals_for < m.goals_against THEN 1 ELSE 0 END) AS losses,
    SUM(m.goals_for) AS goals_for,
    SUM(m.goals_against) AS goals_against,
    SUM(m.goals_for) - SUM(m.goals_against) AS goal_difference,
    SUM(CASE 
        WHEN m.goals_for > m.goals_against THEN 3 
        WHEN m.goals_for = m.goals_against THEN 1 
        ELSE 0 
    END) AS points
FROM Teams t
LEFT JOIN (
    SELECT home_team_id AS team_id, match_id, home_team_score AS goals_for, away_team_score AS goals_against FROM Matches
    UNION ALL
    SELECT away_team_id AS team_id, match_id, away_team_score AS goals_for, home_team_score AS goals_against FROM Matches
) m ON t.team_id = m.team_id
GROUP BY t.team_id, t.team_name
ORDER BY points DESC, goal_difference DESC, goals_for DESC;

WITH PlayerAggregates AS (
    SELECT 
        p.player_id,
        p.player_name,
        t.team_name,
        p.position,
        SUM(s.goals) AS total_goals,
        SUM(s.assists) AS total_assists,
        SUM(s.minutes_played) AS total_minutes
    FROM Players p
    LEFT JOIN Stats s ON p.player_id = s.player_id
    LEFT JOIN Teams t ON p.team_id = t.team_id
    GROUP BY p.player_id, p.player_name, t.team_name, p.position
),
TournamentMetrics AS (
    SELECT 
        AVG(total_goals) AS avg_goals,
        AVG(total_assists) AS avg_assists
    FROM PlayerAggregates
)
SELECT 
    pa.player_name,
    pa.team_name,
    pa.position,
    pa.total_goals,
    ROUND(tm.avg_goals, 2) AS tournament_avg_goals,
    pa.total_assists,
    ROUND(tm.avg_assists, 2) AS tournament_avg_assists,
    CASE 
        WHEN pa.total_goals > tm.avg_goals AND pa.total_assists > tm.avg_assists THEN 'Excellent'
        WHEN pa.total_goals > tm.avg_goals THEN 'High Scorer'
        WHEN pa.total_assists > tm.avg_assists THEN 'Playmaker'
        ELSE 'Regular'
    END AS performance_tier
FROM PlayerAggregates pa
CROSS JOIN TournamentMetrics tm
ORDER BY pa.total_goals DESC, pa.total_assists DESC;

CREATE OR REPLACE VIEW view_team_performance_report AS
SELECT
    t.team_name,
    t.coach,
    t.home_ground,
    pt.matches_played,
    pt.wins,
    pt.draws,
    pt.losses,
    pt.points,
    ROUND((pt.wins / NULLIF(pt.matches_played, 0)) * 100, 1) AS win_rate_percentage,
    pt.goals_for AS goals_scored,
    pt.goals_against AS goals_conceded,
    pt.goal_difference,
    COALESCE(cs.clean_sheets, 0) AS clean_sheets
FROM Teams t
JOIN view_points_table pt ON t.team_name = pt.team_name
LEFT JOIN (
    SELECT team_id, COUNT(*) AS clean_sheets
    FROM (
        SELECT home_team_id AS team_id FROM Matches WHERE away_team_score = 0
        UNION ALL
        SELECT away_team_id AS team_id FROM Matches WHERE home_team_score = 0
    ) sub
    GROUP BY team_id
) cs ON t.team_id = cs.team_id;

SELECT * FROM view_points_table;
SELECT * FROM view_player_leaderboard;
SELECT * FROM view_team_performance_report;

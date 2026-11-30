
-- =========================================
-- 1. CREATE DATABASE
-- =========================================

DROP DATABASE IF EXISTS Video_Assisment;

CREATE DATABASE Video_Assisment;

USE Video_Assisment;

DESCRIBE student_assessment_scores;
SELECT * FROM student_assessment_scores LIMIT 1;



-- =========================================
-- 2. STUDENT INFORMATION TABLE
-- =========================================

CREATE TABLE student_info (
    student_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    student_name VARCHAR(100) NOT NULL,
    topic VARCHAR(100),
    evaluate_mentor VARCHAR(100),
    assessment_date DATETIME
);


-- =========================================
-- 3. ASSESSMENT RUBRIC TABLE
-- =========================================

CREATE TABLE assessment_rubric (
    rubric_id BIGINT PRIMARY KEY AUTO_INCREMENT,

    student_id BIGINT NOT NULL,

    depth_of_understanding BIGINT NOT NULL,
    practical_demonstration BIGINT NOT NULL,
    problem_solving_ability BIGINT NOT NULL,
    content_composition BIGINT NOT NULL,
    storytelling_ability BIGINT NOT NULL,
    communication_skills BIGINT NOT NULL,
    presentation_and_confidence BIGINT NOT NULL,
    visual_and_video_quality BIGINT NOT NULL,
    ai_literacy_and_independent_thinking BIGINT NOT NULL,
    professionalism_and_audience_engagement BIGINT NOT NULL,

    max_marks BIGINT DEFAULT 100,

    FOREIGN KEY (student_id)REFERENCES student_info(student_id),

    CHECK (depth_of_understanding BETWEEN 0 AND 10),
    CHECK (practical_demonstration BETWEEN 0 AND 10),
    CHECK (problem_solving_ability BETWEEN 0 AND 10),
    CHECK (content_composition BETWEEN 0 AND 10),
    CHECK (storytelling_ability BETWEEN 0 AND 10),
    CHECK (communication_skills BETWEEN 0 AND 10),
    CHECK (presentation_and_confidence BETWEEN 0 AND 10),
    CHECK (visual_and_video_quality BETWEEN 0 AND 10),
    CHECK (ai_literacy_and_independent_thinking BETWEEN 0 AND 10),
    CHECK (professionalism_and_audience_engagement BETWEEN 0 AND 10)
);


-- =========================================
-- 4. STUDENT ASSESSMENT SCORES TABLE
-- =========================================

CREATE TABLE student_assessment_scores (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,

    student_id BIGINT NOT NULL,
    rubric_id BIGINT NOT NULL,

    score BIGINT NOT NULL,
    max_marks BIGINT DEFAULT 100,

    FOREIGN KEY (student_id)
    REFERENCES student_info(student_id),

    FOREIGN KEY (rubric_id)
    REFERENCES assessment_rubric(rubric_id),

    UNIQUE (rubric_id)
);


-- =========================================
-- 5. ASSESSMENT RESULTS TABLE
-- =========================================

CREATE TABLE assessment_results (
    result_id BIGINT PRIMARY KEY AUTO_INCREMENT,

    student_id BIGINT NOT NULL UNIQUE,

    total_score BIGINT DEFAULT 0,

    result_title VARCHAR(100),

    mentor_feedback TEXT,

    FOREIGN KEY (student_id)
    REFERENCES student_info(student_id)
);


ALTER TABLE student_assessment_scores
ADD COLUMN depth_of_understanding BIGINT NOT NULL DEFAULT 0,
ADD COLUMN practical_demonstration BIGINT NOT NULL DEFAULT 0,
ADD COLUMN problem_solving_ability BIGINT NOT NULL DEFAULT 0,
ADD COLUMN content_composition BIGINT NOT NULL DEFAULT 0,
ADD COLUMN storytelling_ability BIGINT NOT NULL DEFAULT 0,
ADD COLUMN communication_skills BIGINT NOT NULL DEFAULT 0,
ADD COLUMN presentation_and_confidence BIGINT NOT NULL DEFAULT 0,
ADD COLUMN visual_and_video_quality BIGINT NOT NULL DEFAULT 0,
ADD COLUMN ai_literacy_and_independent_thinking BIGINT NOT NULL DEFAULT 0,
ADD COLUMN professionalism_and_audience_engagement BIGINT NOT NULL DEFAULT 0;


-- =========================================
-- 6. INSERT STUDENT INFORMATION
-- =========================================

INSERT INTO student_info
(student_name, topic, evaluate_mentor, assessment_date)
VALUES
('Rahul Patil', 'Python Modules', 'Amit Sir', '2026-10-30 10:00:00'),
('Sneha Joshi', 'FastAPI', 'Neha Maam', '2026-10-30 11:00:00'),
('Akash Shinde', 'React JS', 'Amit Sir', '2026-10-30 12:00:00');


-- =========================================
-- 7. STORED PROCEDURE
-- AUTOMATICALLY CALCULATE TOTAL MARKS
-- =========================================

DELIMITER $$

CREATE PROCEDURE sp_add_assessment(

    IN p_student_id BIGINT,

    IN p_depth BIGINT,
    IN p_practical BIGINT,
    IN p_problem_solving BIGINT,
    IN p_content BIGINT,
    IN p_storytelling BIGINT,
    IN p_communication BIGINT,
    IN p_presentation BIGINT,
    IN p_visual BIGINT,
    IN p_ai_literacy BIGINT,
    IN p_professionalism BIGINT,

    IN p_feedback TEXT

)
BEGIN

    DECLARE v_rubric_id BIGINT;
    DECLARE v_total BIGINT;
    DECLARE v_title VARCHAR(100);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Validate category marks

    IF p_depth NOT BETWEEN 0 AND 10
       OR p_practical NOT BETWEEN 0 AND 10
       OR p_problem_solving NOT BETWEEN 0 AND 10
       OR p_content NOT BETWEEN 0 AND 10
       OR p_storytelling NOT BETWEEN 0 AND 10
       OR p_communication NOT BETWEEN 0 AND 10
       OR p_presentation NOT BETWEEN 0 AND 10
       OR p_visual NOT BETWEEN 0 AND 10
       OR p_ai_literacy NOT BETWEEN 0 AND 10
       OR p_professionalism NOT BETWEEN 0 AND 10
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Each category must have marks between 0 and 10';
    END IF;

    START TRANSACTION;

    -- Calculate total marks automatically

    SET v_total =
        p_depth +
        p_practical +
        p_problem_solving +
        p_content +
        p_storytelling +
        p_communication +
        p_presentation +
        p_visual +
        p_ai_literacy +
        p_professionalism;

    -- Generate result title

    SET v_title =
        CASE
            WHEN v_total >= 80 THEN 'Workplace-ready potential'
            WHEN v_total >= 60 THEN 'Developing skills'
            ELSE 'Needs improvement'
        END;

    -- Insert rubric details

    INSERT INTO assessment_rubric
    (
        student_id,
        depth_of_understanding,
        practical_demonstration,
        problem_solving_ability,
        content_composition,
        storytelling_ability,
        communication_skills,
        presentation_and_confidence,
        visual_and_video_quality,
        ai_literacy_and_independent_thinking,
        professionalism_and_audience_engagement,
        max_marks
    )
    VALUES
    (
        p_student_id,
        p_depth,
        p_practical,
        p_problem_solving,
        p_content,
        p_storytelling,
        p_communication,
        p_presentation,
        p_visual,
        p_ai_literacy,
        p_professionalism,
        100
    );

    -- Get newly generated rubric ID

    SET v_rubric_id = LAST_INSERT_ID();

    -- Insert automatically calculated score

    INSERT INTO student_assessment_scores
    (
        student_id,
        rubric_id,
        score,
        max_marks
    )
    VALUES
    (
        p_student_id,
        v_rubric_id,
        v_total,
        100
    );

    -- Insert or update final assessment result

    INSERT INTO assessment_results
    (
        student_id,
        total_score,
        result_title,
        mentor_feedback
    )
    VALUES
    (
        p_student_id,
        v_total,
        v_title,
        p_feedback
    )
    ON DUPLICATE KEY UPDATE

        total_score = v_total,
        result_title = v_title,
        mentor_feedback = p_feedback;

    COMMIT;

END $$

DELIMITER ;


-- =========================================
-- 8. INSERT ASSESSMENTS USING PROCEDURE
-- =========================================

CALL sp_add_assessment(
    1,
    9, 8, 8, 9, 8, 9, 8, 9, 8, 9,
    'Good practical knowledge. Improve problem-solving skills.'
);

CALL sp_add_assessment(
    2,
    8, 9, 8, 8, 7, 8, 9, 8, 9, 8,
    'Good explanation and practical demonstration.'
);

CALL sp_add_assessment(
    3,
    7, 8, 9, 8, 8, 7, 8, 9, 8, 8,
    'Good performance. Improve communication skills.'
);


-- =========================================
-- 9. STORED PROCEDURE TO VIEW RESULTS
-- =========================================

DELIMITER $$

CREATE PROCEDURE sp_view_assessments()
BEGIN

    SELECT
        si.student_id,
        si.student_name,
        si.topic,
        si.evaluate_mentor,
        si.assessment_date,

        ar.depth_of_understanding,
        ar.practical_demonstration,
        ar.problem_solving_ability,
        ar.content_composition,
        ar.storytelling_ability,
        ar.communication_skills,
        ar.presentation_and_confidence,
        ar.visual_and_video_quality,
        ar.ai_literacy_and_independent_thinking,
        ar.professionalism_and_audience_engagement,

        sas.score AS total_score,
        sas.max_marks,

        ROUND((sas.score / sas.max_marks) * 100, 2) AS percentage,

        res.result_title,
        res.mentor_feedback

    FROM student_info si

    JOIN assessment_rubric ar
        ON si.student_id = ar.student_id

    JOIN student_assessment_scores sas
        ON ar.rubric_id = sas.rubric_id

    JOIN assessment_results res
        ON si.student_id = res.student_id

    ORDER BY si.student_id;

END $$

DELIMITER ;


-- =========================================
-- 10. DISPLAY ALL DATABASE RECORDS
-- =========================================

SELECT * FROM student_info;

SELECT * FROM assessment_rubric;

SELECT * FROM student_assessment_scores;

SELECT * FROM assessment_results;


-- =========================================
-- 11. CALL RESULT PROCEDURE
-- =========================================

CALL sp_view_assessments();


-- =========================================
-- 12. CHECK STORED PROCEDURES
-- =========================================

SHOW PROCEDURE STATUS
WHERE Db = 'Video_Assisment';

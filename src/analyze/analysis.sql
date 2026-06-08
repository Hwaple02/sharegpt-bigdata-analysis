USE sharegpt;

-- Q1
SELECT speaker, COUNT(*) AS cnt
FROM messages
GROUP BY speaker;

-- Q2
SELECT question_type, COUNT(*) AS cnt
FROM messages
WHERE speaker = 'human'
GROUP BY question_type
ORDER BY cnt DESC;

-- Q3
SELECT question_type,
       AVG(text_length) AS avg_text_length,
       AVG(word_count) AS avg_word_count
FROM messages
WHERE speaker = 'gpt'
GROUP BY question_type
ORDER BY avg_text_length DESC;

-- Q4
SELECT turn_count, COUNT(*) AS conversation_count
FROM (
    SELECT conversation_id, COUNT(*) AS turn_count
    FROM messages
    GROUP BY conversation_id
) t
GROUP BY turn_count
ORDER BY turn_count;

-- Q5
WITH human_msg AS (
    SELECT
        conversation_id,
        turn_index,
        text_length AS human_text_length,
        word_count AS human_word_count,
        question_type
    FROM messages
    WHERE speaker = 'human'
),
gpt_msg AS (
    SELECT
        conversation_id,
        turn_index,
        text_length AS gpt_text_length,
        word_count AS gpt_word_count
    FROM messages
    WHERE speaker = 'gpt'
)

SELECT
    h.question_type,
    COUNT(*) AS pair_count,
    AVG(h.human_text_length) AS avg_question_length,
    AVG(g.gpt_text_length) AS avg_response_length,
    AVG(g.gpt_text_length / h.human_text_length) AS avg_response_question_ratio,
    AVG(h.human_word_count) AS avg_question_words,
    AVG(g.gpt_word_count) AS avg_response_words
FROM human_msg h
JOIN gpt_msg g
ON h.conversation_id = g.conversation_id
AND g.turn_index = h.turn_index + 1
WHERE h.human_text_length > 0
GROUP BY h.question_type
ORDER BY avg_response_length DESC;

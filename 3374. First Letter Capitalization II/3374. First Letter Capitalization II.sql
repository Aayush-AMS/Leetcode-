1-- # Write your MySQL query statement below
2WITH RECURSIVE conversion AS (
3    SELECT
4        content_id,
5        content_text,
6        0 AS pos,
7        CAST('' AS CHAR(10000)) AS converted_text,
8        0 AS word_mode
9    FROM user_content
10
11    UNION ALL
12
13    SELECT
14        content_id,
15        content_text,
16        pos + 1,
17
18        CONCAT(
19            converted_text,
20            CASE
21                WHEN NOT REGEXP_LIKE(
22                    SUBSTRING(content_text, pos + 1, 1),
23                    '^[A-Za-z]$',
24                    'c'
25                )
26                THEN SUBSTRING(content_text, pos + 1, 1)
27
28                WHEN pos = 0
29                     OR SUBSTRING(content_text, pos, 1) = ' '
30                THEN UPPER(SUBSTRING(content_text, pos + 1, 1))
31
32                WHEN word_mode = 0
33                THEN SUBSTRING(content_text, pos + 1, 1)
34
35                WHEN word_mode = 2
36                     AND SUBSTRING(content_text, pos, 1) = '-'
37                THEN UPPER(SUBSTRING(content_text, pos + 1, 1))
38
39                ELSE LOWER(SUBSTRING(content_text, pos + 1, 1))
40            END
41        ),
42
43        CASE
44            WHEN SUBSTRING(content_text, pos + 1, 1) = ' '
45            THEN 0
46
47            WHEN pos = 0 OR SUBSTRING(content_text, pos, 1) = ' '
48            THEN
49                CASE
50                    WHEN NOT REGEXP_LIKE(
51                        SUBSTRING(content_text, pos + 1, 1),
52                        '^[A-Za-z]$',
53                        'c'
54                    )
55                    THEN 0
56
57                    WHEN REGEXP_LIKE(
58                        SUBSTRING_INDEX(
59                            SUBSTRING(content_text, pos + 1),
60                            ' ',
61                            1
62                        ),
63                        '^[A-Za-z]+(-[A-Za-z]+)+$',
64                        'c'
65                    )
66                    THEN 2
67
68                    ELSE 1
69                END
70
71            ELSE word_mode
72        END
73    FROM conversion
74    WHERE pos < CHAR_LENGTH(content_text)
75)
76
77SELECT
78    content_id,
79    content_text AS original_text,
80    converted_text
81FROM conversion
82WHERE pos = CHAR_LENGTH(content_text)
83ORDER BY content_id;
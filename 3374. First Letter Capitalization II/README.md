<h2><a href="https://leetcode.com/problems/first-letter-capitalization-ii">3374. First Letter Capitalization II</a></h2>

<p>Table: <code>user_content</code></p>

<pre>+--------------+---------+
| Column Name  | Type    |
+--------------+---------+
| content_id   | int     |
| content_text | varchar |
+--------------+---------+
content_id is the unique key for this table.
Each row contains a unique ID and the corresponding text content.
</pre>

<p>A <strong>word</strong> is a maximal non-empty sequence of characters that does not contain a space.</p>

<p>Write a solution to transform the text in the <code>content_text</code> column by applying the following rules to each word:</p>

<ul>
	<li>If the word starts with a character that is <strong>not</strong> an English letter, leave the entire word <strong>unchanged</strong>.</li>
	<li>Otherwise, if the word consists of two or more non-empty parts of English letters connected by hyphens <code>-</code>, convert the <strong>first letter of each part</strong> to uppercase and the <strong>remaining letters of each part</strong> to lowercase. For example, <code>top-rated</code> becomes <code>Top-Rated</code> and <code>FR-ONT-end</code> becomes <code>Fr-Ont-End</code>.</li>
	<li>Otherwise, convert the <strong>first letter</strong> of the word to uppercase and all <strong>remaining English letters</strong> to lowercase. Any special characters remain unchanged.</li>
</ul>

<p>All other <strong>formatting</strong> and <strong>spacing</strong> must remain <strong>unchanged</strong>.</p>

<p>Return <em>the result table that includes both the original <code>content_text</code> and the modified text following the above rules</em>.</p>

<p>The result format is in the following example.</p>

<p>&nbsp;</p>
<p><strong class="example">Example:</strong></p>

<div class="example-block">
<p><strong>Input:</strong></p>

<p>user_content table:</p>

<pre class="example-io">+------------+---------------------------------+
| content_id | content_text                    |
+------------+---------------------------------+
| 1          | hello world of SQL              |
| 2          | the QUICK-brown fox             |
| 3          | modern-day DATA science         |
| 4          | web-based FRONT-end development |
+------------+---------------------------------+
</pre>

<p><strong>Output:</strong></p>

<pre class="example-io">+------------+---------------------------------+---------------------------------+
| content_id | original_text                   | converted_text                  |
+------------+---------------------------------+---------------------------------+
| 1          | hello world of SQL              | Hello World Of Sql              |
| 2          | the QUICK-brown fox             | The Quick-Brown Fox             |
| 3          | modern-day DATA science         | Modern-Day Data Science         |
| 4          | web-based FRONT-end development | Web-Based Front-End Development |
+------------+---------------------------------+---------------------------------+
</pre>

<p><strong>Explanation:</strong></p>

<ul>
	<li>For content_id = 1:
	<ul>
		<li>Each word's first letter is capitalized: "Hello World Of Sql".</li>
	</ul>
	</li>
	<li>For content_id = 2:
	<ul>
		<li>The hyphenated word "QUICK-brown" becomes "Quick-Brown".</li>
		<li>Other words follow the normal capitalization rules.</li>
	</ul>
	</li>
	<li>For content_id = 3:
	<ul>
		<li>The hyphenated word "modern-day" becomes "Modern-Day".</li>
		<li>"DATA" is converted to "Data".</li>
	</ul>
	</li>
	<li>For content_id = 4:
	<ul>
		<li>"web-based" becomes "Web-Based".</li>
		<li>"FRONT-end" becomes "Front-End".</li>
	</ul>
	</li>
</ul>
</div>

<p>&nbsp;</p>
<p><strong>Constraints:</strong></p>

<ul>
	<li><code>content_text</code> contains only English letters, spaces, and the characters <code>\</code>, <code>@</code>, <code>-</code>, <code>/</code>, <code>^</code>, and <code>,</code>.</li>
</ul>


---

# 🛍️ First-Letter-Capitalization-II | Explained

## Approach 1: State Machine Character Traversal with Recursive CTE

### Intuition
Think of this approach like a magnifying glass moving one character at a time across a sentence with a smart label maker. Whenever the magnifying glass lands on the start of a new word, it quickly peeks ahead at the full word to set its "casing mode":
- If the word is a pure hyphenated compound (like `step-by-step`), it switches to **hyphen mode**, capitalizing the first letter and any letter immediately following a hyphen.
- If it is a normal alphabetic word, it switches to **standard mode**, capitalizing only the first letter and converting the rest to lowercase.
- If it contains symbols or numbers, it switches to **neutral mode**, leaving characters as they are.

By remembering this state (`word_mode`) as it moves forward character by character, the query rebuilds the string cleanly without needing complex multi-step string splitting.

### Algorithm Visualized
```mermaid
graph TD
    A["Initialize CTE at position zero"] --> B["Inspect next character"]
    B --> C["Detect word mode at start"]
    C --> D["Apply casing rule to letter"]
    D --> E["Append character to result"]
    E --> F["Repeat until end of text"]
    F --> G["Select finished strings"]
```

### Approach
1. **Anchor Step**: Seed the recursive CTE with each row from `user_content` at position `pos = 0`, an empty result string `converted_text`, and an initial state `word_mode = 0`.
2. **Word Classification (Lookahead)**:
   - At index `pos = 0` or right after a space (`SUBSTRING(content_text, pos, 1) = ' '`), inspect the next word token using `SUBSTRING_INDEX(..., ' ', 1)`.
   - If the token matches pure hyphenated words (`^[A-Za-z]+(-[A-Za-z]+)+$`), assign `word_mode = 2`.
   - If it begins with a standard letter, assign `word_mode = 1`.
   - Otherwise, set `word_mode = 0`.
3. **Casing Logic**:
   - Non-letters remain untouched.
   - The first letter of a word is converted to uppercase.
   - For `word_mode = 2`, any letter immediately preceded by a hyphen (`-`) is also uppercased.
   - All other letters in active words are transformed to lowercase.
4. **Termination & Selection**:
   - Recurse until `pos` equals `CHAR_LENGTH(content_text)`.
   - Filter for rows where `pos = CHAR_LENGTH(content_text)` to yield the final capitalized text.

### Detailed Code Analysis

**CTE Initialization (Lines 2–10)**  
The anchor member pulls each `content_id` and `content_text` from `user_content`. It explicitly defines starting tracking variables: `pos = 0`, `word_mode = 0`, and casts an empty string `converted_text` to `CHAR(10000)` to reserve sufficient buffer space across recursive unions and avoid truncation.

**Word Mode State Detection (Lines 43–72)**  
Within the recursive step, the second `CASE` statement controls the state machine. When starting a new word (either `pos = 0` or the previous character was a space), `SUBSTRING_INDEX` slices out the current word up to the next space. Using `REGEXP_LIKE` with case-sensitivity (`'c'`), it assigns `word_mode = 2` if the token matches `^[A-Za-z]+(-[A-Za-z]+)+$`, `word_mode = 1` for regular alphabetic words, or `0` for non-standard tokens. Spaces reset the mode back to `0`.

**Character Transformation & Concatenation (Lines 18–41)**  
The first `CASE` statement applies casing transformations to the current character `SUBSTRING(content_text, pos + 1, 1)`. Non-alphabetic characters are appended as-is. If the character is at the start of a word, `UPPER()` is applied. In `word_mode = 2`, letters immediately following a hyphen (`SUBSTRING(content_text, pos, 1) = '-'`) are also uppercased. All remaining letters in active words are routed through `LOWER()`.

**Recursion Unwinding and Final Filter (Lines 73–83)**  
The recursive step continues as long as `pos < CHAR_LENGTH(content_text)`. Once every character has been processed, the outer query isolates records where `pos = CHAR_LENGTH(content_text)`, alias-matching the columns to `original_text` and `converted_text`, ordered by `content_id`.

### Code
```sql
WITH RECURSIVE conversion AS (
    SELECT
        content_id,
        content_text,
        0 AS pos,
        CAST('' AS CHAR(10000)) AS converted_text,
        0 AS word_mode
    FROM user_content

    UNION ALL

    SELECT
        content_id,
        content_text,
        pos + 1,

        CONCAT(
            converted_text,
            CASE
                WHEN NOT REGEXP_LIKE(
                    SUBSTRING(content_text, pos + 1, 1),
                    '^[A-Za-z]$',
                    'c'
                )
                THEN SUBSTRING(content_text, pos + 1, 1)

                WHEN pos = 0
                     OR SUBSTRING(content_text, pos, 1) = ' '
                THEN UPPER(SUBSTRING(content_text, pos + 1, 1))

                WHEN word_mode = 0
                THEN SUBSTRING(content_text, pos + 1, 1)

                WHEN word_mode = 2
                     AND SUBSTRING(content_text, pos, 1) = '-'
                THEN UPPER(SUBSTRING(content_text, pos + 1, 1))

                ELSE LOWER(SUBSTRING(content_text, pos + 1, 1))
            END
        ),

        CASE
            WHEN SUBSTRING(content_text, pos + 1, 1) = ' '
            THEN 0

            WHEN pos = 0 OR SUBSTRING(content_text, pos, 1) = ' '
            THEN
                CASE
                    WHEN NOT REGEXP_LIKE(
                        SUBSTRING(content_text, pos + 1, 1),
                        '^[A-Za-z]$',
                        'c'
                    )
                    THEN 0

                    WHEN REGEXP_LIKE(
                        SUBSTRING_INDEX(
                            SUBSTRING(content_text, pos + 1),
                            ' ',
                            1
                        ),
                        '^[A-Za-z]+(-[A-Za-z]+)+$',
                        'c'
                    )
                    THEN 2

                    ELSE 1
                END

            ELSE word_mode
        END
    FROM conversion
    WHERE pos < CHAR_LENGTH(content_text)
)

SELECT
    content_id,
    content_text AS original_text,
    converted_text
FROM conversion
WHERE pos = CHAR_LENGTH(content_text)
ORDER BY content_id;
```

### Complexity
- **Time Complexity:** $\mathcal{O}(R \cdot L^2)$ in the worst case, where $R$ is the number of rows and $L$ is the maximum string length. The query iterates $L$ times per row. In word-boundary iterations, `SUBSTRING_INDEX` and regex lookaheads scan the remaining substring ($\mathcal{O}(L)$ work).
- **Space Complexity:** $\mathcal{O}(R \cdot L)$ auxiliary storage to retain the recursive intermediate table rows in MySQL temp storage before the outer query filters by `pos = CHAR_LENGTH(content_text)`.

---

## 🕵️‍♂️ Follow-up Questions

### 1. What happens if a string exceeds 1,000 characters in MySQL?
By default, MySQL limits recursive CTE depth via the `cte_max_recursion_depth` system variable (defaulting to 1,000). If `CHAR_LENGTH(content_text)` exceeds 1,000, this query will throw an error (`Statement terminated, max recursion level exceeded`). In production, you would need to adjust this via `SET SESSION cte_max_recursion_depth = 10000;`.

### 2. Can this be optimized to avoid character-by-character recursion?
Yes. Splitting the string into rows of words (by delimiter spaces or hyphens) using a numbers/tally table, transforming whole word tokens in set-based operations (`CONCAT(UPPER(LEFT(w, 1)), LOWER(SUBSTRING(w, 2)))`), and then aggregating back using `GROUP_CONCAT()` is generally significantly faster than 1-char-at-a-time CTE recursion.
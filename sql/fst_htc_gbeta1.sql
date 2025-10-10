-- Tests for htc_gbeta1 (JSONB version): each test should raise an error according to the comment

-- 1. Expected: ERROR: ValueError: '_j' must be a positive integer and not NULL!
SELECT htc_gbeta1(
    NULL::integer,                         -- Number of strata (must be > 0)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 2. Expected: ERROR: ValueError: '_j' must be a positive integer and not NULL!
SELECT htc_gbeta1(
    0::integer,                            -- Number of strata (must be > 0)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 3. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    NULL::jsonb,                           -- Phase 1 auxiliaries for full sample (must not be NULL)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 4. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    NULL::jsonb,                           -- Inclusion probabilities for full sample (must not be NULL)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 5. Expected: ERROR: ValueError: Parameter '_sigma' must not be NULL!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    NULL::boolean,                         -- Weighted regression flag (must not be NULL)
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 6. Expected: ERROR: ValueError: Parameter '_m' must not be NULL!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    TRUE,                                  -- Weighted regression flag (TRUE requires _m)
    NULL::jsonb                            -- Weight matrix (required when _sigma=TRUE)
);

-- 7. Expected: ERROR: ValueError: '_z1_d_plus' must have length 1 (got 2)!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata (expecting 1)
    '[ [[1.0]], [[2.0]] ]'::jsonb,         -- Phase 1 auxiliaries for full sample (has 2 elements)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 8. Expected: ERROR: ValueError: '_pi_star_d_plus' must have length 1 (got 2)!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata (expecting 1)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0], [2.0] ]'::jsonb,             -- Inclusion probabilities for full sample (has 2 elements)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 9. Expected: ERROR: ValueError: '_pi_star_d_plus' must not contain zeros!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [0.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (contains zero)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 10. Expected: ERROR: ValueError: _z1_d_plus[0] must be 2-dimensional!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [1.0] ]'::jsonb,                    -- Phase 1 auxiliaries for full sample (1D instead of 2D)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 11. Expected: ERROR: ValueError: _pi_star_d_plus[0] must be 1-dimensional!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Inclusion probabilities for full sample (2D instead of 1D)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 12. Expected: ERROR: ValueError: _z1_d_plus[0] must have at least one row!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[]] ]'::jsonb,                     -- Phase 1 auxiliaries for full sample (empty matrix)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 13. Expected: ERROR: ValueError: Length of _pi_star_d_plus[0] must match number of columns of _z1_d_plus[0]!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[1.0, 2.0]] ]'::jsonb,             -- Phase 1 auxiliaries for full sample (1×2 matrix)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (length 1, but matrix has 2 columns)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 14. Expected: ERROR: ValueError: htc_total2p: '_m' must have length 1 (got 2)!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata (expecting 1)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    TRUE,                                  -- Weighted regression flag (requires _m)
    '[ [[1.0]], [[2.0]] ]'::jsonb          -- Weight matrix (has 2 elements instead of 1)
);

-- 15. Expected: ERROR: ValueError: '_m' must not contain zeros!
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for full sample (j × n2_d_plus)
    TRUE,                                  -- Weighted regression flag (requires _m)
    '[ [[1.0], [0.0]] ]'::jsonb            -- Weight matrix (contains zero)
);

-- 16. Expected: SUCCESS: Valid input for unweighted regression
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[1.0, 2.0], [3.0, 4.0]] ]'::jsonb, -- Phase 1 auxiliaries for full sample (2×2 matrix)
    '[ [0.5, 0.8] ]'::jsonb,               -- Inclusion probabilities for full sample (length 2)
    FALSE,                                 -- Weighted regression flag
    NULL                                   -- Weight matrix (not needed when _sigma=FALSE)
);

-- 17. Expected: SUCCESS: Valid input for weighted regression
SELECT htc_gbeta1(
    1::integer,                            -- Number of strata
    '[ [[1.0, 2.0], [3.0, 4.0]] ]'::jsonb, -- Phase 1 auxiliaries for full sample (2×2 matrix)
    '[ [0.5, 0.8] ]'::jsonb,               -- Inclusion probabilities for full sample (length 2)
    TRUE,                                  -- Weighted regression flag (requires _m)
    '[ [[4.0, 5.0], [2.0, 3.0]] ]'::jsonb  -- Weight matrix (2×2 matrix matching z1_d_plus)
);
-- Tests for htc_total2p (JSONB version): each test should raise an error according to the comment

-- 1. Expected: ERROR: ValueError: '_j' must be a positive integer and not NULL!
SELECT htc_total2p(
    NULL::integer,                         -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 2. Expected: ERROR: ValueError: '_j' must be a positive integer and not NULL!
SELECT htc_total2p(
    0::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 3. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    NULL,                                  -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 4. Expected: ERROR: ValueError: '_y_d' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [null] ]'::jsonb,                   -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 6. Expected: ERROR: ValueError: htc_total2p: _y_d[0] must be 1-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ 1.0 ]'::jsonb,                      -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 7. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    NULL::jsonb,                           -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 8. Expected: ERROR: ValueError: htc_total2p: '_y_d_plus' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [null] ]'::jsonb,                   -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 9. Expected: ERROR: ValueError: htc_total2p: _y_d[0] must be 1-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ 1.0 ]'::jsonb,                      -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 10. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    NULL::jsonb,                           -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 11. Expected: ERROR: ValueError: htc_total2p: '_z1_d_s1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [ [null] ] ]'::jsonb,               -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 12. ERROR: ValueError: htc_total2p: _z1_d_s1[0] must be 2-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ 1.0 ]'::jsonb,                      -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 13. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    NULL::jsonb,                           -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 14. Expected: ERROR: ValueError: htc_total2p: '_z1_d_s1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [ [null] ] ]'::jsonb,               -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 15. Expected: ERROR: ValueError: htc_total2p: _z1_d_s2[0] must be 2-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ 1.0 ]'::jsonb,                      -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 16. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    NULL::jsonb,                           -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 17. Expected: ERROR: ValueError: htc_total2p: '_z1_d_plus' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [ [null] ] ]'::jsonb,               -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 18. Expected: ERROR: ValueError: htc_total2p: _z1_d_plus[0] must be 2-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ 1.0 ]'::jsonb,                      -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 19. _pi1_d
-- Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    NULL,                                  -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 20. Expected: ERROR: ValueError: htc_total2p: '_pi1_d' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [null] ]'::jsonb,                   -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 21. Expected: ERROR: ValueError: htc_total2p: '_pi1_d' must not contain zeros!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [0.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 22. Expected: ERROR: ValueError: htc_total2p: _pi1_d[0] must be 1-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ 1.0 ]'::jsonb,                      -- Phase 1 inclusion probabilities for s2 units (j × n2_d) -- not 2D!
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 23. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    NULL::jsonb,                           -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 24. Expected: ERROR: ValueError: htc_total2p: '_pi1_d_s1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [null] ]'::jsonb,                   -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 25. Expected: ERROR: ValueError: htc_total2p: '_pi1_d_s1' must not contain zeros!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [0.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 26. Expected: ERROR: ValueError: htc_total2p: _pi1_d_s1[0] must be 1-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ 1.0 ]'::jsonb,                      -- Phase 1 inclusion probabilities for s1 units (j × n1_d) -- not 2D!
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 27. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    NULL::jsonb,                           -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

--28.  Expected: ERROR: ValueError: htc_total2p: '_pi_star_d' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [null] ]'::jsonb,                   -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 29. Expected: ERROR: ValueError: htc_total2p: '_pi_star_d' must not contain zeros!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [0.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 30. Expected: ERROR: ValueError: htc_total2p: _pi_star_d[0] must be 1-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ 1.0 ]'::jsonb,                      -- Phase 2 inclusion probabilities (j × n2_d) -- not 2D!
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 31. ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    NULL::jsonb,                           -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 32. Expected: ERROR: ValueError: htc_total2p: '_pi_star_d_plus' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [null] ]'::jsonb,                   -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 33. Expected: ERROR: ValueError: htc_total2p: '_pi_star_d_plus' must not contain zeros!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [0.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 34. Expected: ERROR: ValueError: htc_total2p: _pi_star_d_plus[0] must be 1-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ 1.0 ]'::jsonb,                      -- Inclusion probabilities for Y+ sample (j × n2_d_plus) -- not 2D!
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);


-- 35. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    NULL::jsonb,                           -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 36. Expected: ERROR: ValueError: htc_total2p: '_pi2_given1_d_plus' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [null] ]'::jsonb,                   -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

--37. Expected: ERROR: ValueError: htc_total2p: '_pi2_given1_d_plus' must not contain zeros!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [0.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 38. Expected: ERROR: ValueError: htc_total2p: _pi2_given1_d_plus[0] must be 1-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ 1.0 ]'::jsonb,                      -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus) -- not 2D!
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 39. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    NULL::jsonb,                           -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 40. Expected: ERROR: ValueError: htc_total2p: '_n1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [null] ]'::jsonb,                   -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);


-- 41. Expected: ERROR: ValueError: htc_total2p: '_n1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ null ]'::jsonb,                     -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 42. Expected: ERROR: ValueError: htc_total2p: '_n1' must not contain zeros!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [0] ]'::jsonb,                      -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 43. Expected: ERROR: ValueError: htc_total2p: '_n1' must be shape (_j, 1)!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[1]'::jsonb,                          -- Phase 1 sample sizes (j × 1), no zeros allowed (not 2D!)
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                   -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 44. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    NULL::jsonb,                           -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 45. Expected: ERROR: ValueError: htc_total2p: '_n1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[null]]'::jsonb,                     -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 46. Expected: ERROR: ValueError: htc_total2p: '_n1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[null]'::jsonb,                     -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);_n2

-- 47. Expected: ERROR: ValueError: htc_total2p: '_n2' must not contain zeros!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[0]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 48. Expected:  ERROR: ValueError: htc_total2p: '_n2' must be shape (_j, 1)!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[1]'::jsonb,                          -- Phase 2 sample sizes (j × 1), no zeros allowed (not 2D!)
    '[ [[1.0]] ]'::jsonb                     -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 49. Expected: ERROR: TypeError: the JSON object must be str, bytes or bytearray, not NoneType
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    NULL::jsonb                            -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 50. Expected: ERROR: ValueError: htc_total2p: '_gbeta1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[null]'::jsonb                      -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 51. Expected: ERROR: ValueError: htc_total2p: '_gbeta1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[null]]'::jsonb                      -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 52. Expected: ERROR: ValueError: htc_total2p: '_gbeta1' must not contain NULL (NaN) values!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[null]]]'::jsonb                      -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 53. Expected: ERROR: ValueError: htc_total2p: _gbeta1[0] must be 2-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[1.0]]'::jsonb                       -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension (not 2D!)
);

-- 54. Expected: ERROR: ValueError: htc_total2p: _gbeta1[0] must be 2-dimensional (shape: (())), got ndim=0!
SELECT htc_total2p(
    1::integer,                            -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                  -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                    -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                    -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                    -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                        -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                        -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[1.0]'::jsonb                         -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension (not 2D!)
);

-- --- Cross-dimension checks between parameters (JSONB version) ---

-- 55. Expected: ERROR: ValueError: htc_total2p: _pi1_d[0].shape[0] must have same length as n2[0,0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0,2.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 56. Expected: ERROR: ValueError: htc_total2p: _pi1_d[0].shape[0] must have same length as _y_d[0].shape[0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0,2.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[2]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 57. Expected: ERROR: ValueError: htc_total2p: _pi1_d[0].shape[0] must have same length as z1_d_s2[0].shape[1]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0, 2.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0,2.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[2]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 58. Expected: ERROR: ValueError: htc_total2p: _pi1_d[0].shape[0] must have same length as _pi_star_d[0].shape[0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0, 2.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0, 1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0,2.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[2]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 59. Expected: ERROR: ValueError: htc_total2p: _pi1_d_s1[0].shape[0] must have same length as n1[0,0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0, 2.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0, 1.0]] ]'::jsonb,                     -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0, 1.0] ]'::jsonb,                       -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0,1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[2]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 60. Expected: ERROR: ValueError: htc_total2p: _pi1_d_s1[0].shape[0] must have same length as _z1_d_s1[0].shape[1]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0, 1.0]] ]'::jsonb,                     -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0, 1.0] ]'::jsonb,                       -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[2]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);


-- 61. Expected: ERROR: ValueError: htc_total2p: _pi_star_d_plus[0].shape[0] must have same length as _y_d_plus[0].shape[0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0, 1.0] ]'::jsonb,                       -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[1]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 62. Expected: ERROR: ValueError: htc_total2p: _pi_star_d_plus[0].shape[0] must have same length as _z1_d_plus[0].shape[1]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 1.0] ]'::jsonb,                            -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0, 1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0, 1.0]] ]'::jsonb,                     -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0, 1.0] ]'::jsonb,                       -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0, 1.0] ]'::jsonb,                       -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[2]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);


-- 63. Expected: ERROR: ValueError: htc_total2p: _pi_star_d_plus[0].shape[0] must have same length as _pi2_given1_d_plus[0].shape[0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0,1.0]] ]'::jsonb,                      -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0,1.0]] ]'::jsonb,                      -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 64. Expected: ERROR: ValueError: htc_total2p: _pi_star_d_plus[0].shape[0] must have same length as gebeta1[0].shape[1]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0,1.0]] ]'::jsonb,                      -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0,1.0]] ]'::jsonb,                      -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0,1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 65: Expected: ERROR: ValueError: htc_total2p: z1_d_s1[0].shape[0] must have the same length (p1) as z1_d_s2[0].shape[0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0,1.0], [1,0]] ]'::jsonb,                      -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0]] ]'::jsonb,                          -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0,1.0]] ]'::jsonb,                      -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0,1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0, 1.0]]]'::jsonb                             -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 66: Expected: ERROR: ValueError: htc_total2p: z1_d_s1[0].shape[0] must have the same length (p1) as z1_d_plus[0].shape[0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0,1.0], [1,0]] ]'::jsonb,               -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0], [1.0]] ]'::jsonb,                   -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0,1.0]] ]'::jsonb,                      -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0, 1.0]]]'::jsonb                        -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

-- 67. Expected: ERROR: ValueError: htc_total2p: z1_d_s1[0].shape[0] must have the same length (p1) as gbeta1[0].shape[0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0, 1.0], [1,0]] ]'::jsonb,              -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0], [1.0]] ]'::jsonb,                   -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0, 1.0], [1.0,1.0]] ]'::jsonb,          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0, 1.0]]]'::jsonb                        -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);


-- 68. Expected: ERROR: ValueError: htc_total2p: _n1[0,0] must not be less than _n2[0,0]!
SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0, 1.0, 1.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0, 1.0], [1,0]] ]'::jsonb,              -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0, 1.0, 1.0], [1.0, 1.0, 1.0]] ]'::jsonb,                   -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0, 1.0], [1.0,1.0]] ]'::jsonb,          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0, 1.0, 1.0]]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0, 1.0, 1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[3]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0, 1.0], [1.0, 1.0]]]'::jsonb                        -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);
 ----------------------------------------------- correct calls --------------------------------------------------------------------------
 -- 69. one stratum call 
 SELECT htc_total2p(
    1::integer,                                    -- Number of strata (must be > 0)
    '[ [1.0] ]'::jsonb,                            -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 2.0] ]'::jsonb,                       -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0, 1.0], [1.0,1.0]] ]'::jsonb,              -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0], [1.0]] ]'::jsonb,                   -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0, 1.0], [1.0,1.0]] ]'::jsonb,          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0] ]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0, 0.0], [0.0, 1.0]]]'::jsonb                        -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

 -- 70. two strata, sample sizes equal
 SELECT htc_total2p(
    2::integer,                                           -- Number of strata (must be > 0)
    '[ [1.0], [1.0] ]'::jsonb,                     -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 2.0], [1.0, 2.0] ]'::jsonb,               -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0, 1.0], [1.0,1.0]], [[1.0, 1.0], [1.0,1.0]] ]'::jsonb,          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0], [1.0]], [[1.0], [1.0]] ]'::jsonb,                   -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0, 1.0], [1.0,1.0]], [[1.0, 1.0], [1.0,1.0]] ]'::jsonb,          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0], [1.0]  ]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0,1.0], [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0], [1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0], [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0,1.0], [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2], [2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1], [1]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0, 1.0], [1.0, 1.0]], [[1.0, 1.0], [1.0, 1.0]]]'::jsonb                        -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

 -- 70. two strata, sample sizes different
 SELECT htc_total2p(
    2::integer,                                           -- Number of strata (must be > 0)
    '[ [1.0], [1.0, 1.0] ]'::jsonb,                     -- Study variable Y from phase 2 sample (j × n2_d)
    '[ [1.0, 2.0], [1.0, 2.0] ]'::jsonb,               -- Study variable Y+ from full sample (j × n2_d_plus)
    '[ [[1.0, 1.0], [1.0,1.0]], [[1.0, 1.0], [1.0,1.0]] ]'::jsonb,          -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    '[ [[1.0], [1.0]], [[1.0, 0.0], [0.0, 1.0]] ]'::jsonb,                   -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    '[ [[1.0, 1.0], [1.0,1.0]], [[1.0, 1.0], [1.0,1.0]] ]'::jsonb,          -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    '[ [1.0], [1.0, 1.0]  ]'::jsonb,                            -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    '[ [1.0,1.0], [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    '[ [1.0], [1.0, 1.0] ]'::jsonb,                            -- Phase 2 inclusion probabilities (j × n2_d)
    '[ [1.0,1.0], [1.0,1.0] ]'::jsonb,                        -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[ [1.0,1.0], [1.0,1.0] ]'::jsonb,                        -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    '[[2], [2]]'::jsonb,                                -- Phase 1 sample sizes (j × 1), no zeros allowed
    '[[1], [2]]'::jsonb,                                -- Phase 2 sample sizes (j × 1), no zeros allowed
    '[[[1.0, 1.0], [1.0, 1.0]], [[1.0, 1.0], [1.0, 1.0]]]'::jsonb                        -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
);

/*
-- test total2p on forest area, CZECH NFI
WITH w_d_s1 AS MATERIALIZED (
     SELECT 
     ARRAY[ARRAY[
      ARRAY_AGG(CASE WHEN ps_nfi2_luse = 100 THEN 1 ELSE 0 END ORDER BY pid)::double precision[],
      ARRAY_AGG(CASE WHEN ps_nfi2_luse = 100 THEN 0 ELSE 1 END ORDER BY pid)::double precision[]]] AS z1_d_s1,
      ARRAY[array_agg(1/25::double precision)] AS pi1_d_s1
     FROM photogrammetry.f_p_plot_attribute
     WHERE nfi_cycle = 300 AND data_validity
 ), w_d_plus AS MATERIALIZED (
 SELECT 
   ARRAY[array_agg(CASE WHEN t2.fao_landuse = 1400 THEN 1.0 ELSE 0.0 END ORDER BY t1.pid)::double precision[]] AS y_d_plus,
   ARRAY[
      ARRAY_AGG(CASE WHEN t1.ps_nfi_luse = 100 THEN 1.0 ELSE 0.0 END ORDER BY t2.pid)::double precision[],
      ARRAY_AGG(CASE WHEN t1.ps_nfi_luse = 100 THEN 0.0 ELSE 1.0 END ORDER BY t2.pid)::double precision[]
   ] AS z1_d_plus,
    array_agg(1/200::double precision) AS pi_star_d_plus,
    ARRAY[array_agg(1/8::double precision)] AS pi2_given1_d_plus,
    ARRAY[array_agg(1/25::double precision)] AS pi1_d
 FROM 
     analytical.t_plots_derived AS t1 
 INNER JOIN 
     analytical.t_plots_field_data AS t2
  ON t1.nfi_cycle = 300 AND t1.is_latest AND t1.version = 100  AND t2.nfi_cycle = 300 AND t2.is_latest AND t2.version = 100 AND t1.pid = t2.pid
), w_gbeta1 AS MATERIALIZED (
 SELECT 
     htc_gbeta(
         1,                                 -- _j (number of strata)
         to_jsonb(ARRAY[z1_d_plus]),        -- _z1_d_plus (as JSONB)
         to_jsonb(ARRAY[pi_star_d_plus]),   -- _pi_star_d_plus (as JSONB)
         FALSE,                              -- _sigma (weighted regression
         NULL::jsonb
     ) AS gbeta1
 FROM w_d_plus
), w_total2p AS MATERIALIZED (
 SELECT 
     htc_total2p(
         1,                                      -- _j
         to_jsonb(w_d_plus.y_d_plus),           -- _y_d_jsonb
         to_jsonb(w_d_plus.y_d_plus),           -- _y_d_plus_jsonb
         to_jsonb(w_d_s1.z1_d_s1),              -- _z1_d_s1_jsonb
         to_jsonb(ARRAY[w_d_plus.z1_d_plus]),   -- _z1_d_s2_jsonb
         to_jsonb(ARRAY[w_d_plus.z1_d_plus]),   -- _z1_d_plus_jsonb
         to_jsonb(w_d_plus.pi1_d),              -- _pi1_d_jsonb
         to_jsonb(w_d_s1.pi1_d_s1),             -- _pi1_d_s1_jsonb
         to_jsonb(ARRAY[w_d_plus.pi_star_d_plus]), -- _pi_star_d_jsonb
         to_jsonb(ARRAY[w_d_plus.pi_star_d_plus]), -- _pi_star_d_plus_jsonb
         to_jsonb(w_d_plus.pi2_given1_d_plus),  -- _pi2_given1_d_plus_jsonb
         to_jsonb(ARRAY[ARRAY[315429]]),        -- _n1_jsonb
         to_jsonb(ARRAY[ARRAY[39407]]),         -- _n2_jsonb
        w_gbeta1.gbeta1				        -- _gbeta1_jsonb
     ) AS total2p
     FROM w_d_s1, w_d_plus, w_gbeta1)
 SELECT (total2p).* FROM w_total2p;
*/
/*
DROP FUNCTION IF EXISTS htc_gbeta(
    integer,
    jsonb,
    jsonb,
    boolean,
    jsonb
);
*/
CREATE OR REPLACE FUNCTION htc_gbeta(
    _j integer,                 -- number of sampling strata (j)
    _z1_d_plus jsonb,           -- j arrays of p1 × n2_d_plus[j])
    _pi_star_d_plus jsonb,      -- j arrays of 1 x n2_d_plus[j])
    _sigma boolean,             -- weighted regression?
    _m jsonb DEFAULT NULL       -- j arrays of (2 × n2_d_plus[j]), required if _sigma=TRUE
)
RETURNS jsonb AS $$
# returns the gbeta matrix as a JSONB array of arrays
import numpy as np
import json
from scipy.sparse import csc_matrix, diags
from scipy.sparse.linalg import spsolve

# Helper to convert JSONB to list of numpy arrays
def to_list_of_arrays(js, dtype=float):
    return [np.array(x, dtype=dtype) for x in json.loads(js)]

def check_not_none(param, name):
    if param is None:
        raise ValueError(f"htc_gbeta: Parameter '{name}' must not be NULL!")

def check_no_nan(arrays, name):
    for arr in arrays:
        if arr is None or (isinstance(arr, np.ndarray) and arr.dtype == object and any(x is None for x in arr.flat)):
            raise ValueError(f"htc_gbeta: '{name}' must not contain NULL (NaN) values!")
        if arr is None or np.any(np.isnan(arr)):
            raise ValueError(f"htc_gbeta: '{name}' must not contain NULL (NaN) values!")

def check_no_zeros(arrays, name):
    for arr in arrays:
        if (arr == 0).any():
            raise ValueError(f"htc_gbeta: '{name}' must not contain zeros!")

def check_lengths(arrays, name, expected=None):
    if expected is not None and len(arrays) != expected:
        raise ValueError(f"htc_gbeta: '{name}' must have length {_j} (got {len(arrays)})!")

# Check _j
if _j is None or _j <= 0:
    raise ValueError("htc_gbeta: '_j' must be a positive integer and not NULL!")

# --- Check _m if sigma provided
if _sigma:
    check_not_none(_m, "_m")
    m_arr = to_list_of_arrays(_m)
    check_lengths(m_arr, "_m", expected=_j)
    check_no_zeros(m_arr, "_m")
    check_no_nan(m_arr, "_m")

# --- Convert JSONB inputs to list of n umpy arrays ---
z1_d_plus = to_list_of_arrays(_z1_d_plus)
pi_star_d_plus = to_list_of_arrays(_pi_star_d_plus)

# --- Check for NULL values (None) ---
check_not_none(_z1_d_plus, "_z1_d_plus")
check_not_none(_pi_star_d_plus, "_pi_star_d_plus")
check_not_none(_sigma, "_sigma")

# --- Check for NULL values (NaNs) inside arrays ---
check_no_nan(z1_d_plus, "_z1_d_plus")
check_no_nan(pi_star_d_plus, "_pi_star_d_plus")

#--- Check lengths
check_lengths(z1_d_plus, "_z1_d_plus", expected=_j)
check_lengths(pi_star_d_plus, "_pi_star_d_plus", expected=_j)

# --- Check for zeros (only where forbidden) ---
check_no_zeros(pi_star_d_plus, "_pi_star_d_plus")

for j in range(_j):
    if z1_d_plus[j].ndim != 2:
        raise ValueError(f"htc_gbeta: _z1_d_plus[{j}] must be 2-dimensional (shape: ({z1_d_plus[j].shape})), got ndim={z1_d_plus[j].ndim}!")
    if z1_d_plus[j].shape[0] < 1:
        raise ValueError(f"htc_gbeta: _z1_d_plus[{j}] must have at least one row (got {z1_d_plus[j].shape[0]})!")
    if z1_d_plus[j].shape[1] < 1:
        raise ValueError(f"htc_gbeta: _z1_d_plus[{j}] must have at least one column (got {z1_d_plus[j].shape[1]})!")
    if pi_star_d_plus[j].ndim != 1:
        raise ValueError(f"htc_gbeta: _pi_star_d_plus[{j}] must be 1-dimensional (shape: ({pi_star_d_plus[j].shape})), got ndim={pi_star_d_plus[j].ndim}!")   
    if pi_star_d_plus[j].shape[0] != z1_d_plus[j].shape[1]:
        raise ValueError(f"htc_gbeta: Length of _pi_star_d_plus[{j}] ({pi_star_d_plus[j].shape[0]}) must match number of columns of _z1_d_plus[{j}] ({z1_d_plus[j].shape[1]})!")

# --- flatten inputs ---
z1_d_plus_flat = np.concatenate([z1_d_plus[j] for j in range(_j)], axis=1)
pi_star_d_plus_flat = np.concatenate([pi_star_d_plus[j] for j in range(_j)]) 

# --- flatten m_arr if sigma provided ---
if _sigma:
    m_flat = np.concatenate([m_arr[j] for j in range(_j)], axis=1)

# --- Prepare matrices ---
z1_d_plus_sparse = csc_matrix(z1_d_plus_flat)
pi_star_d_plus_diag = diags(1.0 / pi_star_d_plus_flat, 0, format="csc")


# --- Compute g beta matrix ---
if _sigma:
    sigma_matrix = diags(m_flat[0, :]**2 / m_flat[1, :], 0, format="csc")
    inner_product = z1_d_plus_sparse @ pi_star_d_plus_diag @ sigma_matrix @ z1_d_plus_sparse.T
    inner_product_inverse = spsolve(inner_product, np.eye(inner_product.shape[0]))
    gbeta =  csc_matrix(inner_product_inverse) @ z1_d_plus_sparse @ sigma_matrix
else:
    inner_product = z1_d_plus_sparse @ pi_star_d_plus_diag @ z1_d_plus_sparse.T
    inner_product_inverse = spsolve(inner_product, np.eye(inner_product.shape[0]))
    gbeta =  csc_matrix(inner_product_inverse) @ z1_d_plus_sparse

# Split gbeta back into strata based on _pi_star_d_plus lengths
gbeta_array = gbeta.toarray()
gbeta_by_strata = []
col_start = 0

for j in range(_j):
    n_obs_j = pi_star_d_plus[j].shape[0]  # number of observations in stratum j
    gbeta_stratum_j = gbeta_array[:, col_start:col_start + n_obs_j]
    gbeta_by_strata.append(gbeta_stratum_j.tolist())
    col_start += n_obs_j

return json.dumps(gbeta_by_strata)
$$ LANGUAGE plpython3u CALLED ON NULL INPUT;

COMMENT ON FUNCTION htc_gbeta(
    integer,
    jsonb,
    jsonb,
    boolean,
    jsonb
) IS 'Computes the g-beta matrix for any GREG, optionally using weighting by sigma matrix.';

/*
WITH
x1 AS (
    SELECT row_number() OVER () AS gs1,
           235 + 70 * sqrt(-2 * ln(random())) * cos(2 * pi() * random()) AS val
    FROM generate_series(1,5000)
),
x2 AS (
    SELECT row_number() OVER () AS gs2,
           CASE WHEN random() < 0.45 THEN 1.0 ELSE 0.0 END AS val
    FROM generate_series(1,5000)
),
x3 AS (
    SELECT row_number() OVER () AS gs3,
           1.0 - val AS val
    FROM x2
),
z1_d_plus AS (
    SELECT ARRAY[
        ARRAY_AGG(x1.val ORDER BY x1.gs1),
        ARRAY_AGG(x2.val ORDER BY x2.gs2),
        ARRAY_AGG(x3.val ORDER BY x3.gs3)
    ] AS arr
    FROM x1, x2, x3
    WHERE x1.gs1 = x2.gs2 AND x2.gs2 = x3.gs3
),
pi_star_d_plus AS (
    SELECT array_agg(1.0) AS arr FROM generate_series(1,5000)
),
m_nominal AS (
    SELECT array_agg(4) AS arr FROM generate_series(1,5000)
),
m_actual AS (
    SELECT array_agg((1 + floor(random()*4))::int) AS arr FROM generate_series(1,5000)
),
m AS (
    SELECT ARRAY[ m_nominal.arr, m_actual.arr ] AS arr
    FROM m_nominal, m_actual
)
SELECT htc_gbeta(
    1,                          -- _j (number of strata)
    to_jsonb(ARRAY[z1_d_plus.arr]),
    to_jsonb(ARRAY[pi_star_d_plus.arr]),
    TRUE,
    to_jsonb(ARRAY[m.arr])
)
FROM z1_d_plus, pi_star_d_plus, m;
*/
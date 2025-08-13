/*
DROP FUNCTION IF EXISTS htc_gbeta1(
    double precision[],
    double precision[],
    boolean,
    integer[]
);
*/

CREATE OR REPLACE FUNCTION htc_gbeta1(
    _z1_d_plus double precision[][],     -- (p1 × n2_d_plus)
    _pi_star_d_plus double precision[],  -- (n2_d_plus)
    _sigma boolean,                      -- weighted regression?
    _m integer[][] DEFAULT NULL           -- (2 × n2_d_plus), required if _sigma=
)
RETURNS double precision[][] AS $$
import numpy as np
from scipy.sparse import csc_matrix, diags
from scipy.sparse.linalg import spsolve

# --- Helper functions for input checks ---
def check_not_none(param, name):
    if param is None:
        raise ValueError(f"htc_gbeta1: Parameter '{name}' must not be NULL!")

def check_no_nan(array, name):
    if np.isnan(array).any():
        raise ValueError(f"htc_gbeta1: '{name}' must not contain NULL (NaN) values!")

def check_no_zeros(array, name):
    if (array == 0).any():
        raise ValueError(f"htc_gbeta1: '{name}' must not contain zeros!")

# --- Check required inputs are not NULL ---
check_not_none(_z1_d_plus, "_z1_d_plus")
check_not_none(_pi_star_d_plus, "_pi_star_d_plus")
check_not_none(_sigma, "_sigma")
if _sigma and _m is None:
    raise ValueError("htc_gbeta1: '_m' must be provided if _sigma is TRUE!")

# --- Convert to numpy arrays ---
z1_d_plus = np.array(_z1_d_plus)
pi_star_d_plus = np.array(_pi_star_d_plus)
if _sigma:
    m_arr = np.array(_m)

# --- Check for NULL values (NaNs) ---
check_no_nan(z1_d_plus, "_z1_d_plus")
check_no_nan(pi_star_d_plus, "_pi_star_d_plus")
if _sigma:
    check_no_nan(m_arr, "_m")

# --- Check for zeros (only where forbidden) ---
check_no_zeros(pi_star_d_plus, "_pi_star_d_plus")
if _sigma:
    check_no_zeros(m_arr, "_m")

# --- Check dimensions ---
if z1_d_plus.ndim != 2:
    raise ValueError("htc_gbeta1: _z1_d_plus must be 2D (p1 × n2_d_plus)!")
if pi_star_d_plus.ndim != 1:
    raise ValueError("htc_gbeta1: _pi_star_d_plus must be 1D (n2_d_plus)!")
if z1_d_plus.shape[1] != pi_star_d_plus.shape[0]:
    raise ValueError("htc_gbeta1: Second dimension (n2_d_plus) of _z1_d_plus must match length of _pi_star_d_plus!")
if _sigma:
    if m_arr.ndim != 2 or m_arr.shape[0] != 2:
        raise ValueError("htc_gbeta1: _m must be 2D (2 × n2_d_plus)!")
    if m_arr.shape[1] != z1_d_plus.shape[1]:
        raise ValueError("htc_gbeta1: _m must match n2_d_plus dimension!")

# --- Prepare matrices ---
z1_d_plus_sparse = csc_matrix(z1_d_plus)
pi_star_d_plus_diag = diags(pi_star_d_plus, 0, format="csc")

plpy.notice(f"z1_d_plus.shape: {z1_d_plus.shape}")
plpy.notice(f"z1_d_plus[:,:10]: {z1_d_plus[:,:10]}")

plpy.notice(f"z1_d_plus_sparse.shape: {z1_d_plus_sparse.shape}")
plpy.notice(f"z1_d_plus_sparse[:,:10]: {z1_d_plus_sparse[:,:10]}")

plpy.notice(f"pi_star_d_plus[:10]: {pi_star_d_plus[:10]}")
plpy.notice(f"pi_star_d_plus_diag[:10,:10]: {pi_star_d_plus_diag[:10,:10]}")

# --- Compute g beta matrix ---
if _sigma:
    sigma_matrix = diags(m_arr[0, :]**2 / m_arr[1, :], 0, format="csc")
    inner_product = z1_d_plus_sparse @ pi_star_d_plus_diag @ sigma_matrix @ z1_d_plus_sparse.T
    inner_product_inverse = spsolve(inner_product, np.eye(inner_product.shape[0]))
    gbeta1 =  csc_matrix(inner_product_inverse) @ z1_d_plus_sparse @ sigma_matrix
else:
    inner_product = z1_d_plus_sparse @ pi_star_d_plus_diag @ z1_d_plus_sparse.T
    inner_product_inverse = spsolve(inner_product, np.eye(inner_product.shape[0]))
    gbeta1 =  csc_matrix(inner_product_inverse) @ z1_d_plus_sparse

ip_dense = inner_product.toarray()
plpy.notice(f"inner_product[:10,:10]: {ip_dense[:10, :10]}")

return gbeta1.toarray().tolist()
$$ LANGUAGE plpython3u CALLED ON NULL INPUT;

COMMENT ON FUNCTION htc_gbeta1(
    double precision[][],
    double precision[],
    boolean,
    integer[][]
) IS 'Computes the g-beta1 matrix for the two-phase GREG without exhaustive auxiliaries.';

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
) --, z1_d_plus AS (
    SELECT ARRAY[
        ARRAY_AGG(x1.val ORDER BY x1.gs1),
        ARRAY_AGG(x2.val ORDER BY x2.gs2),
        ARRAY_AGG(x3.val ORDER BY x3.gs3)
    ] AS arr
    FROM x1, x2, x3
    WHERE x1.gs1 = x2.gs2 AND x2.gs2 = x3.gs3
)--,
 --pi_star_d_plus AS (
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
SELECT htc_gbeta1(
    z1_d_plus.arr,
    pi_star_d_plus.arr,
    TRUE,
    m.arr
)
FROM z1_d_plus, pi_star_d_plus, m;
*/
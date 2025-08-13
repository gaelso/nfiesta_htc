--
-- Copyright 2017, 2025 ÚHÚL/NFI
--
-- Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
-- You may not use this work except in compliance with the Licence.
-- You may obtain a copy of the Licence at:
--
-- https://joinup.ec.europa.eu/software/page/eupl
--
-- Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the Licence for the specific language governing permissions and limitations under the Licence.
--

-- complain if script is sourced in psql, rather than via CREATE EXTENSION
--\echo Use "CREATE EXTENSION htc" to load this file. \quit


-- <function name="htc_version" schema="" src="functions/htc_version.sql">
--
-- Copyright 2017, 2025 ÚHÚL/NFI
--
-- Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
-- You may not use this work except in compliance with the Licence.
-- You may obtain a copy of the Licence at:
--
-- https://joinup.ec.europa.eu/software/page/eupl
--
-- Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the Licence for the specific language governing permissions and limitations under the Licence.
--

CREATE OR REPLACE FUNCTION htc_version(
	OUT version     character varying
) RETURNS character varying
AS 'MODULE_PATHNAME', 'get_version'
LANGUAGE C STRICT;

COMMENT ON FUNCTION htc_version(
	OUT version     character varying
)
IS 'Function returns the md5 checksum of htc.so sourcefile (htc.c).';

CREATE OR REPLACE FUNCTION htc_version_ok(
) RETURNS boolean
AS $$SELECT htc_version() = '6619a0b601d01d9321ca64adc8fe83bb';$$
LANGUAGE SQL;

COMMENT ON FUNCTION htc_version_ok(
)
IS 'Function returns true if htc.so version is correct for extension version.';

-- </function>

-- <function name="htc_total2p" schema="" src="functions/htc_total2p.sql">
/*
DROP FUNCTION IF EXISTS htc_total2p(
    integer,
    double precision[][],
    double precision[][],
    double precision[][][],
    double precision[][][],
    double precision[][][],
    double precision[][],
    double precision[][],
    double precision[][],
    double precision[][],
    double precision[][],
    integer[][],
    integer[][],
    double precision[][]
);
*/

CREATE OR REPLACE FUNCTION htc_total2p(
    _j integer,                            -- Number of strata (must be > 0)
    _y_d double precision[][],             -- Study variable Y from phase 2 sample (j × n2_d)
    _y_d_plus double precision[][],        -- Study variable Y+ from full sample (j × n2_d_plus)
    _z1_d_s1 double precision[][][],       -- Phase 1 auxiliary variables for phase 1 sample (j × p1 × n1_d)
    _z1_d_s2 double precision[][][],       -- Phase 1 auxiliary variables for phase 2 sample (j × p1 × n2_d)
    _z1_d_plus double precision[][][],     -- Phase 1 auxiliaries for full sample (j × p1 × n2_d_plus)
    _pi1_d double precision[][],           -- Phase 1 inclusion probabilities for s2 units (j × n2_d)
    _pi1_d_s1 double precision[][],        -- Phase 1 inclusion probabilities for s1 units (j × n1_d)
    _pi_star_d double precision[][],       -- Phase 2 inclusion probabilities (j × n2_d)
    _pi_star_d_plus double precision[][],  -- Inclusion probabilities for Y+ sample (j × n2_d_plus)
    _pi2_given1_d_plus double precision[][], -- Phase 1 inclusion probabilities for Y+ sample (j × n2_d_plus)
    _n1 integer[][],                       -- Phase 1 sample sizes (j × 1), no zeros allowed
    _n2 integer[][],                       -- Phase 2 sample sizes (j × 1), no zeros allowed
    _gbeta1 double precision[][],          -- g-beta1 matrix (p1 × n2_d_plus), no strata dimension
    OUT total2p double precision,          -- Output: estimated total
    OUT total2p_var double precision,       -- Output: estimated variance
    OUT var_due2first_phase double precision, -- Variance due to first phase
    OUT var_due2second_phase double precision -- Variance due to second phase
)
RETURNS record
AS $$
import numpy as np

total1p = 0  #
total2p = 0  #
total2p_var = 0 
var_due2first_phase = 0
var_due2second_phase = 0
rho = np.array([0])
delta_z1 = np.array([0])
e_d = np.array([0])
e_d_plus = np.array([0])
u = np.array([[0]])

def check_not_none(param, name):
    if param is None:
        raise ValueError(f"htc_total2p: Parameter '{name}' must not be NULL!")

def check_no_nan(array, name):
    if np.isnan(array).any():
        raise ValueError(f"htc_total2p: '{name}' must not contain NULL (NaN) values!")

def check_no_zeros(array, name):
    if (array == 0).any():
        raise ValueError(f"htc_total2p: '{name}' must not contain zeros!")

# Check _j is valid
if _j is None or _j <= 0:
    raise ValueError("htc_total2p: '_j' must be a positive integer and not NULL!")

# --- Check required inputs are not NULL ---
for param, name in [
    (_y_d, "_y_d"), (_y_d_plus, "_y_d_plus"),
    (_z1_d_s1, "_z1_d_s1"), (_z1_d_s2, "_z1_d_s2"),
    (_z1_d_plus, "_z1_d_plus"),
    (_pi_star_d, "_pi_star_d"), (_pi1_d, "_pi1_d"),
    (_pi1_d_s1, "_pi1_d_s1"), (_pi_star_d_plus, "_pi_star_d_plus"),
    (_pi2_given1_d_plus, "_pi2_given1_d_plus"),
    (_n1, "_n1"), (_n2, "_n2"), (_gbeta1, "_gbeta1")
]:
    check_not_none(param, name)

# --- Convert to numpy arrays ---
y_d = np.array(_y_d)
y_d_plus = np.array(_y_d_plus)
z1_d_s1 = np.array(_z1_d_s1)
z1_d_s2 = np.array(_z1_d_s2)
z1_d_plus = np.array(_z1_d_plus)
pi_star_d = np.array(_pi_star_d)
pi1_d = np.array(_pi1_d)
pi1_d_s1 = np.array(_pi1_d_s1)
pi_star_d_plus = np.array(_pi_star_d_plus)
pi2_given1_d_plus = np.array(_pi2_given1_d_plus)
n1 = np.array(_n1)
n2 = np.array(_n2)
gbeta1 = np.array(_gbeta1)

# --- Check for NULL values (NaNs) ---
for arr, name in [
    (y_d, "_y_d"), (y_d_plus, "_y_d_plus"),
    (z1_d_s1, "_z1_d_s1"), (z1_d_s2, "_z1_d_s2"), (z1_d_plus, "_z1_d_plus"),
    (pi_star_d, "_pi_star_d"), (pi1_d, "_pi1_d"),
    (pi1_d_s1, "_pi1_d_s1"), (pi_star_d_plus, "_pi_star_d_plus"),
    (pi2_given1_d_plus, "_pi2_given1_d_plus"),
    (n1, "_n1"), (n2, "_n2"), (gbeta1, "_gbeta1")
]:
    check_no_nan(arr, name)

# --- Check for zeros (only where forbidden) ---
for arr, name in [
    (pi_star_d, "_pi_star_d"), (pi1_d, "_pi1_d"),
    (pi1_d_s1, "_pi1_d_s1"),
    (pi_star_d_plus, "_pi_star_d_plus"),
    (pi2_given1_d_plus, "_pi2_given1_d_plus"),
    (n1, "_n1"), (n2, "_n2")
]:
    check_no_zeros(arr, name)

# --- Check dimensions (structure) ---
if y_d.ndim != 2:
    raise ValueError("htc_total2p: _y_d must be 2D (_j × n2_d)!")
if y_d_plus.ndim != 2:
    raise ValueError("htc_total2p: _y_d_plus must be 2D (_j × n2_d_plus)!")
if z1_d_s1.ndim != 3:
    raise ValueError("htc_total2p: _z1_d_s1 must be 3D (_j × p1 × n1_d)!")
if z1_d_s2.ndim != 3:
    raise ValueError("htc_total2p: _z1_d_s2 must be 3D (_j × p1 × n2_d)!")
if z1_d_plus.ndim != 3:
    raise ValueError("htc_total2p: _z1_d_plus must be 3D (_j × p1 × n2_d_plus)!")
if pi_star_d.ndim != 2:
    raise ValueError("htc_total2p: _pi_star_d must be 2D (_j × n2_d)!")
if pi1_d.ndim != 2:
    raise ValueError("htc_total2p: _pi1_d must be 2D (_j × n2_d)!")
if pi1_d_s1.ndim != 2:
    raise ValueError("htc_total2p: _pi1_d_s1 must be 2D (_j × n1_d)!")
if pi_star_d_plus.ndim != 2:
    raise ValueError("htc_total2p: _pi_star_d_plus must be 2D (_j × n2_d_plus)!")
if pi2_given1_d_plus.ndim != 2:
    raise ValueError("htc_total2p: _pi2_given1_d_plus must be 2D (_j × n2_d_plus)!")
if n1.ndim != 2 or n1.shape[1] != 1:
    raise ValueError("htc_total2p: _n1 must be 2D (_j × 1)!")
if n2.ndim != 2 or n2.shape[1] != 1:
    raise ValueError("htc_total2p: _n2 must be 2D (_j × 1)!")
if gbeta1.ndim != 2:
    raise ValueError("htc_total2p: _gbeta1 must be 2D (p1 × n2_d_plus)!")

# --- Check consistency in dimension sizes ---
if not all(arr.shape[0] == _j for arr in [
    y_d, y_d_plus, z1_d_s1, z1_d_s2, z1_d_plus,
    pi_star_d, pi1_d, pi1_d_s1, pi_star_d_plus, pi2_given1_d_plus, n1, n2
]):
    raise ValueError("htc_total2p: All inputs must have exactly _j strata!")

if pi1_d.shape != y_d.shape:
    raise ValueError("htc_total2p: _pi1_d must have same shape as _y_d!")
if pi_star_d.shape != y_d.shape:
    raise ValueError("htc_total2p: _pi_star_d must have same shape as _y_d!")
if y_d_plus.shape != pi_star_d_plus.shape:
    raise ValueError("htc_total2p: _y_d_plus must match shape of _pi_star_d_plus!")
if pi2_given1_d_plus.shape != pi_star_d_plus.shape:
    raise ValueError("htc_total2p: _pi2_given1_d_plus must match shape of _pi_star_d_plus!")

if z1_d_s1.shape[1] != z1_d_s2.shape[1]:
    raise ValueError("htc_total2p: Second dimension (p1) of _z1_d_s1 and _z1_d_s2 must match!")
if z1_d_s2.shape[2] != y_d.shape[1]:
    raise ValueError("htc_total2p: Third dimension (n2_d) of _z1_d_s2 must match _y_d!")
if z1_d_s1.shape[2] != pi1_d_s1.shape[1]:
    raise ValueError("htc_total2p: Third dimension (n1_d) of _z1_d_s1 must match _pi1_d_s1!")
if z1_d_plus.shape[2] != y_d_plus.shape[1]:
    raise ValueError("htc_total2p: Third dimension (n2_d_plus) of _z1_d_plus must match _y_d_plus!")
if gbeta1.shape[1] != y_d_plus.shape[1]:
    raise ValueError("htc_total2p: Second dimension (n2_d_plus) of _gbeta1 must match _y_d_plus!")
if z1_d_plus.shape[1] != z1_d_s1.shape[1] or z1_d_plus.shape[1] != z1_d_s2.shape[1]:
    raise ValueError("htc_total2p: Second dimension (p1) of _z1_d_plus, _z1_d_s1 and _z1_d_s2 must match!")

# create full vectors (concatenate over strata) for auxiliary estimates in D
z1_d_s2_flat = np.concatenate(z1_d_s2, axis=1)
pi_star_d_flat = np.concatenate(pi_star_d)

z1_d_s1_flat = np.concatenate(z1_d_s1, axis=1)
pi1_d_s1_flat = np.concatenate(pi1_d_s1)

# evaluate the difference between single-phase estimates of auxiliary vectors between phase 1 and 2 of sampling 
delta_z1 = np.sum(z1_d_s1_flat / pi1_d_s1_flat, axis = 1) - np.sum(z1_d_s2_flat / pi_star_d_flat, axis = 1)

# cerate sparse matrices for residuals and rho calculation 
from scipy.sparse import csr_matrix, csc_matrix
from scipy.sparse import diags

pi_star_d_plus_flat = np.concatenate(pi_star_d_plus) 
pi_star_d_plus_diag = diags(1/pi_star_d_plus_flat, 0, format="csc")

gbeta1_sparse = csc_matrix(gbeta1)
delta_z1_sparse = csr_matrix(delta_z1.reshape(-1, 1))  #  reshape to 2D for sparse matrix operations

# Mask rows in y_d where all elements in the second dimension are zero for variance due to 1st phase 
y_d_indices = [np.nonzero(row)[0] for row in y_d]
y_d_nonzero = [row[idxs] for row, idxs in zip(y_d, y_d_indices)]
pi_star_d_nonzero = [row[idxs] for row, idxs in zip(pi_star_d, y_d_indices)]


# Loop over strata (init)
for j in range(_j):
    total1p =  total2p + float(np.sum(y_d_nonzero[j] / pi_star_d_nonzero[j]))
   

# create full vectors (concatenate over strata)
y_d_plus_flat = np.concatenate(y_d_plus)
y_d_plus_flat_sparse = csr_matrix(y_d_plus_flat)

total2p = total1p + float((delta_z1_sparse.T @ gbeta1_sparse @ pi_star_d_plus_diag @ y_d_plus_flat_sparse.T).toarray().item())

var2p = plpy.execute("SELECT * FROM htc_var2p(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)" % (
    j,
    y_d,
    y_d_plus,
    z1_d_s1,
    z1_d_s2,
    z1_d_plus,
    pi1_d,
    pi1_d_s1,
    pi_star_d,
    pi_star_d_plus,
    pi2_given1_d_plus,
    n1,
    n2,
    gbeta1 )) 
    
total2p_var = var2p[0]['total2p_var'] 
var_due2first_phase = var2p[0]['var_due2first_phase']
var_due2second_phase = var2p[0]['var_due2second_phase']

return total2p, total2p_var, var_due2first_phase, var_due2second_phase
$$ LANGUAGE plpython3u;

/*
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
     htc_gbeta1(z1_d_plus, pi_star_d_plus,FALSE) AS gbeta1
 FROM w_d_plus
), w_total2p AS MATERIALIZED (
 SELECT 
 	htc_total2p(
 	1,
 	w_d_plus.y_d_plus,
 	w_d_plus.y_d_plus,
 	w_d_s1.z1_d_s1,
 	ARRAY[w_d_plus.z1_d_plus],
 	ARRAY[w_d_plus.z1_d_plus],
 	w_d_plus.pi1_d,
 	w_d_s1.pi1_d_s1,
 	ARRAY[w_d_plus.pi_star_d_plus],
 	ARRAY[w_d_plus.pi_star_d_plus],
 	w_d_plus.pi2_given1_d_plus,
 	ARRAY[ARRAY[315429]], ARRAY[ARRAY[39407]],
 	w_gbeta1.gbeta1) AS total2p
 	FROM w_d_s1, w_d_plus, w_gbeta1)
 SELECT (total2p).* FROM w_total2p
*/
-- </function>

-- <function name="htc_variance_phase1" schema="" src="functions/htc_variance_phase1.sql">
--
-- Copyright 2017, 2025 ÚHÚL/NFI
--
-- Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
-- You may not use this work except in compliance with the Licence.
-- You may obtain a copy of the Licence at:
--
-- https://joinup.ec.europa.eu/software/page/eupl
--
-- Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the Licence for the specific language governing permissions and limitations under the Licence.
--
CREATE OR REPLACE FUNCTION htc_variance_phase1(
    gamma1 double precision[],
    pi_star double precision[],
    pi1 double precision[],
    n1 integer,
    n2 integer
)
RETURNS double precision
AS 'MODULE_PATHNAME', 'htc_variance_phase1'
LANGUAGE C STRICT;

/*
SELECT htc_variance_phase1(
    ARRAY[10, 20],         -- gamma1
    ARRAY[1, 1],           -- pi_star
    ARRAY[0.5, 0.5],       -- pi1
    2,                     -- n1
    2                      -- n2
);
*/
-- </function>

-- <function name="htc_variance_phase2" schema="" src="functions/htc_variance_phase2.sql">
--
-- Copyright 2017, 2025 ÚHÚL/NFI
--
-- Licensed under the EUPL, Version 1.2 or – as soon they will be approved by the European Commission - subsequent versions of the EUPL (the "Licence");
-- You may not use this work except in compliance with the Licence.
-- You may obtain a copy of the Licence at:
--
-- https://joinup.ec.europa.eu/software/page/eupl
--
-- Unless required by applicable law or agreed to in writing, software distributed under the Licence is distributed on an "AS IS" basis,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the Licence for the specific language governing permissions and limitations under the Licence.
--

CREATE OR REPLACE FUNCTION htc_variance_phase2(
    gamma2 double precision[],
    pi_star double precision[],
    pi2_given1 double precision[],
    n1 integer,
    n2 integer
)
RETURNS double precision
AS 'MODULE_PATHNAME', 'htc_variance_phase2'
LANGUAGE C STRICT;

/*
SELECT htc_variance_phase2(

    ARRAY[0,5, 1],         -- gamma1
    ARRAY[1, 1],           -- pi_star
    ARRAY[0.5, 0.5],       -- pi1
    2,                     -- n1
    2                      -- n2
);
*/
-- </function>

-- <function name="htc_gbeta1" schema="" src="functions/htc_gbeta1.sql">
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
pi_star_d_plus_diag = diags(1.0 / pi_star_d_plus, 0, format="csc")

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
-- </function>

-- <function name="htc_var2p" schema="" src="functions/htc_var2p.sql">
CREATE OR REPLACE FUNCTION htc_var2p(
    _j integer,
    _y_d double precision[][],
    _y_d_plus double precision[][],
    _z1_d_s1 double precision[][][],
    _z1_d_s2 double precision[][][],
    _z1_d_plus double precision[][][],
    _pi1_d double precision[][],
    _pi1_d_s1 double precision[][],
    _pi_star_d double precision[][],
    _pi_star_d_plus double precision[][],
    _pi2_given1_d_plus double precision[][],
    _n1 integer[][],
    _n2 integer[][],
    _gbeta1 double precision[][],
    OUT var2p double precision,
    OUT var_due2first_phase double precision,
    OUT var_due2second_phase double precision
)
RETURNS record
AS $$
import numpy as np
from scipy.sparse import csr_matrix, csc_matrix, diags

# --- Parameter checks ---
def check_not_none(param, name):
    if param is None:
        raise ValueError(f"htc_var2p: Parameter '{name}' must not be NULL!")
def check_no_nan(array, name):
    if np.isnan(array).any():
        raise ValueError(f"htc_var2p: '{name}' must not contain NULL (NaN) values!")
def check_no_zeros(array, name):
    if (array == 0).any():
        raise ValueError(f"htc_var2p: '{name}' must not contain zeros!")

for param, name in [
    (_y_d, "_y_d"), (_y_d_plus, "_y_d_plus"),
    (_z1_d_s1, "_z1_d_s1"), (_z1_d_s2, "_z1_d_s2"), (_z1_d_plus, "_z1_d_plus"),
    (_pi_star_d, "_pi_star_d"), (_pi1_d, "_pi1_d"),
    (_pi1_d_s1, "_pi1_d_s1"), (_pi_star_d_plus, "_pi_star_d_plus"),
    (_pi2_given1_d_plus, "_pi2_given1_d_plus"),
    (_n1, "_n1"), (_n2, "_n2"), (_gbeta1, "_gbeta1")
]:
    check_not_none(param, name)

y_d = np.array(_y_d)
y_d_plus = np.array(_y_d_plus)
z1_d_s1 = np.array(_z1_d_s1)
z1_d_s2 = np.array(_z1_d_s2)
z1_d_plus = np.array(_z1_d_plus)
pi_star_d = np.array(_pi_star_d)
pi1_d = np.array(_pi1_d)
pi1_d_s1 = np.array(_pi1_d_s1)
pi_star_d_plus = np.array(_pi_star_d_plus)
pi2_given1_d_plus = np.array(_pi2_given1_d_plus)
n1 = np.array(_n1)
n2 = np.array(_n2)
gbeta1 = np.array(_gbeta1)

# --- Prepare sparse matrices and vectors ---
y_d_sparse = csr_matrix(y_d)
y_d_plus_sparse = csr_matrix(y_d_plus)
pi_star_d_plus_flat = np.concatenate(pi_star_d_plus)
pi_star_d_plus_diag = diags(1/pi_star_d_plus_flat, 0, format="csc")
gbeta1_sparse = csc_matrix(gbeta1)

# Mask rows in y_d where all elements in the second dimension are zero for variance due to 1st phase 
y_d_indices = [np.nonzero(row)[0] for row in y_d]
y_d_nonzero = [row[idxs] for row, idxs in zip(y_d, y_d_indices)]
pi_star_d_nonzero = [row[idxs] for row, idxs in zip(pi_star_d, y_d_indices)]
pi1_d_nonzero = [row[idxs] for row, idxs in zip(pi1_d, y_d_indices)]

# Create full vectors (concatenate over strata) for auxiliary estimates in D
z1_d_s2_flat = np.concatenate(z1_d_s2, axis=1)
pi_star_d_flat = np.concatenate(pi_star_d)
z1_d_s1_flat = np.concatenate(z1_d_s1, axis=1)
pi1_d_s1_flat = np.concatenate(pi1_d_s1)

delta_z1 = np.sum(z1_d_s1_flat / pi1_d_s1_flat, axis = 1) - np.sum(z1_d_s2_flat / pi_star_d_flat, axis = 1)
delta_z1_sparse = csr_matrix(delta_z1.reshape(-1, 1))

var_due2first_phase = 0
var_due2second_phase = 0

for j in range(_j):
    # Variance due to the first phase of sampling
    var_due2first_phase += plpy.execute( 
        f"SELECT * FROM htc_variance_phase1("
        f"ARRAY{y_d_nonzero[j].tolist()},"
        f"ARRAY{pi_star_d_nonzero[j].tolist()},"
        f"ARRAY{pi1_d_nonzero[j].tolist()},"
        f"{int(n1[j, 0])}, {int(n2[j, 0])})")[0]['htc_variance_phase1']
    
    z1_d_s2_sparse = csr_matrix(z1_d_s2[j,:,:])
    z1_d_plus_sparse = csc_matrix(z1_d_plus[j, :, :])

    e_d = y_d_sparse[j,:] - (z1_d_s2_sparse.T  @ gbeta1_sparse @ pi_star_d_plus_diag @ y_d_plus_sparse.T).T 
    e_d_plus = y_d_plus_sparse[j,:] - (z1_d_plus_sparse.T @ gbeta1_sparse @ pi_star_d_plus_diag @ y_d_plus_sparse.T).T

    e_d = e_d.toarray().ravel()
    e_d_plus = e_d_plus.toarray().ravel()
    u = (delta_z1_sparse.T @ gbeta1_sparse).toarray().ravel()
    rho = e_d + u * e_d_plus

    # Variance due to the second phase of sampling
    var_due2second_phase += plpy.execute( 
        f"SELECT * FROM htc_variance_phase2("
        f"ARRAY{rho.tolist()},"
        f"ARRAY{pi_star_d_plus[j].tolist()},"
        f"ARRAY{pi2_given1_d_plus[j].tolist()},"
        f"{int(n1[j, 0])}, {int(n2[j, 0])})")[0]['htc_variance_phase2']

var2p = var_due2first_phase + var_due2second_phase
return var2p, var_due2first_phase, var_due2second_phase
$$ LANGUAGE plpython3u;
-- </function>


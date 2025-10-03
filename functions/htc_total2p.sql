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
    _gbeta1 double precision[][][],          -- g-beta1 matrix (j x p1 × n2_d_plus), j corresponds to strata dimension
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
    if array.dtype == object:
        if any(x is None for x in array.flat):
            raise ValueError(f"htc_total2p:'{name}' must not contain NULL (NaN) values!")
        array = array.astype(float)
    if np.isnan(array).any():
        raise ValueError(f"htc_total2p:'{name}' must not contain NULL (NaN) values!")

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
if gbeta1.ndim != 3:
    raise ValueError("htc_total2p: _gbeta1 must be 2D (j x p1 × n2_d_plus)!")

# --- Check consistency in dimension sizes ---
if not all(arr.shape[0] == _j for arr in [
    y_d, y_d_plus, z1_d_s1, z1_d_s2, z1_d_plus,
    pi_star_d, pi1_d, pi1_d_s1, pi_star_d_plus, pi2_given1_d_plus, gbeta1, n1, n2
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
    raise ValueError("htc_total2p: Third dimension (n1_d) of _z1_d_s1 must match second dimentsion of _pi1_d_s1!")
if z1_d_plus.shape[2] != y_d_plus.shape[1]:
    raise ValueError("htc_total2p: Third dimension (n2_d_plus) of _z1_d_plus must match _y_d_plus!")
if gbeta1.shape[2] != y_d_plus.shape[1]:
    raise ValueError("htc_total2p: The third dimension (n2_d_plus) of _gbeta1 must match _y_d_plus!")
if z1_d_plus.shape[1] != z1_d_s1.shape[1] or z1_d_plus.shape[1] != z1_d_s2.shape[1]:
    raise ValueError("htc_total2p: Second dimension (p1) of _z1_d_plus, _z1_d_s1 and _z1_d_s2 must match!")

# -- Check that n1 is not less than the length of the third dimension of _z1_d_s1 for any stratum and auxiliary variable
for j in range(z1_d_s1.shape[0]):
    for p in range(z1_d_s1.shape[1]):
        if n1[j, 0] < z1_d_s1.shape[2]:
            raise ValueError(
                f"htc_total2p: _n1 ({n1[j, 0]}) must not be less than the number of elements in the third dimension of _z1_d_s1 ({z1_d_s1.shape[2]}) for stratum {j+1}, variable {p+1}"
            )

# -- Check that n2 is not less than the length of the third dimension of _z1_d_s2 for any stratum and auxiliary variable
for j in range(z1_d_s2.shape[0]):
    for p in range(z1_d_s2.shape[1]):
        if n2[j, 0] < z1_d_s2.shape[2]:
            raise ValueError(
                f"htc_total2p: _n2 ({n2[j, 0]}) must not be less than the number of elements in the third dimension of _z1_d_s2 ({z1_d_s2.shape[2]}) for stratum {j+1}, variable {p+1}"
            )

# -- Check that the third dimension of z1_d_s1 is not less than the third dimension of z1_d_
for j in range(z1_d_s1.shape[0]):
    for p in range(z1_d_s1.shape[1]):
        if z1_d_s1.shape[2] < z1_d_s2.shape[2]:
            raise ValueError("htc_total2p: The third dimension (n1_d) of _z1_d_s1 must not be less than the third dimension (n2_d) of _z1_d_s2 for any stratum or auxiliary variable!")

# -- Check that for all strata, the number of columns in _y_d is not greater than in _y_d_plus
for j in range(y_d.shape[0]):
    if y_d.shape[1] > y_d_plus.shape[1]:
        raise ValueError(
            f"htc_total2p: The number of columns in _y_d (stratum {j+1}) must not be greater than in _y_d_plus!"
        )

# -- z1_d_s2 vs z1_d_plus (for each stratum and auxiliary variable)
for j in range(z1_d_s2.shape[0]):
    for p in range(z1_d_s2.shape[1]):
        if z1_d_s2.shape[2] > z1_d_plus.shape[2]:
            raise ValueError(
                f"htc_total2p: The third dimension (n2_d={z1_d_s2.shape[2]}) of _z1_d_s2 must not be greater than the third dimension (n2_d_plus={z1_d_plus.shape[2]}) of _z1_d_plus for stratum {j+1}, variable {p+1}"
            )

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

y_d_sparse = csr_matrix(y_d)
y_d_plus_sparse = csr_matrix(y_d_plus)

# create full vectors (concatenate over strata)
y_d_plus_flat = np.concatenate(y_d_plus)
y_d_plus_flat_sparse = csr_matrix(y_d_plus_flat)

pi_star_d_plus_flat = np.concatenate(pi_star_d_plus)
pi_star_d_plus_flat_diag = diags(1/pi_star_d_plus_flat, 0, format="csc")

gbeta1_flat = np.concatenate(gbeta1, axis=1)
gbeta1_flat_sparse = csc_matrix(gbeta1_flat)
delta_z1_sparse = csr_matrix(delta_z1.reshape(-1, 1))  #  reshape to 2D for sparse matrix operations

plpy.notice(f"gbeta1_flat_sparse = {gbeta1_flat_sparse.toarray()}")
plpy.notice(f"pi_star_d_plus_flat_diag = {pi_star_d_plus_flat_diag.toarray()}")
plpy.notice(f"y_d_plus_flat_sparse = {y_d_plus_flat_sparse.toarray()}")

beta = gbeta1_flat_sparse @ pi_star_d_plus_flat_diag @ y_d_plus_flat_sparse.T
plpy.notice(f"beta = {beta.toarray()}")

# Mask rows in y_d where all elements in the second dimension are zero for variance due to 1st phase 
y_d_indices = [np.nonzero(row)[0] for row in y_d]
y_d_nonzero = [row[idxs] for row, idxs in zip(y_d, y_d_indices)]
pi_star_d_nonzero = [row[idxs] for row, idxs in zip(pi_star_d, y_d_indices)]
pi1_d_nonzero = [row[idxs] for row, idxs in zip(pi1_d, y_d_indices)]

# Loop over strata (init)
for j in range(_j):
    total1p = total2p + float(np.sum(y_d_nonzero[j] / pi_star_d_nonzero[j]))
   
    # variance due to the first phase of sampling 
    var_due2first_phase += plpy.execute( 
        f"SELECT * FROM htc_variance_phase1("
        f"ARRAY{y_d_nonzero[j].tolist()},"
        f"ARRAY{pi_star_d_nonzero[j].tolist()},"
        f"ARRAY{pi1_d_nonzero[j].tolist()},"
        f"{int(n1[j, 0])}, {int(n2[j, 0])})")[0]['htc_variance_phase1']
    
    z1_d_s2_sparse = csr_matrix(z1_d_s2[j,:,:]) # must be here sparse suports 2D only
    z1_d_plus_sparse = csc_matrix(z1_d_plus[j, :, :])
    gbeta1_sparse= csc_matrix(gbeta1[j, :, :]) 
    plpy.notice(f"gbeta1_sparse = {gbeta1_sparse.toarray()}")

    #plpy.notice(f"gbeta1_sparse = {gbeta1_sparse.toarray()}")
    
    e_d = y_d_sparse[j,:] - (z1_d_s2_sparse.T  @ beta).T 
    #plpy.notice(f"e_d = {e_d.toarray().ravel()}")

    e_d_plus = y_d_plus_sparse[j,:] - (z1_d_plus_sparse.T @ beta).T
    #plpy.notice(f"e_d_plus = {e_d_plus.toarray().ravel()}")
    
    e_d = e_d.toarray().ravel()
    e_d_plus = e_d_plus.toarray().ravel()
    
    u = (delta_z1_sparse.T @ gbeta1_sparse).toarray().ravel()
    plpy.notice(f"u = {u}")


    # vector multiplication (element-wise)
    rho = e_d + u * e_d_plus
    
    # variance due to the second phase of sampling 
    var_due2second_phase += plpy.execute( 
        f"SELECT * FROM htc_variance_phase2("
        f"ARRAY{rho.tolist()},"
        f"ARRAY{pi_star_d_plus[j].tolist()},"
        f"ARRAY{pi2_given1_d_plus[j].tolist()},"
        f"{int(n1[j, 0])}, {int(n2[j, 0])})")[0]['htc_variance_phase2']

total2p = total1p + float((delta_z1_sparse.T @ gbeta1_flat_sparse @ pi_star_d_plus_flat_diag @ y_d_plus_flat_sparse.T).toarray().item())
total2p_var = var_due2first_phase + var_due2second_phase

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
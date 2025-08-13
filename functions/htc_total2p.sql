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
    OUT total2p double precision,
    OUT var2p double precision,
    OUT var_due2first_phase double precision,
    OUT var_due2second_phase double precision
)
RETURNS record
AS $$
import numpy as np
from scipy.sparse import csr_matrix, csc_matrix, diags

def check_not_none(param, name):
    if param is None:
        raise ValueError(f"htc_total2p: Parameter '{name}' must not be NULL!")
def check_no_nan(array, name):
    if np.isnan(array).any():
        raise ValueError(f"htc_total2p: '{name}' must not contain NULL (NaN) values!")
def check_no_zeros(array, name):
    if (array == 0).any():
        raise ValueError(f"htc_total2p: '{name}' must not contain zeros!")

if _j is None or _j <= 0:
    raise ValueError("htc_total2p: '_j' must be a positive integer and not NULL!")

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

# Convert to numpy arrays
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

for arr, name in [
    (y_d, "_y_d"), (y_d_plus, "_y_d_plus"),
    (z1_d_s1, "_z1_d_s1"), (z1_d_s2, "_z1_d_s2"), (z1_d_plus, "_z1_d_plus"),
    (pi_star_d, "_pi_star_d"), (pi1_d, "_pi1_d"),
    (pi1_d_s1, "_pi1_d_s1"), (pi_star_d_plus, "_pi_star_d_plus"),
    (pi2_given1_d_plus, "_pi2_given1_d_plus"),
    (n1, "_n1"), (n2, "_n2"), (gbeta1, "_gbeta1")
]:
    check_no_nan(arr, name)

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

# --- Compute total2p (not in a loop) ---
y_d_indices = [np.nonzero(row)[0] for row in y_d]
y_d_nonzero = [row[idxs] for row, idxs in zip(y_d, y_d_indices)]
pi_star_d_nonzero = [row[idxs] for row, idxs in zip(pi_star_d, y_d_indices)]
total2p = float(np.sum([np.sum(y_d_nonzero[j] / pi_star_d_nonzero[j]) for j in range(_j)]))

# Regression estimator part
z1_d_s2_flat = np.concatenate(z1_d_s2, axis=1)
pi_star_d_flat = np.concatenate(pi_star_d)
z1_d_s1_flat = np.concatenate(z1_d_s1, axis=1)
pi1_d_s1_flat = np.concatenate(pi1_d_s1, axis=1)
delta_z1 = np.sum(z1_d_s1_flat / pi1_d_s1_flat, axis=1) - np.sum(z1_d_s2_flat / pi_star_d_flat, axis=1)
delta_z1_sparse = csr_matrix(delta_z1.reshape(-1, 1))
y_d_plus_flat = np.concatenate(y_d_plus)
y_d_plus_flat_sparse = csr_matrix(y_d_plus_flat)
pi_star_d_plus_flat = np.concatenate(pi_star_d_plus)
pi_star_d_plus_diag = diags(1/pi_star_d_plus_flat, 0, format="csc")
gbeta1_sparse = csc_matrix(gbeta1)

total2p += float((delta_z1_sparse.T @ gbeta1_sparse @ pi_star_d_plus_diag @ y_d_plus_flat_sparse.T).toarray().item())

# --- Call variance function ---
var2p, var_due2first_phase, var_due2second_phase = plpy.execute(
    f"SELECT * FROM htc_var2p("
    f"{_j},"
    f"ARRAY{_y_d},"
    f"ARRAY{_y_d_plus},"
    f"ARRAY{_z1_d_s1},"
    f"ARRAY{_z1_d_s2},"
    f"ARRAY{_z1_d_plus},"
    f"ARRAY{_pi1_d},"
    f"ARRAY{_pi1_d_s1},"
    f"ARRAY{_pi_star_d},"
    f"ARRAY{_pi_star_d_plus},"
    f"ARRAY{_pi2_given1_d_plus},"
    f"ARRAY{_n1},"
    f"ARRAY{_n2},"
    f"ARRAY{_gbeta1}"
    f")"
)[0].values()

return total2p, var2p, var_due2first_phase, var_due2second_phase
$$ LANGUAGE plpython3u;
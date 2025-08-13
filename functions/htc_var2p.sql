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
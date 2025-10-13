/*
DROP FUNCTION IF EXISTS htc_total2p(
    integer,
    jsonb, jsonb, jsonb, jsonb, jsonb, jsonb, jsonb, jsonb, jsonb, jsonb, jsonb, jsonb, jsonb,
    OUT total2p double precision,
    OUT total2p_var double precision,
    OUT var_due2first_phase double precision,
    OUT var_due2second_phase double precision
);
*/

CREATE OR REPLACE FUNCTION htc_total2p(
    _j integer, -- number of sampling strata (j)
    _y_d_jsonb jsonb, -- j arrays of n2_d[j] (y values for sampled units in second phase, plots outside D use zeroes)
    _y_d_plus_jsonb jsonb, -- j arrays of n2_d_plus[j] (y values for sampled units in second phase, plots outside D+ use zeroes)
    _z1_d_s1_jsonb jsonb, -- j arrays of (p1 × n1_d[j]) (phase 1 auxiliaries for sampled units in first phase, plots outside D use zeroes)
    _z1_d_s2_jsonb jsonb, --  j arrays of (p1 × n2_d[j]) (phase 1 auxiliaries for sampled units in second phase, plots outside D use zeroes)
    _z1_d_plus_jsonb jsonb, -- j arrays of (p1 × n2_d_plus[j]) (phase 1 auxiliaries for sampled units in second phase, plots outside D+ use zeroes)
    _pi1_d_jsonb jsonb, -- j arrays of (1 × n2_d[j]) (inclusion densities for sampled units in second phase)
    _pi1_d_s1_jsonb jsonb, -- j arrays of (1 × n1_d[j]) (inclusion densities for sampled units in first phase)
    _pi_star_d_jsonb jsonb, -- j arrays of (1 × n2_d[j]) (inclusion densities for sampled units in second phase, adjusted for non-response)
    _pi_star_d_plus_jsonb jsonb, -- j arrays of (1 × n2_d_plus[j]) (inclusion densities for sampled units in second phase, adjusted for non-response)
    _pi2_given1_d_plus_jsonb jsonb, -- j arrays of (1 × n2_d_plus[j]) (conditional inclusion probabilities for selection of second phase units, given inclusion in first phase)
    _n1_jsonb jsonb, -- array of shape (j, 1) with numbers of plots in first phase in each stratum
    _n2_jsonb jsonb, -- array of shape (j, 1) with numbers of plots in second phase in each stratum
    _gbeta1_jsonb jsonb, -- j arrays of (p1 × n2_d[j]) (g-beta1 matrices for each stratum, as computed by htc_gbeta)
    OUT total2p double precision,
    OUT total2p_var double precision,
    OUT var_due2first_phase double precision,
    OUT var_due2second_phase double precision
)
RETURNS record
AS $$
import numpy as np
import json
from scipy.sparse import csr_matrix, csc_matrix, diags

# Helper to convert JSONB to list of numpy arrays
def to_list_of_arrays(js, dtype=float):
    return [np.array(x, dtype=dtype) for x in json.loads(js)]

def check_no_nan(arrays, name):
    for arr in arrays:
        if arr is None or (isinstance(arr, np.ndarray) and arr.dtype == object and any(x is None for x in arr.flat)):
            raise ValueError(f"htc_total2p: '{name}' must not contain NULL (NaN) values!")
        if arr is None or np.any(np.isnan(arr)):
            raise ValueError(f"htc_total2p: '{name}' must not contain NULL (NaN) values!")

def check_no_zeros(arrays, name):
    for arr in arrays:
        if (arr == 0).any():
            raise ValueError(f"htc_total2p: '{name}' must not contain zeros!")

def check_lengths(arrays, name, expected=None):
    if expected is not None and len(arrays) != expected:
        raise ValueError(f"htc_total2p: '{name}' must have length {_j} (got {len(arrays)})!")

# Check _j
if _j is None or _j <= 0:
    raise ValueError("htc_total2p: '_j' must be a positive integer and not NULL!")

# Parse all JSONB inputs to lists of numpy arrays
y_d = to_list_of_arrays(_y_d_jsonb)
y_d_plus = to_list_of_arrays(_y_d_plus_jsonb)
z1_d_s1 = to_list_of_arrays(_z1_d_s1_jsonb)
z1_d_s2 = to_list_of_arrays(_z1_d_s2_jsonb)
z1_d_plus = to_list_of_arrays(_z1_d_plus_jsonb)
pi1_d = to_list_of_arrays(_pi1_d_jsonb)
pi1_d_s1 = to_list_of_arrays(_pi1_d_s1_jsonb)
pi_star_d = to_list_of_arrays(_pi_star_d_jsonb)
pi_star_d_plus = to_list_of_arrays(_pi_star_d_plus_jsonb)
pi2_given1_d_plus = to_list_of_arrays(_pi2_given1_d_plus_jsonb)
n1 = np.array(json.loads(_n1_jsonb))
n2 = np.array(json.loads(_n2_jsonb))
gbeta1 = to_list_of_arrays(_gbeta1_jsonb)

# Input checks

# Check lengths and NaNs
for arr, name in [
    (y_d, "_y_d"), (y_d_plus, "_y_d_plus"),
    (z1_d_s1, "_z1_d_s1"), (z1_d_s2, "_z1_d_s2"), (z1_d_plus, "_z1_d_plus"),
    (pi1_d, "_pi1_d"), (pi1_d_s1, "_pi1_d_s1"),
    (pi_star_d, "_pi_star_d"), (pi_star_d_plus, "_pi_star_d_plus"),
    (pi2_given1_d_plus, "_pi2_given1_d_plus"), (gbeta1, "_gbeta1"), (n1, "_n1"), (n2, "_n1") 
]:
    check_lengths(arr, name, expected=_j)
    check_no_nan(arr, name)

for arr, name in [
    (pi1_d, "_pi1_d"), (pi1_d_s1, "_pi1_d_s1"),
    (pi_star_d, "_pi_star_d"), (pi_star_d_plus, "_pi_star_d_plus"),
    (pi2_given1_d_plus, "_pi2_given1_d_plus"),
    (n1, "_n1"), (n2, "_n2")
]:
    check_no_zeros(arr, name)

# Check n1, n2 shapes
if n1.shape != (int(_j), 1):
    raise ValueError("htc_total2p: '_n1' must be shape (_j, 1)!")
if n2.shape != (int(_j), 1):
    raise ValueError("htc_total2p: '_n2' must be shape (_j, 1)!")
    
# Check dimensions of remaining parameters
for j in range(_j):
    if y_d[j].ndim != 1:
        raise ValueError(f"htc_total2p: _y_d[{j}] must be 1-dimensional (shape: ({y_d[j].shape})), got ndim={y_d[j].ndim}!")
    if y_d_plus[j].ndim != 1:
        raise ValueError(f"htc_total2p: _y_d_plus[{j}] must be 1-dimensional (shape: ({y_d_plus[j].shape})), got ndim={y_d_plus[j].ndim}!")
    if pi1_d[j].ndim != 1:
        raise ValueError(f"htc_total2p: _pi1_d[{j}] must be 1-dimensional (shape: ({pi1_d[j].shape})), got ndim={pi1_d[j].ndim}!")
    if pi1_d_s1[j].ndim != 1:
        raise ValueError(f"htc_total2p: _pi1_d_s1[{j}] must be 1-dimensional (shape: ({pi1_d_s1[j].shape})), got ndim={pi1_d_s1[j].ndim}!")
    if pi_star_d[j].ndim != 1:
        raise ValueError(f"htc_total2p: _pi_star_d[{j}] must be 1-dimensional (shape: ({pi_star_d[j].shape})), got ndim={pi_star_d[j].ndim}!")
    if pi_star_d_plus[j].ndim != 1:
        raise ValueError(f"htc_total2p: _pi_star_d_plus[{j}] must be 1-dimensional (shape: ({pi_star_d_plus[j].shape})), got ndim={pi_star_d_plus[j].ndim}!")
    if pi2_given1_d_plus[j].ndim != 1:
        raise ValueError(f"htc_total2p: _pi2_given1_d_plus[{j}] must be 1-dimensional (shape: ({pi2_given1_d_plus[j].shape})), got ndim={pi2_given1_d_plus[j].ndim}!")
    if z1_d_s1[j].ndim != 2:
        raise ValueError(f"htc_total2p: _z1_d_s1[{j}] must be 2-dimensional (shape: ({z1_d_s1[j].shape})), got ndim={z1_d_s1[j].ndim}!")
    if z1_d_s2[j].ndim != 2:
        raise ValueError(f"htc_total2p: _z1_d_s2[{j}] must be 2-dimensional (shape: ({z1_d_s2[j].shape})), got ndim={z1_d_s2[j].ndim}!")
    if z1_d_plus[j].ndim != 2:
        raise ValueError(f"htc_total2p: _z1_d_plus[{j}] must be 2-dimensional (shape: ({z1_d_plus[j].shape})), got ndim={z1_d_plus[j].ndim}!")
    if gbeta1[j].ndim != 2:
        raise ValueError(f"htc_total2p: _gbeta1[{j}] must be 2-dimensional (shape: ({gbeta1[j].shape})), got ndim={gbeta1[j].ndim}!")

# Check consistency of input lengths for each stratum
for j in range(_j):
    if pi1_d[j].shape[0] != n2[j,0]:
        raise ValueError(f"htc_total2p: _pi1_d[{j}].shape[0] must have same length as _n2[{j},0]!")
    if pi1_d[j].shape[0] != y_d[j].shape[0]:
        raise ValueError(f"htc_total2p: _pi1_d[{j}].shape[0] must have same length as _y_d[{j}].shape[0]!")
    if pi1_d[j].shape[0] != z1_d_s2[j].shape[1]:
        raise ValueError(f"htc_total2p: _pi1_d[{j}].shape[0] must have same length as _z1_d_s2[{j}].shape[1]!")
    if pi1_d[j].shape[0] != pi_star_d[j].shape[0]:
        raise ValueError(f"htc_total2p: _pi1_d[{j}].shape[0] must have same length as _pi_star_d[{j}].shape[0]!")

    if pi1_d_s1[j].shape[0] != n1[j,0]:
        raise ValueError(f"htc_total2p: _pi1_d_s1[{j}].shape[0] must have same length as _n1[{j},0]!")
    if pi1_d_s1[j].shape[0] != z1_d_s1[j].shape[1]:
        raise ValueError(f"htc_total2p: _pi1_d_s1[{j}].shape[0] must have same length as _z1_d_s1[{j}].shape[1]!")
    
    if pi_star_d_plus[j].shape[0] != y_d_plus[j].shape[0]:
        raise ValueError(f"htc_total2p: _pi_star_d_plus[{j}].shape[0] must have same length as _y_d_plus[{j}].shape[0]!")
    if pi_star_d_plus[j].shape[0] != z1_d_plus[j].shape[1]:
        raise ValueError(f"htc_total2p: _pi_star_d_plus[{j}].shape[0] must have same length as _z1_d_plus[{j}].shape[1]!")
    if pi_star_d_plus[j].shape[0] != pi2_given1_d_plus[j].shape[0]:
        raise ValueError(f"htc_total2p: _pi_star_d_plus[{j}].shape[0] must have same length as _pi2_given1_d_plus[{j}].shape[0]!")
    if pi_star_d_plus[j].shape[0] != gbeta1[j].shape[1]:
        raise ValueError(f"htc_total2p: _pi_star_d_plus[{j}].shape[0] must have same length as gebeta1[{j}].shape[1]!")

    if z1_d_s1[j].shape[0] != z1_d_s2[j].shape[0]:
        raise ValueError(f"htc_total2p: z1_d_s1[{j}].shape[0] must have the same length (p1) as z1_d_s2[{j}].shape[0]!")
        
    if z1_d_s1[j].shape[0] != z1_d_plus[j].shape[0]:
        raise ValueError(f"htc_total2p: z1_d_s1[{j}].shape[0] must have the same length (p1) as z1_d_plus[{j}].shape[0]!")

    if z1_d_s1[j].shape[0] != gbeta1[j].shape[0]:
        raise ValueError(f"htc_total2p: z1_d_s1[{j}].shape[0] must have the same length (p1) as gbeta1[{j}].shape[0]!")

    if n1[j,0] < n2[j,0]:
        raise ValueError(f"htc_total2p: _n1[{j},0] must not be less than _n2[{j},0]!")

# Flatten arrays across strata for global calculations
y_d_plus_flat = np.concatenate(y_d_plus)
pi_star_d_plus_flat = np.concatenate(pi_star_d_plus)
gbeta1_flat = np.concatenate(gbeta1, axis=1)

y_d_plus_flat_sparse = csr_matrix(y_d_plus_flat)
pi_star_d_plus_flat_diag = diags(1/pi_star_d_plus_flat, 0, format="csc")
gbeta1_flat_sparse = csc_matrix(gbeta1_flat)

# Calculate global beta parameter
beta = gbeta1_flat_sparse @ pi_star_d_plus_flat_diag @ y_d_plus_flat_sparse.T

# Calculate delta_z1 (difference between single-phase estimates of auxiliary vectors)
z1_d_s2_flat = np.concatenate([z1_d_s2[j] for j in range(_j)], axis=1)
pi_star_d_flat = np.concatenate([pi_star_d[j] for j in range(_j)])
z1_d_s1_flat = np.concatenate([z1_d_s1[j] for j in range(_j)], axis=1)
pi1_d_s1_flat = np.concatenate([pi1_d_s1[j] for j in range(_j)])

delta_z1 = np.sum(z1_d_s1_flat / pi1_d_s1_flat, axis=1) - np.sum(z1_d_s2_flat / pi_star_d_flat, axis=1)
delta_z1_sparse = csr_matrix(delta_z1.reshape(-1, 1))

# Initialize output variables
total1p = 0
total2p = 0
total2p_var = 0
var_due2first_phase = 0
var_due2second_phase = 0

# Mask zero rows in y_d for variance due to first phase
y_d_indices = [np.nonzero(row)[0] for row in y_d]
y_d_nonzero = [row[idxs] for row, idxs in zip(y_d, y_d_indices)]
pi_star_d_nonzero = [row[idxs] for row, idxs in zip(pi_star_d, y_d_indices)]
pi1_d_nonzero = [row[idxs] for row, idxs in zip(pi1_d, y_d_indices)]

# Main loop over strata
for j in range(_j):
    total1p = total2p + float(np.sum(y_d_nonzero[j] / pi_star_d_nonzero[j]))
    # Variance due to the first phase of sampling
    var_due2first_phase += plpy.execute(
        f"SELECT * FROM htc_variance_phase1("
        f"ARRAY{y_d_nonzero[j].tolist()},"
        f"ARRAY{pi_star_d_nonzero[j].tolist()},"
        f"ARRAY{pi1_d_nonzero[j].tolist()},"
        f"{int(n1[j, 0])}, {int(n2[j, 0])})")[0]['htc_variance_phase1']

    z1_d_s2_sparse = csr_matrix(z1_d_s2[j])
    z1_d_plus_sparse = csc_matrix(z1_d_plus[j])
    gbeta1_sparse = csc_matrix(gbeta1[j]) # using just part of gbeta1 corresponding to stratum so u and rho can be computed  with the right dimensionality 

    e_d = csr_matrix(y_d[j]) - (z1_d_s2_sparse.T @ beta).T
    e_d_plus = csr_matrix(y_d_plus[j]) - (z1_d_plus_sparse.T @ beta).T

    e_d = e_d.toarray().ravel()
    e_d_plus = e_d_plus.toarray().ravel()

    u = (delta_z1_sparse.T @ gbeta1_sparse).toarray().ravel()
    if u.size == 1: # if there is only one element in u (one single point in stratum and one single auxiliary) then make u a scalar, because e_d_plus is scalar too
        u = u[0]
    # Element-wise vector multiplication
    rho = e_d + u * e_d_plus

    # Variance due to the second phase of sampling
    var_due2second_phase += plpy.execute(
        f"SELECT * FROM htc_variance_phase2("
        f"ARRAY{rho.tolist()},"
        f"ARRAY{pi_star_d_plus[j].tolist()},"
        f"ARRAY{pi2_given1_d_plus[j].tolist()},"
        f"{int(n1[j, 0])}, {int(n2[j, 0])})")[0]['htc_variance_phase2']

# Final total and variance calculation
total2p = total1p + float((delta_z1_sparse.T @ gbeta1_flat_sparse @ pi_star_d_plus_flat_diag @ y_d_plus_flat_sparse.T).toarray().item())
total2p_var = var_due2first_phase + var_due2second_phase

return total2p, total2p_var, var_due2first_phase, var_due2second_phase
$$ LANGUAGE plpython3u;

COMMENT ON FUNCTION htc_total2p(
    integer,
    jsonb, jsonb, jsonb, jsonb, jsonb, 
    jsonb, jsonb, jsonb, jsonb, jsonb,
    jsonb, jsonb, jsonb
)
IS 'Computes the two-phase total and its variance using the two-phase GREG estimator without exhaustive auxiliaries.';
--
-- Copyright 2017, 2022 ÚHÚL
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

-- <function name="htc_total2p" schema="" src="functions/htc_total2p.sql">
--
-- Copyright 2017, 2022 ÚHÚL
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

DROP FUNCTION htc_total2p(
    double precision[],      
    double precision[],      
    double precision[],      
    double precision[][],    
    double precision[][],    
    double precision[][],    
    double precision[],      
    double precision[]); 

CREATE OR REPLACE FUNCTION htc_total2p(
    _Y_D double precision[],
    _pi_star double precision[],
    _Y_D_plus double precision[],
    _z_d_1_s1 double precision[][],
    _z_d_1_s2 double precision[][],
    _G_beta_1 double precision[][],
    _pi_star_plus double precision[],
    _pi1 double precision[]
)
RETURNS double precision
AS $$
    import numpy as np
    from scipy.sparse import csr_matrix, diags

    # read inputs
    y_d = np.array(args[0])                        # (n2,)
    pi_star = np.array(args[1])                    # (n2,)
    y_d_plus = np.array(args[2])                   # (n_plus,)
    z_s1 = np.array(args[3]).T                     # (p1, n1)
    z_s2 = np.array(args[4]).T                     # (p1, n2)
    g_beta = np.array(args[5]).T                   # (p1, n_plus)
    pi_star_plus = np.array(args[6])               # (n_plus,)
    pi1 = np.array(args[7])                        # (n1,)

    # calculation of 2p GREG
    return (
        np.sum(y_d / pi_star)
        +
        ((z_s1 / pi1).sum(axis=1) - (z_s2 / pi_star).sum(axis=1)) @
        (g_beta @ diags(1.0 / pi_star_plus) @ csr_matrix(y_d_plus).T).flatten()
    ).item()
$$ LANGUAGE plpython3u;

COMMENT ON FUNCTION htc_total2p(
    double precision[],      
    double precision[],      
    double precision[],      
    double precision[][],    
    double precision[][],    
    double precision[][],    
    double precision[],      
    double precision[]) 
 IS 'Function that implements two-phase regression estimator without exhaustive auxiliaries according to Deliverable D2.3 of EU PathFinder project (Adolt, 2025).';

/*
SELECT * FROM total2p(
	ARRAY[1,2,3,4,5,6,7,8,9,10],
	ARRAY[1,1,1,1,1,1,1,1,1,1],
	ARRAY[1,2,3,4,5,6,7,8,9,10],
	ARRAY[
			ARRAY[1.1], 
			ARRAY[1], 
			ARRAY[1.9], 
			ARRAY[1.8], 
			ARRAY[3], 
			ARRAY[3.05], 
			ARRAY[4], 
			ARRAY[3.8], 
			ARRAY[4.9], 
			ARRAY[5.3], 
			ARRAY[5.95], 
			ARRAY[6.1], 
			ARRAY[7.1], 
			ARRAY[6.85], 
			ARRAY[8], 
			ARRAY[8.3], 
			ARRAY[8.87], 
			ARRAY[8.9], 
			ARRAY[9.9], 
			ARRAY[10.1]
	],
	ARRAY[
			ARRAY[1.1], 
		    ARRAY[1.9], 
			ARRAY[3], 
			ARRAY[4], 
			ARRAY[4.9], 
			ARRAY[5.95], 
			ARRAY[6.85], 
			ARRAY[8.3], 
			ARRAY[8.87], 
			ARRAY[9.9] 
	],
	ARRAY[0.002881604, 0.004977315, 0.007858919, 0.01047856, 0.01283623, 0.01558686, 0.01794453, 0.02174301, 0.0232362, 0.02593443],
	ARRAY[1,1,1,1,1,1,1,1,1,1],
	ARRAY[2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2]
); 
*/


-- </function>

-- <function name="htc_total2p_variance_phase1" schema="" src="functions/htc_total2p_variance_phase1.sql">
--
-- Copyright 2017, 2025 ÚHÚL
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
CREATE FUNCTION htc_total2p_variance_phase1(
    y double precision[],
    pi_star double precision[],
    pi1 double precision[],
    n1 integer,
    n2 integer
)
RETURNS double precision
AS 'MODULE_PATHNAME', 'htc_total2p_variance_phase1'
LANGUAGE C STRICT;
-- </function>

-- <function name="htc_total2p_variance_phase2" schema="" src="functions/htc_total2p_variance_phase2.sql">
--
-- Copyright 2017, 2025 ÚHÚL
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

CREATE FUNCTION htc_total2p_variance_phase2(
    rho double precision[],
    pi_star double precision[],
    pi2_given1 double precision[],
    n1 integer,
    n2 integer
)
RETURNS double precision
AS 'MODULE_PATHNAME', 'htc_total2p_variance_phase2'
LANGUAGE C STRICT;
-- </function>

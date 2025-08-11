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
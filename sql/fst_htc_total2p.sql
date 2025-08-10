-- invalid inputs

-- zero in _pi_star
SELECT * FROM htc_total2p(
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D_plus
	ARRAY[						 -- z_d_1_s1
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
	ARRAY[						 -- z_d_1_s2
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
	ARRAY[0.002881604, 0.004977315, 0.007858919, 0.01047856, 0.01283623, 0.01558686, 0.01794453, 0.02174301, 0.0232362, 0.02593443], -- _G_beta_1
	ARRAY[0,1,1,1,1,1,1,1,1,1],  -- _pi_star
	ARRAY[1,1,1,1,1,1,1,1,1,1], -- _pi_star_plus
	ARRAY[2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2] -- _pi1
); 

-- zero in _pi_star_plus
SELECT * FROM htc_total2p(
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D_plus
	ARRAY[						 -- z_d_1_s1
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
	ARRAY[						 -- z_d_1_s2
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
	ARRAY[0.002881604, 0.004977315, 0.007858919, 0.01047856, 0.01283623, 0.01558686, 0.01794453, 0.02174301, 0.0232362, 0.02593443], -- _G_beta_1
	ARRAY[1,1,1,1,1,1,1,1,1,1],  -- _pi_star
	ARRAY[0,1,1,1,1,1,1,1,1,1], -- _pi_star_plus
	ARRAY[2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2] -- _pi1
); 

-- zero in _pi1
SELECT * FROM htc_total2p(
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D_plus
	ARRAY[						 -- z_d_1_s1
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
	ARRAY[						 -- z_d_1_s2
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
	ARRAY[0.002881604, 0.004977315, 0.007858919, 0.01047856, 0.01283623, 0.01558686, 0.01794453, 0.02174301, 0.0232362, 0.02593443], -- _G_beta_1
	ARRAY[1,1,1,1,1,1,1,1,1,1],  -- _pi_star
	ARRAY[1,1,1,1,1,1,1,1,1,1], -- _pi_star_plus
	ARRAY[2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,0] -- _pi1
); 

-- different lenght of _Y_D and pi_star
SELECT * FROM htc_total2p(
	ARRAY[1,2,3,4,5,6,7,8,9], -- _Y_D
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D_plus
	ARRAY[						 -- z_d_1_s1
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
	ARRAY[						 -- z_d_1_s2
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
	ARRAY[0.002881604, 0.004977315, 0.007858919, 0.01047856, 0.01283623, 0.01558686, 0.01794453, 0.02174301, 0.0232362, 0.02593443], -- _G_beta_1
	ARRAY[1,1,1,1,1,1,1,1,1,1],  -- _pi_star
	ARRAY[1,1,1,1,1,1,1,1,1,1], -- _pi_star_plus
	ARRAY[2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2] -- _pi1
); 

-- different lenght of _Y_D and pi_star_plus
SELECT * FROM htc_total2p(
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D_plus
	ARRAY[						 -- z_d_1_s1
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
	ARRAY[						 -- z_d_1_s2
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
	ARRAY[0.002881604, 0.004977315, 0.007858919, 0.01047856, 0.01283623, 0.01558686, 0.01794453, 0.02174301, 0.0232362, 0.02593443], -- _G_beta_1
	ARRAY[1,1,1,1,1,1,1,1,1,1],  -- _pi_star
	ARRAY[0,1,1,1,1,1,1,1,1,1,1], -- _pi_star_plus
	ARRAY[2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2] -- _pi1
); 


-- different lenght of _z_s2 dimension not matching y_d and pi_star
SELECT * FROM htc_total2p(
	ARRAY[1,2,3,4,5,6,7,8,9], -- _Y_D
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D_plus
	ARRAY[						 -- z_d_1_s1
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
	ARRAY[						 -- z_d_1_s2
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
	ARRAY[0.002881604, 0.004977315, 0.007858919, 0.01047856, 0.01283623, 0.01558686, 0.01794453, 0.02174301, 0.0232362, 0.02593443], -- _G_beta_1
	ARRAY[1,1,1,1,1,1,1,1,1],  -- _pi_star
	ARRAY[0,1,1,1,1,1,1,1,1,1], -- _pi_star_plus
	ARRAY[2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2] -- _pi1
); 


-- valid input
SELECT * FROM htc_total2p(
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D
	ARRAY[1,2,3,4,5,6,7,8,9,10], -- _Y_D_plus
	ARRAY[						 -- z_d_1_s1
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
	ARRAY[						 -- z_d_1_s2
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
	ARRAY[0.002881604, 0.004977315, 0.007858919, 0.01047856, 0.01283623, 0.01558686, 0.01794453, 0.02174301, 0.0232362, 0.02593443], -- _G_beta_1
	ARRAY[1,1,1,1,1,1,1,1,1,1],  -- _pi_star
	ARRAY[1,1,1,1,1,1,1,1,1,1], -- _pi_star_plus
	ARRAY[2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2] -- _pi1
); 



-- one valid estimate
SELECT * FROM htc_total2p(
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
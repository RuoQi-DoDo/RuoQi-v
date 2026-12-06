module test

import common.auth.access_token
import os

fn test_jwt_algorithm() !access_token.JwtAlgorithm {
	return access_token.new_eddsa_algorithm_from_files(os.join_path(@DIR, 'testdata', 'eddsa_private.key'),
		os.join_path(@DIR, 'testdata', 'eddsa_public.key'))
}

fn test_wrong_jwt_algorithm() !access_token.JwtAlgorithm {
	return access_token.new_eddsa_algorithm_from_files(os.join_path(@DIR, 'testdata',
		'eddsa_wrong_private.key'), os.join_path(@DIR, 'testdata', 'eddsa_wrong_public.key'))
}

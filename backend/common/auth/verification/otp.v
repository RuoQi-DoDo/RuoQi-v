module verification

import crypto.rand as crypto_rand

const otp_ttl_seconds = 120
const otp_code_length = 5

// generate_otp creates a signed stateless token bound to the OTP answer.
pub fn (mut service Service) generate_otp() !(string, string) {
	code := random_numeric_code(otp_code_length)!
	token := service.issue(.otp, code, otp_ttl_seconds)!
	return token, code
}

// verify_otp validates the signed token and consumes its nonce on success.
pub fn (mut service Service) verify_otp(token string, code string) bool {
	return service.verify(token, .otp, code)
}

fn random_numeric_code(length int) !string {
	mut code := ''
	for code.len < length {
		value := crypto_rand.bytes(1)![0]
		// Reject the biased tail so every digit has an equal probability.
		if value >= 250 {
			continue
		}
		code += (value % 10).str()
	}
	return code
}

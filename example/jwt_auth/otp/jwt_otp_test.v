module otp

fn test_otp_generate() {
	token, otp_code := otp_generate()
	dump(token)
	dump(otp_code)
	assert token != ''
	assert typeof(token).name == 'string'
	assert typeof(token).name.len > 0
}

fn test_otp_verify() {
	token_otp, otp := otp_generate()
	// token := 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCIsImN0eSI6IiJ9.eyJpc3MiOiJ2LWFkbWluIiwic3ViIjoiY2FwdGNoYSIsIm5iZiI6MTc0OTEyMTYzNCwiZXhwIjozODEyOTEzNDM0LCJpYXQiOjE3NDkxMjE2MzQsImp0aSI6Ijc0NGViMmE0LTk4MDEtNGMwMC05MmNlLTgxNTExZWRiOThlNiIsInJvbGVzIjpbXSwidGVhbV9pZCI6IiIsImFwcF9pZCI6IiIsInBvcnRhbF9pZCI6IiIsImNsaWVudF9pcCI6IiIsImRldmljZV9pZCI6IiIsImNhcHRjaGFfb3B0IjoiMTAwMDAifQ.AyOmQxTZF4vp5plPtrsehqoiF6TNi-B40afeJkfrrrY'
	// otp_code := '10000'
	verify := otp_verify(token_otp, otp)
	assert verify == true
}

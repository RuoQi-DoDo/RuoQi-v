module iam_token

import time
import rand
import model { Context }
import common.auth.access_token
import common.auth.realm as auth_realm

pub fn generate_iam_token(mut ctx Context, user_id string, username string, login_ip string, device_id string, realm string) !string {
	normalized_realm := auth_realm.normalize(realm)
	if !auth_realm.is_valid(normalized_realm) {
		return error('invalid account realm')
	}
	payload := access_token.AuthPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: user_id
			exp: time.now().add_days(30).unix()
			nbf: time.now().unix()
			iat: time.now().unix()
			jti: rand.uuid_v4()
		}
		client_ip:   login_ip
		device_id:   device_id
		realm:       normalized_realm
	}
	algorithm := ctx.jwt_algorithm()!
	return access_token.generate(algorithm, payload)
}

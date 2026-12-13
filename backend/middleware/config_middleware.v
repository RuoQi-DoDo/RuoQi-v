module middleware

import veb
import model { Context }
import config
import common.auth.access_token
import common.auth.verification

// 配置中间件 - 将全局配置注入请求上下文
pub fn config_middle(conf &config.GlobalConfig, jwt_algorithm ?&access_token.JwtAlgorithm, verification_service ?&verification.Service) veb.MiddlewareOptions[Context] {
	return veb.MiddlewareOptions[Context]{
		handler: fn [conf, jwt_algorithm, verification_service] (mut ctx Context) bool {
			ctx.config = conf
			ctx.jwt_alg = jwt_algorithm
			ctx.verification_tokens = verification_service
			return true
		}
	}
}

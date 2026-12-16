module iam_api

import model { App, Context }
import veb
import log
import common.api

pub struct Iam {
	App
}

@[veb.OpenApiTagProvider]
fn (app &Iam) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'iam.root'
			summary:     'IAM 入口'
			description: '身份服务根路由。'
			parent:      'iam'
		},
	]
}

@[description: 'IAM 服务入口。']
@[veb.OpenApiSummary('IAM 服务入口')]
@['/'; get; post; veb.OpenApi('index_metadata')]
fn (app &Iam) index(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	return ctx.json(api.json_success(data: 'iam api success'))
}

fn (app &Iam) index_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[string](envelope: 'data')!
}

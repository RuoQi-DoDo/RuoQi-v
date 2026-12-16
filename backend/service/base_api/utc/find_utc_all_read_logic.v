module utc

import veb
import log
import model { Context }
import common.api

@[description: '只读查询 UTC 时区偏移。']
@[veb.OpenApiSummary('只读查询 UTC 时区偏移')]
@['/all'; get; veb.OpenApi('find_utc_all_read_metadata')]
pub fn (app &UtcRead) find_utc_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_utc_all_usecase(mut ctx) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &UtcRead) find_utc_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[UtcListResp](envelope: 'data')!
}

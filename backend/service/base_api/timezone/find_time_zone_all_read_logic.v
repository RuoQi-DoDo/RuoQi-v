module timezone

import common.api
import log
import model { Context }
import veb

@[description: '只读查询当前时区渠道与时区数据库。']
@[veb.OpenApiSummary('只读查询时区数据库')]
@['/all'; get; veb.OpenApi('find_time_zone_all_read_metadata')]
pub fn (app &TimeZoneRead) find_time_zone_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_time_zone_all_usecase(mut ctx) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TimeZoneRead) find_time_zone_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[TimeZoneListResp](envelope: 'data')!
}

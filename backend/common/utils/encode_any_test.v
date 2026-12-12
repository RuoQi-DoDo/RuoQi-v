module utils

import log
import json2 as json

fn test_encode_any() {
	log.info('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	mut req_params := map[string]Any{}
	mut offer_detail_param := map[string]Any{}

	req_params['access_token'] = '9b4305e9-2c5a-4711-8399-0caefda516f4'
	offer_detail_param['offerId'] = '46369207'
	offer_detail_param['countrt'] = 'en'
	req_params['offerDetailParam'] = offer_detail_param

	json_str := encode_any(req_params).json_str()
	json_map := json.decode[json.Any](json_str) or {
		eprintln('Failed to decode JSON')
		return
	}.as_map()

	log.info(json_str)

	access_token := json_map['access_token'] or { panic('missing access_token') }
	assert access_token.str() == '9b4305e9-2c5a-4711-8399-0caefda516f4'

	offer_detail_value := json_map['offerDetailParam'] or { panic('missing offerDetailParam') }
	offer_detail := offer_detail_value.as_map()
	offer_id := offer_detail['offerId'] or { panic('missing offerId') }
	country := offer_detail['countrt'] or { panic('missing countrt') }
	assert offer_id.str() == '46369207'
	assert country.str() == 'en'
}

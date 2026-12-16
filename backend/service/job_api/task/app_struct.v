module task

import model { App }
import veb

pub struct Task {
	App
}

@[veb.OpenApiTagProvider]
fn (app &Task) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'job.task'
			summary:     '任务'
			description: '定时任务配置。'
			parent:      'job'
		},
	]
}

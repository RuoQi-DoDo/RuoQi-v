module tasklog

import model { App }
import veb

pub struct TaskLog {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TaskLog) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'job.task_log'
			summary:     '任务日志'
			description: '定时任务执行记录。'
			parent:      'job'
		},
	]
}

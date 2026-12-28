module timezone

import compress.gzip
import net.http
import os
import rand
import time

const iana_source_code = 'iana_tzdb'
const iana_source_id = '00000000-0000-0000-0000-000000000301'
const iana_source_name = 'IANA Time Zone Database'
const iana_homepage = 'https://www.iana.org/time-zones'
const iana_data_url = 'https://data.iana.org/time-zones/tzdata-latest.tar.gz'
const max_iana_archive_bytes = 5 * 1024 * 1024
const max_iana_uncompressed_bytes = 24 * 1024 * 1024
const max_iana_file_bytes = 6 * 1024 * 1024

const zic_source_files = [
	'africa',
	'antarctica',
	'asia',
	'australasia',
	'europe',
	'northamerica',
	'southamerica',
	'etcetera',
	'backward',
	'factory',
]

const iana_archive_files = [
	'version',
	'zone1970.tab',
	'zone.tab',
	'africa',
	'antarctica',
	'asia',
	'australasia',
	'europe',
	'northamerica',
	'southamerica',
	'etcetera',
	'backward',
	'factory',
]

const seconds_per_minute = 60
const seconds_per_hour = 60 * seconds_per_minute
const seconds_per_day = 24 * seconds_per_hour

struct IanaArchive {
	version string
	files   map[string][]u8
}

struct ZoneDescriptor {
	zone_id string
}

struct SyncZoneSnapshot {
	zone_id        string
	offset_seconds int
	is_dst         bool
}

struct IanaSnapshot {
	version    string
	fetched_at time.Time
	zones      []SyncZoneSnapshot
}

struct TzifHeader {
	version   u8
	ttisgmt   int
	ttisstd   int
	leap      int
	time      int
	typ       int
	character int
}

struct TzifZone {
	offset int
	is_dst bool
	abbr   string
}

enum PosixRuleKind {
	month_week_day
	julian_no_leap
	day_of_year
}

enum PosixTimeBasis {
	wall
	standard
	utc
}

struct PosixRule {
	kind    PosixRuleKind
	month   int
	week    int
	weekday int
	day     int
	seconds int
	basis   PosixTimeBasis
}

struct PosixZoneRule {
	std_name   string
	std_offset int
	dst_name   string
	dst_offset int
	start      PosixRule
	end        PosixRule
	has_dst    bool
}

fn iana_data_url_from_env() string {
	return os.getenv_opt('RUIQI_IANA_TZDATA_URL') or { iana_data_url }
}

fn download_iana_archive(url string) ![]u8 {
	resp := http.fetch(
		method:             .get
		url:                url
		user_agent:         'RuoQi-v/0.5 (+https://www.iana.org/time-zones)'
		read_timeout:       i64(25 * time.second)
		max_retries:        1
		stop_copying_limit: i64(max_iana_archive_bytes + 1)
	) or { return error('下载 IANA tzdata 失败：${err}') }

	if resp.status_code != 200 {
		return error('下载 IANA tzdata 失败：HTTP ${resp.status_code}')
	}
	body := resp.body.bytes()
	if body.len == 0 {
		return error('IANA tzdata 响应为空')
	}
	if body.len > max_iana_archive_bytes {
		return error('IANA tzdata 超过允许的最大体积')
	}
	return body
}

fn decode_iana_archive(compressed []u8) !IanaArchive {
	expanded := gzip.decompress_bounded(compressed, max_iana_uncompressed_bytes) or {
		return error('解压 IANA tzdata 失败：${err}')
	}
	files := parse_ustar_files(expanded)!

	version_bytes := files['version'] or { return error('IANA tzdata 缺少 version 文件') }
	mut version := bytes_to_text(version_bytes).trim_space()
	if version.contains('\n') {
		version = version.split('\n')[0].trim_space()
	}
	if version == '' || version.len > 32 {
		return error('IANA tzdata 版本号无效')
	}

	for name in zic_source_files {
		if name !in files {
			return error('IANA tzdata 缺少 ${name} 文件')
		}
	}
	if 'zone1970.tab' !in files {
		return error('IANA tzdata 缺少 zone1970.tab 文件')
	}
	return IanaArchive{
		version: version
		files:   files
	}
}

fn parse_ustar_files(data []u8) !map[string][]u8 {
	mut files := map[string][]u8{}
	mut pos := 0
	for pos + 512 <= data.len {
		header := data[pos..pos + 512]
		if header_is_empty(header) {
			break
		}
		name := c_bytes_to_text(header, 0, 100)
		prefix := c_bytes_to_text(header, 345, 155)
		full_name := if prefix == '' { name } else { '${prefix}/${name}' }
		size := parse_tar_octal(c_bytes_to_text(header, 124, 12))!
		if size > max_iana_file_bytes {
			return error('IANA tzdata 文件 ${full_name} 体积异常')
		}
		data_start := pos + 512
		if data_start > data.len || size > data.len - data_start {
			return error('IANA tzdata 归档被截断')
		}
		data_end := data_start + size
		base_name := normalized_tar_basename(full_name)
		if base_name in iana_archive_files {
			files[base_name] = data[data_start..data_end].clone()
		}
		padded_size := ((size + 511) / 512) * 512
		pos = data_start + padded_size
	}
	return files
}

fn header_is_empty(header []u8) bool {
	for value in header {
		if value != 0 {
			return false
		}
	}
	return true
}

fn c_bytes_to_text(data []u8, start int, max_len int) string {
	mut end := start
	mut limit := start + max_len
	if limit > data.len {
		limit = data.len
	}
	for end < limit && data[end] != 0 {
		end++
	}
	return data[start..end].bytestr()
}

fn bytes_to_text(data []u8) string {
	mut end := data.len
	for end > 0 && data[end - 1] == 0 {
		end--
	}
	return data[..end].bytestr()
}

fn parse_tar_octal(raw string) !int {
	mut value := 0
	mut has_digit := false
	for byte_value in raw.bytes() {
		if byte_value == 0 || byte_value == ` ` {
			if has_digit {
				break
			}
			continue
		}
		if byte_value < `0` || byte_value > `7` {
			return error('IANA tzdata 包含无效的 tar 文件大小')
		}
		has_digit = true
		value = value * 8 + int(byte_value - `0`)
	}
	if !has_digit {
		return error('IANA tzdata tar 文件大小为空')
	}
	return value
}

fn normalized_tar_basename(path string) string {
	mut name := path.trim_space()
	for name.starts_with('./') {
		name = name[2..]
	}
	parts := name.split('/')
	return parts[parts.len - 1]
}

fn parse_zone1970_descriptors(text string) []ZoneDescriptor {
	mut descriptors := []ZoneDescriptor{}
	mut seen := map[string]bool{}
	for line in text.split_into_lines() {
		trimmed := line.trim_space()
		if trimmed == '' || trimmed.starts_with('#') {
			continue
		}
		columns := line.split('\t')
		if columns.len < 3 {
			continue
		}
		zone_id := columns[2].trim_space()
		if !is_safe_zone_id(zone_id) || zone_id in seen {
			continue
		}
		seen[zone_id] = true
		descriptors << ZoneDescriptor{
			zone_id: zone_id
		}
	}
	if !('UTC' in seen) {
		descriptors << ZoneDescriptor{
			zone_id: 'UTC'
		}
	}
	descriptors.sort(a.zone_id < b.zone_id)
	return descriptors
}

fn is_safe_zone_id(zone_id string) bool {
	if zone_id == '' || zone_id.starts_with('/') || zone_id.contains('..')
		|| zone_id.contains('\\') {
		return false
	}
	return true
}

fn find_zic_path() !string {
	override := os.getenv_opt('RUIQI_ZIC_PATH') or { '' }
	mut candidates := []string{}
	if override != '' {
		candidates << override
	}
	for candidate in ['/usr/sbin/zic', '/sbin/zic', '/usr/bin/zic', 'zic'] {
		candidates << candidate
	}
	for candidate in candidates {
		if candidate != 'zic' && os.exists(candidate) {
			return candidate
		}
	}
	// 最后让 PATH 解析 zic；若不存在，进程会返回非零退出码并带出明确错误。
	return 'zic'
}

fn compile_iana_snapshot(archive IanaArchive, now time.Time) !IanaSnapshot {
	descriptors := parse_zone1970_descriptors(bytes_to_text(archive.files['zone1970.tab']))
	if descriptors.len == 0 {
		return error('IANA zone1970.tab 未包含可用时区')
	}

	tmp_dir := os.join_path(os.vtmp_dir(), 'ruoqi-tzdb-${os.getpid()}-${rand.uuid_v7()}')
	out_dir := os.join_path(tmp_dir, 'zoneinfo')
	os.mkdir_all(out_dir)!
	defer {
		os.rmdir_all(tmp_dir) or {}
	}

	mut source_paths := []string{}
	for name in zic_source_files {
		path := os.join_path(tmp_dir, name)
		os.write_file(path, bytes_to_text(archive.files[name]))!
		source_paths << path
	}

	zic_path := find_zic_path()!
	mut args := [zic_path, '-d', out_dir, '-b', 'fat']
	for source_path in source_paths {
		args << source_path
	}
	result := os.exec(args)
	if result.exit_code != 0 {
		output := result.output.trim_space()
		return error('zic 编译 IANA tzdata 失败（exit ${result.exit_code}）：${output}')
	}

	mut zones := []SyncZoneSnapshot{cap: descriptors.len}
	now_unix := now.unix()
	for descriptor in descriptors {
		path := os.join_path(out_dir, descriptor.zone_id)
		tzif := os.read_bytes(path) or {
			return error('读取编译后的时区 ${descriptor.zone_id} 失败：${err}')
		}
		zone := tzif_zone_at(tzif, now_unix) or {
			return error('解析时区 ${descriptor.zone_id} 失败：${err}')
		}
		zones << SyncZoneSnapshot{
			zone_id:        descriptor.zone_id
			offset_seconds: zone.offset
			is_dst:         zone.is_dst
		}
	}

	return IanaSnapshot{
		version:    archive.version
		fetched_at: now
		zones:      zones
	}
}

fn parse_iana_snapshot_from_bytes(compressed []u8, now time.Time) !IanaSnapshot {
	archive := decode_iana_archive(compressed)!
	return compile_iana_snapshot(archive, now)
}

fn tzif_zone_at(data []u8, unix_time i64) !TzifZone {
	header := read_tzif_header(data, 0)!
	mut pos := 44
	if header.version in [`2`, `3`, `4`] {
		first_size := tzif_data_size(header, 4)!
		if pos > data.len || first_size > data.len - pos {
			return error('TZif 数据被截断')
		}
		pos += first_size
		header2 := read_tzif_header(data, pos)!
		pos += 44
		return parse_tzif_block(data, pos, header2, 8, unix_time)
	}
	return parse_tzif_block(data, pos, header, 4, unix_time)
}

fn read_tzif_header(data []u8, offset int) !TzifHeader {
	if offset < 0 || offset > data.len - 44 || data[offset..offset + 4].bytestr() != 'TZif' {
		return error('无效的 TZif 文件头')
	}
	header := TzifHeader{
		version:   data[offset + 4]
		ttisgmt:   read_be_i32(data, offset + 20)
		ttisstd:   read_be_i32(data, offset + 24)
		leap:      read_be_i32(data, offset + 28)
		time:      read_be_i32(data, offset + 32)
		typ:       read_be_i32(data, offset + 36)
		character: read_be_i32(data, offset + 40)
	}
	if header.ttisgmt < 0 || header.ttisstd < 0 || header.leap < 0 || header.time < 0
		|| header.typ <= 0 || header.character < 0 {
		return error('TZif 文件头计数无效')
	}
	return header
}

fn tzif_data_size(header TzifHeader, time_size int) !int {
	size := i64(header.time) * i64(time_size) + i64(header.time) + i64(header.typ) * 6 +
		i64(header.character) + i64(header.leap) * i64(time_size + 4) + i64(header.ttisstd) +
		i64(header.ttisgmt)
	if size > i64(16 * 1024 * 1024) {
		return error('TZif 数据块过大')
	}
	return int(size)
}

fn parse_tzif_block(data []u8, start int, header TzifHeader, time_size int, unix_time i64) !TzifZone {
	size := tzif_data_size(header, time_size)!
	if start < 0 || start > data.len || size > data.len - start {
		return error('TZif 数据被截断')
	}
	mut pos := start
	mut transition_times := []i64{len: header.time}
	for i in 0 .. header.time {
		transition_times[i] = if time_size == 8 {
			read_be_i64(data, pos)
		} else {
			i64(read_be_i32(data, pos))
		}
		pos += time_size
	}
	mut transition_types := []int{len: header.time}
	for i in 0 .. header.time {
		transition_types[i] = int(data[pos])
		pos++
	}
	mut zone_offsets := []int{len: header.typ}
	mut zone_is_dst := []bool{len: header.typ}
	mut zone_abbr_indices := []int{len: header.typ}
	for i in 0 .. header.typ {
		zone_offsets[i] = read_be_i32(data, pos)
		zone_is_dst[i] = data[pos + 4] != 0
		zone_abbr_indices[i] = int(data[pos + 5])
		pos += 6
	}
	abbreviations := data[pos..pos + header.character]
	pos += header.character

	mut zones := []TzifZone{cap: header.typ}
	for i in 0 .. header.typ {
		zones << TzifZone{
			offset: zone_offsets[i]
			is_dst: zone_is_dst[i]
			abbr:   tzif_abbreviation(abbreviations, zone_abbr_indices[i])
		}
	}
	for index in transition_types {
		if index < 0 || index >= zones.len {
			return error('TZif 包含无效的类型索引')
		}
	}

	pos += header.leap * (time_size + 4) + header.ttisstd + header.ttisgmt
	posix_rule, has_posix := parse_posix_tail(data, pos)
	if has_posix && (transition_times.len == 0
		|| unix_time >= transition_times[transition_times.len - 1]) {
		return posix_rule.zone_at(unix_time)
	}

	mut chosen := 0
	for i, is_dst in zone_is_dst {
		if !is_dst {
			chosen = i
			break
		}
	}
	for i, when in transition_times {
		if when > unix_time {
			break
		}
		chosen = transition_types[i]
	}
	return zones[chosen]
}

fn tzif_abbreviation(data []u8, start int) string {
	if start < 0 || start >= data.len {
		return ''
	}
	mut end := start
	for end < data.len && data[end] != 0 {
		end++
	}
	return data[start..end].bytestr()
}

fn parse_posix_tail(data []u8, start int) (PosixZoneRule, bool) {
	if start >= data.len || data[start] != `\n` {
		return PosixZoneRule{}, false
	}
	mut end := start + 1
	for end < data.len && data[end] != `\n` {
		end++
	}
	if end <= start + 1 {
		return PosixZoneRule{}, false
	}
	rule := parse_posix_zone_rule(data[start + 1..end].bytestr()) or {
		return PosixZoneRule{}, false
	}
	return rule, true
}

fn parse_posix_zone_rule(text string) !PosixZoneRule {
	std_name, mut pos := parse_posix_name(text, 0)!
	std_offset, next_pos := parse_posix_offset(text, pos)!
	pos = next_pos
	if pos == text.len {
		return PosixZoneRule{
			std_name:   std_name
			std_offset: std_offset
		}
	}
	dst_name, dst_name_end := parse_posix_name(text, pos)!
	pos = dst_name_end
	mut dst_offset := std_offset + seconds_per_hour
	if pos < text.len && text[pos] != `,` {
		parsed_dst_offset, offset_end := parse_posix_offset(text, pos)!
		dst_offset = parsed_dst_offset
		pos = offset_end
	}
	if pos == text.len {
		return PosixZoneRule{
			std_name:   std_name
			std_offset: std_offset
			dst_name:   dst_name
			dst_offset: dst_offset
			start:      default_posix_dst_start_rule()
			end:        default_posix_dst_end_rule()
			has_dst:    true
		}
	}
	if pos >= text.len || text[pos] != `,` {
		return error('不支持的 POSIX 时区规则')
	}
	parts := text[pos + 1..].split(',')
	if parts.len != 2 {
		return error('不支持的 POSIX 夏令时规则')
	}
	return PosixZoneRule{
		std_name:   std_name
		std_offset: std_offset
		dst_name:   dst_name
		dst_offset: dst_offset
		start:      parse_posix_rule(parts[0])!
		end:        parse_posix_rule(parts[1])!
		has_dst:    true
	}
}

fn parse_posix_name(text string, start int) !(string, int) {
	if start >= text.len {
		return error('缺少 POSIX 时区名称')
	}
	if text[start] == `<` {
		mut pos := start + 1
		for pos < text.len && text[pos] != `>` {
			pos++
		}
		if pos >= text.len {
			return error('POSIX 时区名称未闭合')
		}
		return text[start + 1..pos], pos + 1
	}
	mut pos := start
	for pos < text.len && ((text[pos] >= `A` && text[pos] <= `Z`)
		|| (text[pos] >= `a` && text[pos] <= `z`)) {
		pos++
	}
	if pos == start {
		return error('缺少 POSIX 时区名称')
	}
	return text[start..pos], pos
}

fn parse_posix_offset(text string, start int) !(int, int) {
	mut pos := start
	mut sign := -1
	if pos < text.len && text[pos] == `-` {
		sign = 1
		pos++
	} else if pos < text.len && text[pos] == `+` {
		pos++
	}
	hour_value, hour_end := parse_posix_number(text, pos)!
	pos = hour_end
	mut minute_value := 0
	mut second_value := 0
	if pos < text.len && text[pos] == `:` {
		minute_value, pos = parse_posix_number(text, pos + 1)!
	}
	if pos < text.len && text[pos] == `:` {
		second_value, pos = parse_posix_number(text, pos + 1)!
	}
	if hour_value > 168 || minute_value > 59 || second_value > 59 {
		return error('POSIX 偏移值超出范围')
	}
	return sign * (hour_value * seconds_per_hour + minute_value * seconds_per_minute +
		second_value), pos
}

fn default_posix_dst_start_rule() PosixRule {
	return PosixRule{
		kind:    .month_week_day
		month:   3
		week:    2
		weekday: 0
		seconds: 2 * seconds_per_hour
	}
}

fn default_posix_dst_end_rule() PosixRule {
	return PosixRule{
		kind:    .month_week_day
		month:   11
		week:    1
		weekday: 0
		seconds: 2 * seconds_per_hour
	}
}

fn parse_posix_rule(text string) !PosixRule {
	rule_parts := text.split('/')
	if rule_parts.len == 0 || rule_parts.len > 2 {
		return error('不支持的 POSIX 日期规则')
	}
	date := rule_parts[0]
	seconds, basis := if rule_parts.len > 1 {
		parse_posix_time(rule_parts[1])!
	} else {
		2 * seconds_per_hour, PosixTimeBasis.wall
	}
	if date.starts_with('M') {
		date_parts := date[1..].split('.')
		if date_parts.len != 3 {
			return error('不支持的 POSIX 月份规则')
		}
		month := parse_posix_number_text(date_parts[0])!
		week := parse_posix_number_text(date_parts[1])!
		weekday := parse_posix_number_text(date_parts[2])!
		if month < 1 || month > 12 || week < 1 || week > 5 || weekday < 0 || weekday > 6 {
			return error('POSIX 月份规则超出范围')
		}
		return PosixRule{
			kind:    .month_week_day
			month:   month
			week:    week
			weekday: weekday
			seconds: seconds
			basis:   basis
		}
	}
	if date.starts_with('J') {
		day := parse_posix_number_text(date[1..])!
		if day < 1 || day > 365 {
			return error('POSIX Julian 日期超出范围')
		}
		return PosixRule{
			kind:    .julian_no_leap
			day:     day
			seconds: seconds
			basis:   basis
		}
	}
	day := parse_posix_number_text(date)!
	if day < 0 || day > 365 {
		return error('POSIX 日期超出范围')
	}
	return PosixRule{
		kind:    .day_of_year
		day:     day
		seconds: seconds
		basis:   basis
	}
}

fn parse_posix_time(text string) !(int, PosixTimeBasis) {
	if text == '' {
		return error('POSIX 时间为空')
	}
	mut pos := 0
	mut sign := 1
	if text[pos] == `-` {
		sign = -1
		pos++
	} else if text[pos] == `+` {
		pos++
	}
	hour_value, hour_end := parse_posix_number(text, pos)!
	pos = hour_end
	mut minute_value := 0
	mut second_value := 0
	if pos < text.len && text[pos] == `:` {
		minute_value, pos = parse_posix_number(text, pos + 1)!
	}
	if pos < text.len && text[pos] == `:` {
		second_value, pos = parse_posix_number(text, pos + 1)!
	}
	mut basis := PosixTimeBasis.wall
	if pos < text.len {
		basis = match text[pos] {
			`w` { PosixTimeBasis.wall }
			`s` { PosixTimeBasis.standard }
			`u`, `g`, `z` { PosixTimeBasis.utc }
			else { return error('不支持的 POSIX 时间后缀') }
		}
		pos++
	}
	if pos != text.len || minute_value > 59 || second_value > 59 {
		return error('POSIX 时间格式无效')
	}
	seconds := hour_value * seconds_per_hour + minute_value * seconds_per_minute + second_value
	if seconds > 167 * seconds_per_hour + 59 * seconds_per_minute + 59 {
		return error('POSIX 时间超出范围')
	}
	return sign * seconds, basis
}

fn parse_posix_number(text string, start int) !(int, int) {
	mut pos := start
	for pos < text.len && text[pos] >= `0` && text[pos] <= `9` {
		pos++
	}
	if pos == start {
		return error('缺少 POSIX 数字')
	}
	return text[start..pos].int(), pos
}

fn parse_posix_number_text(text string) !int {
	value, pos := parse_posix_number(text, 0)!
	if pos != text.len {
		return error('POSIX 数字格式无效')
	}
	return value
}

fn (rule PosixZoneRule) zone_at(unix_time i64) TzifZone {
	if !rule.has_dst {
		return TzifZone{
			offset: rule.std_offset
			abbr:   rule.std_name
		}
	}
	local_year := time.unix(unix_time + i64(rule.std_offset)).year
	mut has_transition := false
	mut latest_transition := i64(0)
	mut is_dst := false
	for year in local_year - 2 .. local_year + 2 {
		start := rule.transition_utc(year, rule.start, rule.std_offset)
		if start <= unix_time && (!has_transition || start >= latest_transition) {
			has_transition = true
			latest_transition = start
			is_dst = true
		}
		end := rule.transition_utc(year, rule.end, rule.dst_offset)
		if end <= unix_time && (!has_transition || end >= latest_transition) {
			has_transition = true
			latest_transition = end
			is_dst = false
		}
	}
	if is_dst {
		return TzifZone{
			offset: rule.dst_offset
			is_dst: true
			abbr:   rule.dst_name
		}
	}
	return TzifZone{
		offset: rule.std_offset
		abbr:   rule.std_name
	}
}

fn (rule PosixZoneRule) transition_utc(year int, date_rule PosixRule, offset_before int) i64 {
	transition_year, month, day := posix_rule_date(year, date_rule)
	local := civil_to_unix(transition_year, month, day)
	basis_offset := match date_rule.basis {
		.wall { offset_before }
		.standard { rule.std_offset }
		.utc { 0 }
	}
	return local + i64(date_rule.seconds) - i64(basis_offset)
}

fn posix_rule_date(year int, rule PosixRule) (int, int, int) {
	match rule.kind {
		.month_week_day {
			return year, rule.month, posix_month_week_day(year, rule)
		}
		.julian_no_leap {
			mut ordinal := rule.day
			if is_leap_year(year) && ordinal >= 60 {
				ordinal++
			}
			return date_from_year_day(year, ordinal)
		}
		.day_of_year {
			return date_from_year_day(year, rule.day + 1)
		}
	}
}

fn date_from_year_day(year int, ordinal int) (int, int, int) {
	mut day := ordinal
	month_days := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	for month in 1 .. 13 {
		days := month_days[month - 1] + if month == 2 && is_leap_year(year) { 1 } else { 0 }
		if day <= days {
			return year, month, day
		}
		day -= days
	}
	return year + 1, 1, day
}

fn posix_month_week_day(year int, rule PosixRule) int {
	first_weekday := weekday_of_civil(year, rule.month, 1)
	mut day := 1 + ((rule.weekday - first_weekday + 7) % 7) + (rule.week - 1) * 7
	days := days_in_month(rule.month, year)
	if rule.week == 5 {
		for day + 7 <= days {
			day += 7
		}
		if day > days {
			day -= 7
		}
	}
	return day
}

fn days_in_month(month int, year int) int {
	month_days := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if month < 1 || month > 12 {
		return 31
	}
	days := month_days[month - 1]
	if month == 2 && is_leap_year(year) {
		return 29
	}
	return days
}

fn is_leap_year(year int) bool {
	return year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
}

fn weekday_of_civil(year int, month int, day int) int {
	days := civil_to_unix(year, month, day) / seconds_per_day
	mut weekday := int((days + 4) % 7)
	if weekday < 0 {
		weekday += 7
	}
	return weekday
}

fn civil_to_unix(year int, month int, day int) i64 {
	y := if month <= 2 { year - 1 } else { year }
	era := if y >= 0 { y / 400 } else { (y - 399) / 400 }
	yoe := y - era * 400
	mp := month + if month > 2 { -3 } else { 9 }
	doy := (153 * mp + 2) / 5 + day - 1
	doe := yoe * 365 + yoe / 4 - yoe / 100 + doy
	days := i64(era * 146097 + doe - 719468)
	return days * seconds_per_day
}

fn read_be_i32(data []u8, offset int) int {
	mut value := u32(0)
	for i in 0 .. 4 {
		value = (value << 8) | u32(data[offset + i])
	}
	if value & 0x8000_0000 != 0 {
		return -int((~value) + 1)
	}
	return int(value)
}

fn read_be_i64(data []u8, offset int) i64 {
	mut value := u64(0)
	for i in 0 .. 8 {
		value = (value << 8) | u64(data[offset + i])
	}
	if value & 0x8000_0000_0000_0000 != 0 {
		return -i64((~value) + 1)
	}
	return i64(value)
}

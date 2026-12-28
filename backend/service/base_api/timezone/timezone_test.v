module timezone

import compress.gzip
import os
import time

fn test_format_utc_offset() {
	assert format_utc_offset(0) == 'UTC+00:00'
	assert format_utc_offset(8 * seconds_per_hour) == 'UTC+08:00'
	assert format_utc_offset(-5 * seconds_per_hour) == 'UTC-05:00'
	assert format_utc_offset(5 * seconds_per_hour + 45 * seconds_per_minute) == 'UTC+05:45'
}

fn test_city_from_zone_id() {
	assert city_from_zone_id('Asia/Shanghai') == 'Shanghai'
	assert city_from_zone_id('America/New_York') == 'New York'
	assert city_from_zone_id('UTC') == 'UTC'
}

fn test_builtin_time_zone_source_uses_provider_adapter() {
	source := default_time_zone_source_config()
	assert source.code == 'iana_tzdb'
	assert source.provider == 'iana'
	assert source.is_active
	assert source.data_url.len > 0
}

fn test_unknown_time_zone_provider_is_rejected() {
	source := TimeZoneSourceConfig{
		code:     'future_channel'
		provider: 'unsupported'
	}
	sync_time_zone_provider(source) or {
		assert err.msg().contains('unsupported')
		return
	}
	assert false
}

fn test_parse_zone1970_descriptors_keeps_canonical_zones() {
	text := [
		'# countries\tcoordinates\ttzid\tcomments',
		'CN\t+3114+12128\tAsia/Shanghai\tBeijing Time',
		'GB,GG\t+513030-0000731\tEurope/London',
		'../bad\t+0000+00000\t../Etc/UTC',
		'',
	].join('\n')
	zones := parse_zone1970_descriptors(text)
	assert zones.map(it.zone_id) == ['Asia/Shanghai', 'Europe/London', 'UTC']
}

fn test_parse_posix_tail_uses_dst_and_standard_offsets() {
	rule := parse_posix_zone_rule('GMT0BST,M3.5.0/1,M10.5.0')!
	summer := rule.zone_at(civil_to_unix(2026, 7, 1))
	winter := rule.zone_at(civil_to_unix(2026, 12, 1))
	assert summer.offset == seconds_per_hour
	assert summer.is_dst
	assert winter.offset == 0
	assert !winter.is_dst
}

fn test_parse_tzif_v1_zone() {
	mut data := []u8{len: 44, init: 0}
	data[0] = `T`
	data[1] = `Z`
	data[2] = `i`
	data[3] = `f`
	data[4] = 0
	write_be_i32(mut data, 32, 2) // timecnt
	write_be_i32(mut data, 36, 2) // typecnt
	write_be_i32(mut data, 40, 8) // charcnt

	for _ in 0 .. 8 {
		data << u8(0)
	}
	write_be_i32(mut data, 44, 0)
	write_be_i32(mut data, 48, 3600)
	data << u8(0)
	data << u8(1)
	append_tzif_type(mut data, 0, false, 0)
	append_tzif_type(mut data, 3600, true, 4)
	for value in 'STD\x00DST\x00'.bytes() {
		data << value
	}

	winter := tzif_zone_at(data, 1800)!
	summer := tzif_zone_at(data, 7200)!
	assert winter.offset == 0
	assert !winter.is_dst
	assert summer.offset == 3600
	assert summer.is_dst
	assert summer.abbr == 'DST'
}

fn test_decode_iana_archive() {
	mut tar := []u8{}
	append_tar_file(mut tar, 'tzdata2099a/version', '2099a\n')
	append_tar_file(mut tar, 'tzdata2099a/africa', '')
	append_tar_file(mut tar, 'tzdata2099a/antarctica', '')
	append_tar_file(mut tar, 'tzdata2099a/asia', '')
	append_tar_file(mut tar, 'tzdata2099a/australasia', '')
	append_tar_file(mut tar, 'tzdata2099a/europe', 'Zone Test/Zone 1:00 - +01\n')
	append_tar_file(mut tar, 'tzdata2099a/northamerica', '')
	append_tar_file(mut tar, 'tzdata2099a/southamerica', '')
	append_tar_file(mut tar, 'tzdata2099a/etcetera', 'Zone Etc/UTC 0 - UTC\n')
	append_tar_file(mut tar, 'tzdata2099a/backward', 'Link Etc/UTC UTC\n')
	append_tar_file(mut tar, 'tzdata2099a/factory', '')
	append_tar_file(mut tar, 'tzdata2099a/zone1970.tab', 'ZZ\t+0000+00000\tTest/Zone\tTest\n')
	append_tar_file(mut tar, 'tzdata2099a/zone.tab', '')
	for _ in 0 .. 1024 {
		tar << u8(0)
	}

	compressed := gzip.compress(tar)!
	archive := decode_iana_archive(compressed)!
	assert archive.version == '2099a'
	assert bytes_to_text(archive.files['version']).trim_space() == '2099a'
	assert archive.files['europe'].len > 0
}

fn test_compile_iana_snapshot_with_zic() {
	if !os.exists('/usr/sbin/zic') && !os.exists('/sbin/zic') && !os.exists('/usr/bin/zic') {
		return
	}
	mut tar := []u8{}
	append_tar_file(mut tar, 'version', '2099a\n')
	append_tar_file(mut tar, 'africa', '')
	append_tar_file(mut tar, 'antarctica', '')
	append_tar_file(mut tar, 'asia', '')
	append_tar_file(mut tar, 'australasia', '')
	append_tar_file(mut tar, 'europe', 'Zone Test/Zone 1:00 - +01\n')
	append_tar_file(mut tar, 'northamerica', '')
	append_tar_file(mut tar, 'southamerica', '')
	append_tar_file(mut tar, 'etcetera', 'Zone Etc/UTC 0 - UTC\n')
	append_tar_file(mut tar, 'backward', 'Link Etc/UTC UTC\n')
	append_tar_file(mut tar, 'factory', '')
	append_tar_file(mut tar, 'zone1970.tab', 'ZZ\t+0000+00000\tTest/Zone\tTest\n')
	append_tar_file(mut tar, 'zone.tab', '')
	for _ in 0 .. 1024 {
		tar << u8(0)
	}

	snapshot := parse_iana_snapshot_from_bytes(gzip.compress(tar)!, time.unix(civil_to_unix(2026,
		7, 1)))!
	assert snapshot.version == '2099a'
	zone := snapshot.zones.filter(it.zone_id == 'Test/Zone')[0]
	assert zone.offset_seconds == 3600
	assert !zone.is_dst
}

fn test_compile_real_iana_archive_when_enabled() {
	archive_path := os.getenv_opt('RUIQI_IANA_TZDB_FILE') or { return }
	compressed := os.read_bytes(archive_path)!
	snapshot := parse_iana_snapshot_from_bytes(compressed, time.unix(civil_to_unix(2026, 12, 28)))!
	assert snapshot.version.len > 0
	assert snapshot.zones.len > 300
	london := snapshot.zones.filter(it.zone_id == 'Europe/London')[0]
	shanghai := snapshot.zones.filter(it.zone_id == 'Asia/Shanghai')[0]
	new_york := snapshot.zones.filter(it.zone_id == 'America/New_York')[0]
	sydney := snapshot.zones.filter(it.zone_id == 'Australia/Sydney')[0]
	kathmandu := snapshot.zones.filter(it.zone_id == 'Asia/Kathmandu')[0]
	assert shanghai.offset_seconds == 8 * seconds_per_hour
	assert london.offset_seconds in [0, seconds_per_hour]
	assert new_york.offset_seconds == -5 * seconds_per_hour
	assert !new_york.is_dst
	assert sydney.offset_seconds == 11 * seconds_per_hour
	assert sydney.is_dst
	assert kathmandu.offset_seconds == 5 * seconds_per_hour + 45 * seconds_per_minute
}

fn append_tar_file(mut output []u8, name string, content string) {
	mut header := []u8{len: 512, init: 0}
	name_bytes := name.bytes()
	for index, value in name_bytes {
		if index >= 100 {
			break
		}
		header[index] = value
	}
	mut size_value := content.len
	for index := 11; index >= 0; index-- {
		header[124 + index] = u8(`0` + size_value % 8)
		size_value /= 8
	}
	header[156] = `0`

	for value in header {
		output << value
	}
	for value in content.bytes() {
		output << value
	}
	padding := (512 - content.len % 512) % 512
	for _ in 0 .. padding {
		output << u8(0)
	}
}

fn append_tzif_type(mut output []u8, offset int, is_dst bool, abbr_index int) {
	for _ in 0 .. 4 {
		output << u8(0)
	}
	write_be_i32(mut output, output.len - 4, offset)
	output << if is_dst { u8(1) } else { u8(0) }
	output << u8(abbr_index)
}

fn write_be_i32(mut data []u8, offset int, value int) {
	mut unsigned_value := u32(value)
	for index := 3; index >= 0; index-- {
		data[offset + index] = u8(unsigned_value & 0xff)
		unsigned_value >>= 8
	}
}

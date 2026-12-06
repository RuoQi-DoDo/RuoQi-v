module verification

import crypto.rand as crypto_rand
import encoding.base64
import rand

const captcha_ttl_seconds = 120

// Captcha holds the text and base64-encoded SVG image of a captcha.
pub struct Captcha {
pub:
	text  string
	image string
}

// generate_captcha creates a signed stateless token bound to the captcha text.
pub fn (mut service Service) generate_captcha() !(string, string, string) {
	captcha := render_captcha()!
	token := service.issue(.captcha, captcha.text, captcha_ttl_seconds)!
	return token, captcha.image, captcha.text
}

// verify_captcha validates the signed token and consumes its nonce on success.
pub fn (mut service Service) verify_captcha(token string, captcha_text string) bool {
	return service.verify(token, .captcha, captcha_text)
}

// render_captcha creates a random 4-character captcha image.
pub fn render_captcha() !Captcha {
	width := 120
	height := 40
	char_count := 4
	chars := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789@#%*'
	text := random_chars(char_count, chars)!
	mut r := rand.new_default()

	mut svg := '<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0,0,${width},${height}">\n'
	svg += '<defs><linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
              <stop offset="0%" stop-color="#f8f9fa" />
              <stop offset="100%" stop-color="#e9ecef" />
            </linearGradient></defs>
            <rect width="100%" height="100%" fill="url(#bg)" />\n'

	for _ in 0 .. 5 {
		x1 := r.int_in_range(0, width) or { 0 }
		y1 := r.int_in_range(0, height) or { 0 }
		x2 := r.int_in_range(0, width) or { 0 }
		y2 := r.int_in_range(0, height) or { 0 }
		stroke := '#' + hex_color(mut r)
		svg += '<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${stroke}" stroke-width="1" />\n'
	}

	for _ in 0 .. 50 {
		x := r.int_in_range(0, width) or { 0 }
		y := r.int_in_range(0, height) or { 0 }
		svg += '<circle cx="${x}" cy="${y}" r="1" fill="#495057" />\n'
	}

	font_size := 24
	total_text_width := font_size * text.len
	start_x := (width - total_text_width) / 2 + 10
	start_y := height / 2 + font_size / 3
	for i in 0 .. text.len {
		ch := text[i..i + 1]
		char_x := start_x + i * (font_size - 2)
		char_y := start_y + r.int_in_range(0, 8) or { 0 } - 4
		rotate := r.int_in_range(0, 20) or { 0 } - 10
		fill := '#' + hex_color(mut r)
		svg += '<text x="${char_x}" y="${char_y}" font-family="Arial" font-size="${font_size}"
                fill="${fill}" transform="rotate(${rotate},${char_x},${char_y})"
                font-weight="bold" text-anchor="middle" dominant-baseline="middle">${ch}</text>\n'
	}
	svg += '</svg>'

	return Captcha{
		text:  text
		image: 'data:image/svg+xml;base64,' + base64.encode_str(svg)
	}
}

fn random_chars(length int, alphabet string) !string {
	mut text := ''
	for text.len < length {
		value := crypto_rand.bytes(1)![0]
		limit := 256 - (256 % alphabet.len)
		if value >= limit {
			continue
		}
		idx := int(value) % alphabet.len
		text += alphabet[idx..idx + 1]
	}
	return text
}

fn hex_color(mut r rand.PRNG) string {
	mut color := ''
	for _ in 0 .. 6 {
		idx := r.int_in_range(0, 16) or { 0 }
		color += '0123456789ABCDEF'[idx..idx + 1]
	}
	return color
}

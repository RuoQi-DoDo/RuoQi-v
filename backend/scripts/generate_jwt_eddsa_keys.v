import crypto.ed25519
import encoding.base64
import os

fn main() {
	generate() or { panic(err) }
}

fn generate() ! {
	public_key, private_key := ed25519.generate_key()!
	private_path := os.join_path(@DIR, '..', 'etc', 'jwt_eddsa_private.key')
	public_path := os.join_path(@DIR, '..', 'etc', 'jwt_eddsa_public.key')

	os.write_file(private_path, base64.encode(private_key.seed()) + '\n')!
	os.chmod(private_path, 0o600)!
	os.write_file(public_path, base64.encode(public_key) + '\n')!

	println('Generated ${private_path}')
	println('Generated ${public_path}')
}

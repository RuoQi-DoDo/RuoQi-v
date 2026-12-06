// ==============================================================================
// jwt_algorithm.v — JWT 签名算法抽象
//
// JWT 协议层只依赖 JwtAlgorithm。当前实现为 EdDSA（Ed25519）；未来接入
// ML-DSA 时新增一个实现即可，认证会话等 JWT 业务无需感知具体算法。
// ==============================================================================
module access_token

import crypto.ed25519
import encoding.base64
import os

// JwtAlgorithm signs and verifies JWT signing input bytes. Implementations
// control both the protected-header alg value and the cryptographic scheme.
pub interface JwtAlgorithm {
	alg() string
	sign(message []u8) ![]u8
	verify(message []u8, signature []u8) !bool
}

// JwtAlgorithmKind enumerates supported implementations behind the stable
// JwtAlgorithm interface. Adding ML-DSA later extends this enum and the
// factory below; business call sites remain unchanged.
pub enum JwtAlgorithmKind {
	eddsa
	mldsa
}

// new_jwt_algorithm_from_files resolves the configured algorithm through one
// stable factory. `algorithm` is matched case-insensitively.
pub fn new_jwt_algorithm_from_files(algorithm string, private_key_path string, public_key_path string) !JwtAlgorithm {
	kind := match algorithm.trim_space().to_lower() {
		'eddsa' { JwtAlgorithmKind.eddsa }
		'mldsa', 'ml-dsa' { JwtAlgorithmKind.mldsa }
		else {
			return error('JWT: unsupported signing algorithm "${algorithm}"')
		}
	}
	return match kind {
		.eddsa { new_eddsa_algorithm_from_files(private_key_path, public_key_path)! }
		.mldsa { return error('JWT: ML-DSA implementation is not available yet') }
	}
}

// Ed25519Algorithm implements the JWT EdDSA algorithm with Ed25519.
// Key files contain standard padded base64: a 32-byte private seed and the
// matching 32-byte public key.
pub struct Ed25519Algorithm {
	private_key ed25519.PrivateKey
	public_key  ed25519.PublicKey
}

// new_eddsa_algorithm validates the key pair and returns it through the
// algorithm interface.
pub fn new_eddsa_algorithm(private_seed []u8, public_key []u8) !JwtAlgorithm {
	if private_seed.len != ed25519.seed_size {
		return error('JWT EdDSA: private seed must be ${ed25519.seed_size} bytes, got ${private_seed.len}')
	}
	if public_key.len != ed25519.public_key_size {
		return error('JWT EdDSA: public key must be ${ed25519.public_key_size} bytes, got ${public_key.len}')
	}
	private_key := ed25519.new_key_from_seed(private_seed)
	if !private_key.public_key().equal(public_key) {
		return error('JWT EdDSA: private seed and public key do not match')
	}
	return Ed25519Algorithm{
		private_key: private_key
		public_key:  ed25519.PublicKey(public_key.clone())
	}
}

// new_eddsa_algorithm_from_files loads base64-encoded key material from disk.
pub fn new_eddsa_algorithm_from_files(private_key_path string, public_key_path string) !JwtAlgorithm {
	if private_key_path.trim_space() == '' {
		return error('JWT EdDSA: private key path is empty')
	}
	if public_key_path.trim_space() == '' {
		return error('JWT EdDSA: public key path is empty')
	}
	private_seed_b64 := os.read_file(private_key_path) or {
		return error('JWT EdDSA: failed to read private key ${private_key_path}: ${err}')
	}
	public_key_b64 := os.read_file(public_key_path) or {
		return error('JWT EdDSA: failed to read public key ${public_key_path}: ${err}')
	}
	private_seed := base64.decode(private_seed_b64.trim_space())
	public_key := base64.decode(public_key_b64.trim_space())
	return new_eddsa_algorithm(private_seed, public_key)
}

pub fn (_ Ed25519Algorithm) alg() string {
	return 'EdDSA'
}

pub fn (algorithm Ed25519Algorithm) sign(message []u8) ![]u8 {
	return ed25519.sign(algorithm.private_key, message)
}

pub fn (algorithm Ed25519Algorithm) verify(message []u8, signature []u8) !bool {
	return ed25519.verify(algorithm.public_key, message, signature)
}

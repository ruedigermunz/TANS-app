// Adapted from OpenStrap/protocol @ b819ee0, lib/src/ringconn.dart.
// Only SM3 and RingConn's standard client authentication are used here.
// MIT License
//
// Copyright (c) 2026 OpenStrap
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

import 'dart:typed_data';

// ── SM3 (GB/T 32905-2016) ───────────────────────────────────────────────────

const List<int> _kSm3Iv = [
  0x7380166f, 0x4914b2b9, 0x172442d7, 0xda8a0600, //
  0xa96f30bc, 0x163138aa, 0xe38dee4d, 0xb0fb0e4e,
];

int _rotl32(int x, int n) =>
    n == 0 ? (x & 0xffffffff) : (((x << n) | (x >>> (32 - n))) & 0xffffffff);

int _ff(int j, int x, int y, int z) =>
    j < 16 ? (x ^ y ^ z) : ((x & y) | (x & z) | (y & z));

int _gg(int j, int x, int y, int z) =>
    j < 16 ? (x ^ y ^ z) : ((x & y) | ((~x & 0xffffffff) & z));

int _p0(int x) => x ^ _rotl32(x, 9) ^ _rotl32(x, 17);
int _p1(int x) => x ^ _rotl32(x, 15) ^ _rotl32(x, 23);

/// SM3, the 256-bit digest GB/T 32905-2016 defines. A Merkle–Damgård
/// construction structurally close to SHA-256 — same padding shape, same
/// 32-bit-word block size — with its own boolean functions, permutations and
/// round constants.
///
/// Built from 32-bit words throughout (`& 0xffffffff` after every arithmetic
/// op, `>>>` — zero-fill shift — for every rotate) rather than `ByteData`'s
/// 64-bit accessors, which dart2js does not implement; see [_lenBytes] for the
/// one place a 64-bit quantity (the bit length) has to be built the same way.
Uint8List sm3(List<int> message) {
  final data = <int>[...message, 0x80];
  while (data.length % 64 != 56) {
    data.add(0);
  }
  data.addAll(_lenBytes(message.length * 8));

  var v = List<int>.from(_kSm3Iv);
  for (var block = 0; block < data.length; block += 64) {
    final w = List<int>.filled(68, 0);
    for (var i = 0; i < 16; i++) {
      final o = block + i * 4;
      w[i] = (data[o] << 24) |
          (data[o + 1] << 16) |
          (data[o + 2] << 8) |
          data[o + 3];
    }
    for (var j = 16; j < 68; j++) {
      final x = w[j - 16] ^ w[j - 9] ^ _rotl32(w[j - 3], 15);
      w[j] = (_p1(x) ^ _rotl32(w[j - 13], 7) ^ w[j - 6]) & 0xffffffff;
    }
    final wp = List<int>.filled(64, 0);
    for (var j = 0; j < 64; j++) {
      wp[j] = w[j] ^ w[j + 4];
    }

    var a = v[0], b = v[1], c = v[2], d = v[3];
    var e = v[4], f = v[5], g = v[6], h = v[7];
    for (var j = 0; j < 64; j++) {
      final tj = j < 16 ? 0x79cc4519 : 0x7a879d8a;
      final ss1 =
          _rotl32((_rotl32(a, 12) + e + _rotl32(tj, j % 32)) & 0xffffffff, 7);
      final ss2 = ss1 ^ _rotl32(a, 12);
      final tt1 = (_ff(j, a, b, c) + d + ss2 + wp[j]) & 0xffffffff;
      final tt2 = (_gg(j, e, f, g) + h + ss1 + w[j]) & 0xffffffff;
      d = c;
      c = _rotl32(b, 9);
      b = a;
      a = tt1;
      h = g;
      g = _rotl32(f, 19);
      f = e;
      e = _p0(tt2);
    }
    v = [
      v[0] ^ a, v[1] ^ b, v[2] ^ c, v[3] ^ d, //
      v[4] ^ e, v[5] ^ f, v[6] ^ g, v[7] ^ h,
    ];
  }

  final out = Uint8List(32);
  for (var i = 0; i < 8; i++) {
    out[i * 4] = (v[i] >>> 24) & 0xff;
    out[i * 4 + 1] = (v[i] >>> 16) & 0xff;
    out[i * 4 + 2] = (v[i] >>> 8) & 0xff;
    out[i * 4 + 3] = v[i] & 0xff;
  }
  return out;
}

/// [bitLen] as 8 big-endian bytes, built from two 32-bit halves. Not
/// `ByteData.setUint64`: dart2js's `ByteData` throws `UnsupportedError` on the
/// 64-bit accessors (the same reason `ouraCmdSyncTime` builds a u64 by hand).
/// Every message this file ever hashes is a handful of bytes, so the high
/// word is always zero in practice — written out anyway for correctness at
/// the algorithm's own field width.
List<int> _lenBytes(int bitLen) {
  final hi = (bitLen >>> 32) & 0xffffffff;
  final lo = bitLen & 0xffffffff;
  return [
    for (final w in [hi, lo]) ...[
      (w >>> 24) & 0xff,
      (w >>> 16) & 0xff,
      (w >>> 8) & 0xff,
      w & 0xff,
    ],
  ];
}

/// The 3-byte auth-response tail: `SM3([V, challenge])[29:32]`, where
/// `V = mac[3] ^ mac[4] ^ mac[5]`.
///
/// [challenge] is the single byte the ring's status reply carries.
Uint8List ringConnAuthResponse(List<int> mac, int challenge) {
  if (mac.length != 6) {
    throw ArgumentError('a RingConn MAC is exactly 6 bytes');
  }
  final v = (mac[3] ^ mac[4] ^ mac[5]) & 0xff;
  final digest = sm3(<int>[v, challenge & 0xff]);
  return Uint8List.sublistView(digest, 29, 32);
}

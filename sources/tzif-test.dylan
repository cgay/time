Module: time-test-suite

// We currently have no way to reference data files from our tests, so I've encoded the
// data below instead.

// --- Example data files from RFC 8536. ---

// Example B.1.  Version 1 File Representing UTC (with Leap Seconds)
define constant $version-1-example-bytes
  = as(<byte-vector>,
       #[#x54, #x5a, #x69, #x66, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00,
         #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x01, #x00, #x00, #x00, #x01, #x00, #x00, #x00, #x1b,
         #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x01, #x00, #x00, #x00, #x04, #x00, #x00, #x00, #x00,
         #x00, #x00, #x55, #x54, #x43, #x00, #x04, #xb2, #x58, #x00, #x00, #x00, #x00, #x01, #x05, #xa4,
         #xec, #x01, #x00, #x00, #x00, #x02, #x07, #x86, #x1f, #x82, #x00, #x00, #x00, #x03, #x09, #x67,
         #x53, #x03, #x00, #x00, #x00, #x04, #x0b, #x48, #x86, #x84, #x00, #x00, #x00, #x05, #x0d, #x2b,
         #x0b, #x85, #x00, #x00, #x00, #x06, #x0f, #x0c, #x3f, #x06, #x00, #x00, #x00, #x07, #x10, #xed,
         #x72, #x87, #x00, #x00, #x00, #x08, #x12, #xce, #xa6, #x08, #x00, #x00, #x00, #x09, #x15, #x9f,
         #xca, #x89, #x00, #x00, #x00, #x0a, #x17, #x80, #xfe, #x0a, #x00, #x00, #x00, #x0b, #x19, #x62,
         #x31, #x8b, #x00, #x00, #x00, #x0c, #x1d, #x25, #xea, #x0c, #x00, #x00, #x00, #x0d, #x21, #xda,
         #xe5, #x0d, #x00, #x00, #x00, #x0e, #x25, #x9e, #x9d, #x8e, #x00, #x00, #x00, #x0f, #x27, #x7f,
         #xd1, #x0f, #x00, #x00, #x00, #x10, #x2a, #x50, #xf5, #x90, #x00, #x00, #x00, #x11, #x2c, #x32,
         #x29, #x11, #x00, #x00, #x00, #x12, #x2e, #x13, #x5c, #x92, #x00, #x00, #x00, #x13, #x30, #xe7,
         #x24, #x13, #x00, #x00, #x00, #x14, #x33, #xb8, #x48, #x94, #x00, #x00, #x00, #x15, #x36, #x8c,
         #x10, #x15, #x00, #x00, #x00, #x16, #x43, #xb7, #x1b, #x96, #x00, #x00, #x00, #x17, #x49, #x5c,
         #x07, #x97, #x00, #x00, #x00, #x18, #x4f, #xef, #x93, #x18, #x00, #x00, #x00, #x19, #x55, #x93,
         #x2d, #x99, #x00, #x00, #x00, #x1a, #x58, #x68, #x46, #x9a, #x00, #x00, #x00, #x1b, #x00, #x00]);

// Example B.2.  Version 2 File Representing Pacific/Honolulu
define constant $version-2-example-bytes
  = as(<byte-vector>,
       #[#x54, #x5a, #x69, #x66, #x32, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00,
         #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x06, #x00, #x00, #x00, #x06, #x00, #x00, #x00, #x00,
         #x00, #x00, #x00, #x07, #x00, #x00, #x00, #x06, #x00, #x00, #x00, #x14, #x80, #x00, #x00, #x00,
         #xbb, #x05, #x43, #x48, #xbb, #x21, #x71, #x58, #xcb, #x89, #x3d, #xc8, #xd2, #x23, #xf4, #x70,
         #xd2, #x61, #x49, #x38, #xd5, #x8d, #x73, #x48, #x01, #x02, #x01, #x03, #x04, #x01, #x05, #xff,
         #xff, #x6c, #x02, #x00, #x00, #xff, #xff, #x6c, #x58, #x00, #x04, #xff, #xff, #x7a, #x68, #x01,
         #x08, #xff, #xff, #x7a, #x68, #x01, #x0c, #xff, #xff, #x7a, #x68, #x01, #x10, #xff, #xff, #x73,
         #x60, #x00, #x04, #x4c, #x4d, #x54, #x00, #x48, #x53, #x54, #x00, #x48, #x44, #x54, #x00, #x48,
         #x57, #x54, #x00, #x48, #x50, #x54, #x00, #x00, #x00, #x00, #x00, #x01, #x00, #x00, #x00, #x00,
         #x00, #x01, #x00, #x54, #x5a, #x69, #x66, #x32, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00,
         #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x06, #x00, #x00, #x00, #x06, #x00,
         #x00, #x00, #x00, #x00, #x00, #x00, #x07, #x00, #x00, #x00, #x06, #x00, #x00, #x00, #x14, #xff,
         #xff, #xff, #xff, #x74, #xe0, #x70, #xbe, #xff, #xff, #xff, #xff, #xbb, #x05, #x43, #x48, #xff,
         #xff, #xff, #xff, #xbb, #x21, #x71, #x58, #xff, #xff, #xff, #xff, #xcb, #x89, #x3d, #xc8, #xff,
         #xff, #xff, #xff, #xd2, #x23, #xf4, #x70, #xff, #xff, #xff, #xff, #xd2, #x61, #x49, #x38, #xff,
         #xff, #xff, #xff, #xd5, #x8d, #x73, #x48, #x01, #x02, #x01, #x03, #x04, #x01, #x05, #xff, #xff,
         #x6c, #x02, #x00, #x00, #xff, #xff, #x6c, #x58, #x00, #x04, #xff, #xff, #x7a, #x68, #x01, #x08,
         #xff, #xff, #x7a, #x68, #x01, #x0c, #xff, #xff, #x7a, #x68, #x01, #x10, #xff, #xff, #x73, #x60,
         #x00, #x04, #x4c, #x4d, #x54, #x00, #x48, #x53, #x54, #x00, #x48, #x44, #x54, #x00, #x48, #x57,
         #x54, #x00, #x48, #x50, #x54, #x00, #x00, #x00, #x00, #x00, #x01, #x00, #x00, #x00, #x00, #x00,
         #x01, #x00, #x0a, #x48, #x53, #x54, #x31, #x30, #x0a]);

// Example B.3.  Truncated Version 3 File Representing Asia/Jerusalem
// Note that the values in the v2 header, starting at byte 064, are incorrect in the RFC.
// The header integer values should be 1 1 0 1 1 4 but in the RFC they are 3 3 0 3 3 8.
// The bug has been fixed here and reported here: https://www.rfc-editor.org/errata/eid6757
define constant $version-3-example-bytes
  = as(<byte-vector>,
       #[#x54, #x5a, #x69, #x66, #x33, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00,
         #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00,
         #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x54, #x5a, #x69, #x66,
         #x33, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00,
         #x00, #x00, #x00, #x01, #x00, #x00, #x00, #x01, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x01,
         #x00, #x00, #x00, #x01, #x00, #x00, #x00, #x04, #x00, #x00, #x00, #x00, #x7f, #xe8, #x17, #x80,
         #x00, #x00, #x00, #x1c, #x20, #x00, #x00, #x49, #x53, #x54, #x00, #x01, #x01, #x0a, #x49, #x53,
         #x54, #x2d, #x32, #x49, #x44, #x54, #x2c, #x4d, #x33, #x2e, #x34, #x2e, #x34, #x2f, #x32, #x36,
         #x2c, #x4d, #x31, #x30, #x2e, #x35, #x2e, #x30, #x0a]);


// From /usr/share/zoneinfo/Hongkong on Debian 4.19.171-2
define constant $linux-hongkong-tzif-bytes
  = as(<byte-vector>,
       #[#x54, #x5a, #x69, #x66, #x32, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00,
         #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x07, #x00, #x00, #x00, #x07, #x00, #x00, #x00, #x00,
         #x00, #x00, #x00, #x46, #x00, #x00, #x00, #x07, #x00, #x00, #x00, #x16, #x80, #x00, #x00, #x00,
         #x85, #x69, #x63, #x90, #xca, #x4d, #x31, #x30, #xca, #xdb, #x93, #x30, #xcb, #x4b, #x71, #x78,
         #xd2, #xa0, #xde, #x90, #xd3, #x6b, #xd7, #x80, #xd4, #x93, #x58, #xb8, #xd5, #x42, #xb0, #x38,
         #xd6, #x73, #x3a, #xb8, #xd7, #x3e, #x41, #xb8, #xd8, #x2e, #x32, #xb8, #xd8, #xf9, #x39, #xb8,
         #xda, #x0e, #x14, #xb8, #xda, #xd9, #x1b, #xb8, #xdb, #xed, #xf6, #xb8, #xdc, #xb8, #xfd, #xb8,
         #xdd, #xcd, #xd8, #xb8, #xde, #xa2, #x1a, #x38, #xdf, #xb6, #xf5, #x38, #xe0, #x81, #xfc, #x38,
         #xe1, #x96, #xc9, #x28, #xe2, #x4f, #x69, #x38, #xe3, #x76, #xab, #x28, #xe4, #x2f, #x4b, #x38,
         #xe5, #x5f, #xc7, #xa8, #xe6, #x0f, #x2d, #x38, #xe7, #x3f, #xa9, #xa8, #xe7, #xf8, #x49, #xb8,
         #xe9, #x1f, #x8b, #xa8, #xe9, #xd8, #x2b, #xb8, #xea, #xff, #x6d, #xa8, #xeb, #xb8, #x0d, #xb8,
         #xec, #xdf, #x4f, #xa8, #xed, #x97, #xef, #xb8, #xee, #xc8, #x6c, #x28, #xef, #x77, #xd1, #xb8,
         #xf0, #xa8, #x4e, #x28, #xf1, #x57, #xb3, #xb8, #xf2, #x88, #x30, #x28, #xf3, #x40, #xd0, #x38,
         #xf4, #x68, #x12, #x28, #xf5, #x20, #xb2, #x38, #xf6, #x47, #xf4, #x28, #xf7, #x25, #x7e, #x38,
         #xf8, #x15, #x61, #x28, #xf9, #x05, #x60, #x38, #xf9, #xf5, #x43, #x28, #xfa, #xe5, #x42, #x38,
         #xfb, #xde, #x5f, #xa8, #xfc, #xce, #x5e, #xb8, #xfd, #xbe, #x41, #xa8, #xfe, #xae, #x40, #xb8,
         #xff, #x9e, #x23, #xa8, #x00, #x8e, #x22, #xb8, #x01, #x7e, #x05, #xa8, #x02, #x6e, #x04, #xb8,
         #x03, #x5d, #xe7, #xa8, #x04, #x4d, #xe6, #xb8, #x05, #x47, #x04, #x28, #x06, #x37, #x03, #x38,
         #x07, #x26, #xe6, #x28, #x07, #x83, #x3d, #x38, #x09, #x06, #xc8, #x28, #x09, #xf6, #xc7, #x38,
         #x0a, #xe6, #xaa, #x28, #x0b, #xd6, #xa9, #x38, #x0c, #xc6, #x8c, #x28, #x11, #x9b, #x39, #x38,
         #x12, #x6f, #x6c, #xa8, #x00, #x01, #x02, #x03, #x04, #x01, #x02, #x05, #x06, #x05, #x06, #x05,
         #x02, #x05, #x02, #x05, #x02, #x05, #x02, #x05, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01,
         #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01,
         #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01,
         #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x00, #x00, #x6b, #x0a, #x00, #x00,
         #x00, #x00, #x70, #x80, #x00, #x04, #x00, #x00, #x7e, #x90, #x01, #x08, #x00, #x00, #x77, #x88,
         #x01, #x0d, #x00, #x00, #x7e, #x90, #x00, #x12, #x00, #x00, #x70, #x80, #x00, #x04, #x00, #x00,
         #x7e, #x90, #x01, #x08, #x4c, #x4d, #x54, #x00, #x48, #x4b, #x54, #x00, #x48, #x4b, #x53, #x54,
         #x00, #x48, #x4b, #x57, #x54, #x00, #x4a, #x53, #x54, #x00, #x00, #x00, #x00, #x00, #x00, #x01,
         #x01, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x54, #x5a, #x69, #x66, #x32, #x00, #x00, #x00,
         #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x07,
         #x00, #x00, #x00, #x07, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x46, #x00, #x00, #x00, #x07,
         #x00, #x00, #x00, #x16, #xf8, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #xff, #xff, #xff, #xff,
         #x85, #x69, #x63, #x90, #xff, #xff, #xff, #xff, #xca, #x4d, #x31, #x30, #xff, #xff, #xff, #xff,
         #xca, #xdb, #x93, #x30, #xff, #xff, #xff, #xff, #xcb, #x4b, #x71, #x78, #xff, #xff, #xff, #xff,
         #xd2, #xa0, #xde, #x90, #xff, #xff, #xff, #xff, #xd3, #x6b, #xd7, #x80, #xff, #xff, #xff, #xff,
         #xd4, #x93, #x58, #xb8, #xff, #xff, #xff, #xff, #xd5, #x42, #xb0, #x38, #xff, #xff, #xff, #xff,
         #xd6, #x73, #x3a, #xb8, #xff, #xff, #xff, #xff, #xd7, #x3e, #x41, #xb8, #xff, #xff, #xff, #xff,
         #xd8, #x2e, #x32, #xb8, #xff, #xff, #xff, #xff, #xd8, #xf9, #x39, #xb8, #xff, #xff, #xff, #xff,
         #xda, #x0e, #x14, #xb8, #xff, #xff, #xff, #xff, #xda, #xd9, #x1b, #xb8, #xff, #xff, #xff, #xff,
         #xdb, #xed, #xf6, #xb8, #xff, #xff, #xff, #xff, #xdc, #xb8, #xfd, #xb8, #xff, #xff, #xff, #xff,
         #xdd, #xcd, #xd8, #xb8, #xff, #xff, #xff, #xff, #xde, #xa2, #x1a, #x38, #xff, #xff, #xff, #xff,
         #xdf, #xb6, #xf5, #x38, #xff, #xff, #xff, #xff, #xe0, #x81, #xfc, #x38, #xff, #xff, #xff, #xff,
         #xe1, #x96, #xc9, #x28, #xff, #xff, #xff, #xff, #xe2, #x4f, #x69, #x38, #xff, #xff, #xff, #xff,
         #xe3, #x76, #xab, #x28, #xff, #xff, #xff, #xff, #xe4, #x2f, #x4b, #x38, #xff, #xff, #xff, #xff,
         #xe5, #x5f, #xc7, #xa8, #xff, #xff, #xff, #xff, #xe6, #x0f, #x2d, #x38, #xff, #xff, #xff, #xff,
         #xe7, #x3f, #xa9, #xa8, #xff, #xff, #xff, #xff, #xe7, #xf8, #x49, #xb8, #xff, #xff, #xff, #xff,
         #xe9, #x1f, #x8b, #xa8, #xff, #xff, #xff, #xff, #xe9, #xd8, #x2b, #xb8, #xff, #xff, #xff, #xff,
         #xea, #xff, #x6d, #xa8, #xff, #xff, #xff, #xff, #xeb, #xb8, #x0d, #xb8, #xff, #xff, #xff, #xff,
         #xec, #xdf, #x4f, #xa8, #xff, #xff, #xff, #xff, #xed, #x97, #xef, #xb8, #xff, #xff, #xff, #xff,
         #xee, #xc8, #x6c, #x28, #xff, #xff, #xff, #xff, #xef, #x77, #xd1, #xb8, #xff, #xff, #xff, #xff,
         #xf0, #xa8, #x4e, #x28, #xff, #xff, #xff, #xff, #xf1, #x57, #xb3, #xb8, #xff, #xff, #xff, #xff,
         #xf2, #x88, #x30, #x28, #xff, #xff, #xff, #xff, #xf3, #x40, #xd0, #x38, #xff, #xff, #xff, #xff,
         #xf4, #x68, #x12, #x28, #xff, #xff, #xff, #xff, #xf5, #x20, #xb2, #x38, #xff, #xff, #xff, #xff,
         #xf6, #x47, #xf4, #x28, #xff, #xff, #xff, #xff, #xf7, #x25, #x7e, #x38, #xff, #xff, #xff, #xff,
         #xf8, #x15, #x61, #x28, #xff, #xff, #xff, #xff, #xf9, #x05, #x60, #x38, #xff, #xff, #xff, #xff,
         #xf9, #xf5, #x43, #x28, #xff, #xff, #xff, #xff, #xfa, #xe5, #x42, #x38, #xff, #xff, #xff, #xff,
         #xfb, #xde, #x5f, #xa8, #xff, #xff, #xff, #xff, #xfc, #xce, #x5e, #xb8, #xff, #xff, #xff, #xff,
         #xfd, #xbe, #x41, #xa8, #xff, #xff, #xff, #xff, #xfe, #xae, #x40, #xb8, #xff, #xff, #xff, #xff,
         #xff, #x9e, #x23, #xa8, #x00, #x00, #x00, #x00, #x00, #x8e, #x22, #xb8, #x00, #x00, #x00, #x00,
         #x01, #x7e, #x05, #xa8, #x00, #x00, #x00, #x00, #x02, #x6e, #x04, #xb8, #x00, #x00, #x00, #x00,
         #x03, #x5d, #xe7, #xa8, #x00, #x00, #x00, #x00, #x04, #x4d, #xe6, #xb8, #x00, #x00, #x00, #x00,
         #x05, #x47, #x04, #x28, #x00, #x00, #x00, #x00, #x06, #x37, #x03, #x38, #x00, #x00, #x00, #x00,
         #x07, #x26, #xe6, #x28, #x00, #x00, #x00, #x00, #x07, #x83, #x3d, #x38, #x00, #x00, #x00, #x00,
         #x09, #x06, #xc8, #x28, #x00, #x00, #x00, #x00, #x09, #xf6, #xc7, #x38, #x00, #x00, #x00, #x00,
         #x0a, #xe6, #xaa, #x28, #x00, #x00, #x00, #x00, #x0b, #xd6, #xa9, #x38, #x00, #x00, #x00, #x00,
         #x0c, #xc6, #x8c, #x28, #x00, #x00, #x00, #x00, #x11, #x9b, #x39, #x38, #x00, #x00, #x00, #x00,
         #x12, #x6f, #x6c, #xa8, #x00, #x01, #x02, #x03, #x04, #x01, #x02, #x05, #x06, #x05, #x06, #x05,
         #x02, #x05, #x02, #x05, #x02, #x05, #x02, #x05, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01,
         #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01,
         #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01,
         #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x02, #x01, #x00, #x00, #x6b, #x0a, #x00, #x00,
         #x00, #x00, #x70, #x80, #x00, #x04, #x00, #x00, #x7e, #x90, #x01, #x08, #x00, #x00, #x77, #x88,
         #x01, #x0d, #x00, #x00, #x7e, #x90, #x00, #x12, #x00, #x00, #x70, #x80, #x00, #x04, #x00, #x00,
         #x7e, #x90, #x01, #x08, #x4c, #x4d, #x54, #x00, #x48, #x4b, #x54, #x00, #x48, #x4b, #x53, #x54,
         #x00, #x48, #x4b, #x57, #x54, #x00, #x4a, #x53, #x54, #x00, #x00, #x00, #x00, #x00, #x00, #x01,
         #x01, #x00, #x00, #x00, #x00, #x00, #x00, #x00, #x0a, #x48, #x4b, #x54, #x2d, #x38, #x0a]);

// --- Helpers ---

// Make the bytes of a TZif file so that tests can say exactly what they're testing instead
// of using a big blob of data.
//
//   version:           1, 2, 3, or 4. Version 2+ files get a stub version 1 block, like
//                      the "slim" files made by modern versions of zic.
//   transitions:       transition times in seconds since the epoch, ascending
//   transition-types:  for each transition, an index into `types`
//   types:             local time types as #[utoff, isdst, index into abbreviations]
//   abbreviations:     NUL-terminated time zone designations
//   leaps:             leap seconds records as #[occurrence, correction]
//   footer:            the TZ string for version 2+, or #f for no footer at all
define function make-tzif-bytes
    (#key version :: <integer> = 2,
          transitions = #[],
          transition-types = #[],
          types = #[#[0, 0, 0]],
          abbreviations :: <string> = "UTC\0",
          leaps = #[],
          std-indicators = #[],
          ut-indicators = #[],
          footer :: false-or(<string>) = "")
 => (bytes :: <byte-vector>)
  let out = make(<stretchy-vector>);
  local
    // Big endian two's complement.
    method put-int (n :: <integer>, size :: <integer>)
      for (i from size - 1 to 0 by -1)
        add!(out, logand(ash(n, -8 * i), 255));
      end;
    end,
    method put-string (s :: <string>)
      for (c in s)
        add!(out, as(<integer>, c));
      end;
    end,
    method put-block (time-size, times, time-types, local-types, designations,
                      leap-records, std-flags, ut-flags)
      put-string("TZif");
      add!(out, if (version = 1) 0 else as(<integer>, '0') + version end);
      for (i from 0 below 15)
        add!(out, 0);
      end;
      put-int(ut-flags.size, 4);
      put-int(std-flags.size, 4);
      put-int(leap-records.size, 4);
      put-int(times.size, 4);
      put-int(local-types.size, 4);
      put-int(designations.size, 4);
      for (t in times)
        put-int(t, time-size);
      end;
      for (index in time-types)
        put-int(index, 1);
      end;
      for (type in local-types)
        put-int(type[0], 4);
        put-int(type[1], 1);
        put-int(type[2], 1);
      end;
      put-string(designations);
      for (leap in leap-records)
        put-int(leap[0], time-size);
        put-int(leap[1], 4);
      end;
      for (flag in std-flags)
        put-int(flag, 1);
      end;
      for (flag in ut-flags)
        put-int(flag, 1);
      end;
    end;
  if (version = 1)
    put-block(4, transitions, transition-types, types, abbreviations, leaps,
              std-indicators, ut-indicators);
  else
    put-block(4, #[], #[], #[#[0, 0, 0]], "\0", #[], #[], #[]);
    put-block(8, transitions, transition-types, types, abbreviations, leaps,
              std-indicators, ut-indicators);
    if (footer)
      add!(out, 10);
      put-string(footer);
      add!(out, 10);
    end;
  end;
  as(<byte-vector>, out)
end function;

// The size of the stub version 1 block that make-tzif-bytes writes for version 2+, which
// is also the position of the second header.
define constant $stub-v1-size = 44 + 6 + 1;

define function make-test-tzif
    (name :: <string>, bytes :: <byte-vector>) => (tzif :: <tzif>)
  make(<tzif>, name: name, data: bytes, source: name)
end function;

define function load-test-zone
    (name :: <string>, bytes :: <byte-vector>) => (zone :: <aware-zone>)
  load-zone(make-test-tzif(name, bytes))
end function;

// Assert that at the UTC time `instant`, #[year, month, day, hour, minute, second], the
// zone has the given offset, abbreviation, and DST flag.
define function check-zone-at
    (zone :: <aware-zone>, instant :: <sequence>, offset :: <integer>,
     abbrev :: <string>, dst? :: <boolean>)
  let at = compose-time(instant[0], as(<month>, instant[1]), instant[2],
                        instant[3], instant[4], instant[5], 0);
  let where = format-to-string("%s at %s", zone.zone-name, instant);
  assert-equal(offset, zone-offset-seconds(at, zone),
               format-to-string("%s: offset", where));
  assert-equal(abbrev, zone-abbreviation(at, zone),
               format-to-string("%s: abbreviation", where));
  assert-equal(dst?, daylight-savings?(at, zone),
               format-to-string("%s: dst?", where));
end function;

// Assert that `zone`'s subzone number `index` (counting from the newest) is as given.
define function check-subzone
    (zone :: <aware-zone>, index :: <integer>, start :: <sequence>, offset :: <integer>,
     abbrev :: <string>, dst? :: <boolean>)
  let sub = zone.subzones[index];
  let where = format-to-string("%s subzone %d", zone.zone-name, index);
  assert-equal(compose-time(start[0], as(<month>, start[1]), start[2],
                            start[3], start[4], start[5], 0),
               sub.subzone-start-time,
               format-to-string("%s: start time", where));
  assert-equal(offset, sub.subzone-offset-seconds,
               format-to-string("%s: offset", where));
  assert-equal(abbrev, sub.subzone-abbrev,
               format-to-string("%s: abbreviation", where));
  assert-equal(dst?, sub.subzone-dst?,
               format-to-string("%s: dst?", where));
end function;

define test test-load-tzif-version-1 ()
  let tzif = make(<tzif>,
                  name: "UTC",
                  data: $version-1-example-bytes,
                  source: "$version-1-example-bytes");
  let zone = load-zone(tzif);   // mutates tzif
  assert-equal(1, tzif.tzif-version);
  assert-equal(272, tzif.tzif-end-of-v1-data);
  assert-equal(-1, tzif.tzif-end-of-v2-data); // no v2+ data
  assert-equal(1, tzif.tzif-is-utc-count);
  assert-equal(1, tzif.tzif-is-std-count);
  assert-equal(27, tzif.tzif-leap-count);
  assert-equal(0, tzif.tzif-time-count);
  assert-equal(1, tzif.tzif-type-count);
  assert-equal(4, tzif.tzif-char-count);
  assert-equal(1, zone.subzones.size);
  assert-equal($minimum-time, zone.subzones[0].subzone-start-time);
  // Version 1 files have no footer.
  assert-false(tzif.tzif-footer);
  assert-false(zone.zone-rule);
  check-zone-at(zone, #[1960, 1, 1, 0, 0, 0], 0, "UTC", #f);
  check-zone-at(zone, #[2020, 6, 1, 0, 0, 0], 0, "UTC", #f);
end test;

define test test-load-tzif-version-1-leap-seconds ()
  let tzif = make-test-tzif("UTC", $version-1-example-bytes);
  load-zone(tzif);
  let leaps = tzif.tzif-leap-seconds;
  assert-equal(27, leaps.size);
  // First and last records from RFC 9636 example B.1.
  assert-equal(78796800, leaps[0].leap-second-occurrence);
  assert-equal(1, leaps[0].leap-second-correction);
  assert-equal(1483228826, leaps[26].leap-second-occurrence);
  assert-equal(27, leaps[26].leap-second-correction);
  assert-false(tzif.tzif-leap-expiration);
  // The correction is cumulative, so each is one more than the one before it.
  for (i from 1 below leaps.size)
    assert-equal(leaps[i - 1].leap-second-correction + 1, leaps[i].leap-second-correction);
    assert-true(leaps[i - 1].leap-second-occurrence < leaps[i].leap-second-occurrence);
  end;
end test;

define test test-load-tzif-version-2 ()
  let tzif = make(<tzif>,
                  name: "Pacific/Honolulu",
                  data: $version-2-example-bytes,
                  source: "$version-2-example-bytes");
  let zone = load-zone(tzif);
  assert-equal(2, tzif.tzif-version);
  assert-equal(147, tzif.tzif-end-of-v1-data);
  assert-equal(322, tzif.tzif-end-of-v2-data);
  assert-equal(6, tzif.tzif-is-utc-count);
  assert-equal(6, tzif.tzif-is-std-count);
  assert-equal(0, tzif.tzif-leap-count);
  assert-equal(7, tzif.tzif-time-count);
  assert-equal(6, tzif.tzif-type-count);
  assert-equal(20, tzif.tzif-char-count);
  assert-equal(8, zone.subzones.size);
  assert-equal($minimum-time, zone.subzones[7].subzone-start-time);
  // The footer is "HST10", which has no DST so the last subzone says it all.
  assert-equal("HST10", tzif.tzif-footer.posix-tz-string);
  assert-false(zone.zone-rule);
  check-subzone(zone, 0, #[1947, 6, 8, 12, 30, 0], -36000, "HST", #f);
  check-subzone(zone, 1, #[1945, 9, 30, 11, 30, 0], -37800, "HST", #f);
  check-subzone(zone, 2, #[1945, 8, 14, 23, 0, 0], -34200, "HPT", #t);
  check-subzone(zone, 3, #[1942, 2, 9, 12, 30, 0], -34200, "HWT", #t);
  check-subzone(zone, 4, #[1933, 5, 21, 21, 30, 0], -37800, "HST", #f);
  check-subzone(zone, 5, #[1933, 4, 30, 12, 30, 0], -34200, "HDT", #t);
  check-subzone(zone, 6, #[1896, 1, 13, 22, 31, 26], -37800, "HST", #f);
  // The oldest subzone is time type 0, in effect until the first transition.
  assert-equal(-37886, zone.subzones[7].subzone-offset-seconds);
  assert-equal("LMT", zone.subzones[7].subzone-abbrev);
  check-zone-at(zone, #[1800, 1, 1, 0, 0, 0], -37886, "LMT", #f);
  check-zone-at(zone, #[1896, 1, 13, 22, 31, 25], -37886, "LMT", #f);
  check-zone-at(zone, #[1896, 1, 13, 22, 31, 26], -37800, "HST", #f);
  check-zone-at(zone, #[1933, 5, 4, 12, 0, 0], -34200, "HDT", #t);
  check-zone-at(zone, #[1942, 7, 1, 0, 0, 0], -34200, "HWT", #t);
  check-zone-at(zone, #[1945, 8, 15, 0, 0, 0], -34200, "HPT", #t);
  check-zone-at(zone, #[1945, 10, 1, 0, 0, 0], -37800, "HST", #f);
  check-zone-at(zone, #[1947, 6, 8, 12, 29, 59], -37800, "HST", #f);
  check-zone-at(zone, #[1947, 6, 8, 12, 30, 0], -36000, "HST", #f);
  check-zone-at(zone, #[2000, 1, 1, 0, 0, 0], -36000, "HST", #f);
  check-zone-at(zone, #[2500, 1, 1, 0, 0, 0], -36000, "HST", #f);
end test;

define test test-load-tzif-version-3 ()
  let tzif = make(<tzif>,
                  name: "Asia/Jerusalem",
                  data: $version-3-example-bytes,
                  source: "$version-3-example-bytes");
  let zone = load-zone(tzif);
  assert-equal(3, tzif.tzif-version);
  assert-equal(44, tzif.tzif-end-of-v1-data);
  assert-equal(109, tzif.tzif-end-of-v2-data);
  assert-equal(1, tzif.tzif-is-utc-count);
  assert-equal(1, tzif.tzif-is-std-count);
  assert-equal(0, tzif.tzif-leap-count);
  assert-equal(1, tzif.tzif-time-count);
  assert-equal(1, tzif.tzif-type-count);
  assert-equal(4, tzif.tzif-char-count);
  assert-equal(2, zone.subzones.size);
  assert-equal($minimum-time, zone.subzones[1].subzone-start-time);
  assert-equal(compose-time(2038, $january, 1, 0, 0, 0, 0),
               zone.subzones[0].subzone-start-time);
  // The footer's rules take over after the last transition, in 2038.
  let rule = zone.zone-rule;
  assert-true(rule);
  assert-equal("IST-2IDT,M3.4.4/26,M10.5.0", rule.posix-tz-string);
  assert-equal("IST", rule.posix-tz-std-abbrev);
  assert-equal("IDT", rule.posix-tz-dst-abbrev);
  assert-equal(7200, rule.posix-tz-std-offset);
  assert-equal(10800, rule.posix-tz-dst-offset);
  assert-true(rule.posix-tz-extended?);
  check-zone-at(zone, #[1990, 7, 1, 0, 0, 0], 7200, "IST", #f);
  check-zone-at(zone, #[2037, 12, 31, 23, 59, 59], 7200, "IST", #f);
  check-zone-at(zone, #[2038, 1, 1, 0, 0, 0], 7200, "IST", #f);
  check-zone-at(zone, #[2040, 1, 1, 0, 0, 0], 7200, "IST", #f);
  check-zone-at(zone, #[2040, 3, 22, 23, 59, 59], 7200, "IST", #f);
  check-zone-at(zone, #[2040, 3, 23, 0, 0, 0], 10800, "IDT", #t);
  check-zone-at(zone, #[2040, 7, 1, 0, 0, 0], 10800, "IDT", #t);
  check-zone-at(zone, #[2040, 10, 27, 22, 59, 59], 10800, "IDT", #t);
  check-zone-at(zone, #[2040, 10, 27, 23, 0, 0], 7200, "IST", #f);
end test;

define test test-load-tzif-file ()
  // Create the file
  let path = merge-locators(as(<file-locator>, "Hongkong"), test-temp-directory());
  with-open-file (stream = path, direction: #"output", element-type: <byte>)
    for (byte in $linux-hongkong-tzif-bytes)
      write-element(stream, byte);
    end;
  end;
  let zone = load-tzif-file("Hongkong", path);
  assert-equal("HKT", zone-abbreviation(time-now(), zone));
  assert-equal("Hongkong", zone.zone-name);
  // There are 70 transitions. The first one, at -2^59 seconds, is before $minimum-time so
  // it is merged into the oldest subzone.
  assert-equal(70, zone.subzones.size);
  assert-false(zone.zone-rule);
  check-subzone(zone, 0, #[1979, 10, 20, 18, 30, 0], 28800, "HKT", #f);
  check-subzone(zone, 1, #[1979, 5, 12, 19, 30, 0], 32400, "HKST", #t);
  check-subzone(zone, 2, #[1976, 10, 16, 18, 30, 0], 28800, "HKT", #f);
  check-subzone(zone, 3, #[1976, 4, 17, 19, 30, 0], 32400, "HKST", #t);
  check-subzone(zone, 4, #[1975, 10, 18, 18, 30, 0], 28800, "HKT", #f);
  check-subzone(zone, 5, #[1975, 4, 19, 19, 30, 0], 32400, "HKST", #t);
  check-subzone(zone, 6, #[1974, 10, 19, 18, 30, 0], 28800, "HKT", #f);
  check-subzone(zone, 68, #[1904, 10, 29, 17, 0, 0], 28800, "HKT", #f);
  check-zone-at(zone, #[1800, 1, 1, 0, 0, 0], 27402, "LMT", #f);
  check-zone-at(zone, #[1904, 10, 29, 17, 0, 0], 28800, "HKT", #f);
  check-zone-at(zone, #[1941, 12, 26, 0, 0, 0], 32400, "JST", #f);
  check-zone-at(zone, #[1946, 5, 1, 0, 0, 0], 32400, "HKST", #t);
  check-zone-at(zone, #[1955, 7, 1, 0, 0, 0], 32400, "HKST", #t);
  check-zone-at(zone, #[1970, 7, 1, 0, 0, 0], 32400, "HKST", #t);
  check-zone-at(zone, #[1979, 5, 12, 19, 29, 59], 28800, "HKT", #f);
  check-zone-at(zone, #[1979, 5, 12, 19, 30, 0], 32400, "HKST", #t);
  check-zone-at(zone, #[1979, 10, 20, 18, 30, 0], 28800, "HKT", #f);
  check-zone-at(zone, #[1990, 7, 1, 0, 0, 0], 28800, "HKT", #f);
  check-zone-at(zone, #[2024, 7, 1, 0, 0, 0], 28800, "HKT", #f);
  check-zone-at(zone, #[2500, 7, 1, 0, 0, 0], 28800, "HKT", #f);
end test;

define test test-load-tzif-file-not-tzif ()
  let path = merge-locators(as(<file-locator>, "NotTzif"), test-temp-directory());
  with-open-file (stream = path, direction: #"output", element-type: <byte>)
    for (char in "This is not a TZif file.\n")
      write-element(stream, as(<integer>, char));
    end;
  end;
  assert-signals(<not-tzif-format-error>, load-tzif-file("NotTzif", path));
end test;

define test test-load-zone-data ()
  assert-no-errors(load-all-zones());
end;

// --- Zones made with make-tzif-bytes, with the footer governing most or all times. ---
// The expected values were computed independently of this code, by Python's zoneinfo
// module or, for the day of the year rules that it gets wrong, directly from the
// POSIX definition.

// Footer after the last of two transitions, which are 2007 DST changes.
define test test-footer-new-york ()
  let zone = load-test-zone("Test/New_York",
                             make-tzif-bytes(version: 3,
                                 transitions: #[1173596400, 1194156000],
                                 transition-types: #[1, 0],
                                 types: #[#[-18000, 0, 0], #[-14400, 1, 4]],
                                 abbreviations: "EST\0EDT\0",
                                 std-indicators: #[1, 0],
                                 ut-indicators: #[0, 0],
                                 footer: "EST5EDT,M3.2.0,M11.1.0"));
  check-zone-at(zone, #[1900, 1, 1, 0, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2000, 1, 1, 0, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2007, 3, 11, 6, 59, 59], -18000, "EST", #f);
  check-zone-at(zone, #[2007, 3, 11, 7, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2007, 7, 1, 12, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2007, 11, 4, 5, 59, 59], -14400, "EDT", #t);
  check-zone-at(zone, #[2007, 11, 4, 6, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2008, 1, 1, 0, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2008, 3, 9, 6, 59, 59], -18000, "EST", #f);
  check-zone-at(zone, #[2008, 3, 9, 7, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2008, 11, 2, 5, 59, 59], -14400, "EDT", #t);
  check-zone-at(zone, #[2008, 11, 2, 6, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2030, 1, 15, 12, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2030, 3, 10, 6, 59, 59], -18000, "EST", #f);
  check-zone-at(zone, #[2030, 3, 10, 7, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2030, 7, 4, 12, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2030, 11, 3, 5, 59, 59], -14400, "EDT", #t);
  check-zone-at(zone, #[2030, 11, 3, 6, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2031, 3, 9, 7, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2400, 1, 1, 0, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2400, 7, 1, 12, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2430, 7, 1, 12, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[9000, 7, 1, 12, 0, 0], -14400, "EDT", #t);
end test;

// No transitions at all, so the footer rules apply to every time. DST spans new year.
define test test-footer-sydney ()
  let zone = load-test-zone("Test/Sydney",
                             make-tzif-bytes(version: 2,
                                 types: #[#[36000, 0, 0]],
                                 abbreviations: "AEST\0",
                                 footer: "AEST-10AEDT,M10.1.0,M4.1.0/3"));
  check-zone-at(zone, #[1900, 1, 15, 0, 0, 0], 39600, "AEDT", #t);
  check-zone-at(zone, #[1900, 7, 1, 0, 0, 0], 36000, "AEST", #f);
  check-zone-at(zone, #[1970, 1, 1, 0, 0, 0], 39600, "AEDT", #t);
  check-zone-at(zone, #[2030, 1, 15, 0, 0, 0], 39600, "AEDT", #t);
  check-zone-at(zone, #[2030, 4, 6, 15, 59, 59], 39600, "AEDT", #t);
  check-zone-at(zone, #[2030, 4, 6, 16, 0, 0], 36000, "AEST", #f);
  check-zone-at(zone, #[2030, 7, 1, 0, 0, 0], 36000, "AEST", #f);
  check-zone-at(zone, #[2030, 10, 5, 15, 59, 59], 36000, "AEST", #f);
  check-zone-at(zone, #[2030, 10, 5, 16, 0, 0], 39600, "AEDT", #t);
  check-zone-at(zone, #[2030, 12, 31, 23, 59, 59], 39600, "AEDT", #t);
  check-zone-at(zone, #[2031, 1, 1, 0, 0, 0], 39600, "AEDT", #t);
  check-zone-at(zone, #[2400, 1, 15, 0, 0, 0], 39600, "AEDT", #t);
  check-zone-at(zone, #[2400, 7, 1, 0, 0, 0], 36000, "AEST", #f);
end test;

// Transition hours past 24, which needs version 3.
define test test-footer-jerusalem-rules ()
  let zone = load-test-zone("Test/Jerusalem",
                             make-tzif-bytes(version: 3,
                                 transitions: #[2145916800],
                                 transition-types: #[0],
                                 types: #[#[7200, 0, 0]],
                                 abbreviations: "IST\0",
                                 std-indicators: #[1],
                                 ut-indicators: #[1],
                                 footer: "IST-2IDT,M3.4.4/26,M10.5.0"));
  check-zone-at(zone, #[2020, 7, 1, 0, 0, 0], 7200, "IST", #f);
  check-zone-at(zone, #[2037, 12, 31, 23, 59, 59], 7200, "IST", #f);
  check-zone-at(zone, #[2038, 1, 1, 0, 0, 0], 7200, "IST", #f);
  check-zone-at(zone, #[2040, 1, 1, 0, 0, 0], 7200, "IST", #f);
  check-zone-at(zone, #[2040, 3, 22, 23, 59, 59], 7200, "IST", #f);
  check-zone-at(zone, #[2040, 3, 23, 0, 0, 0], 10800, "IDT", #t);
  check-zone-at(zone, #[2040, 7, 1, 0, 0, 0], 10800, "IDT", #t);
  check-zone-at(zone, #[2040, 10, 27, 22, 59, 59], 10800, "IDT", #t);
  check-zone-at(zone, #[2040, 10, 27, 23, 0, 0], 7200, "IST", #f);
  check-zone-at(zone, #[2040, 12, 1, 0, 0, 0], 7200, "IST", #f);
end test;

// Negative transition hours, which needs version 3.
define test test-footer-nuuk-negative-hours ()
  let zone = load-test-zone("Test/Nuuk",
                             make-tzif-bytes(version: 3,
                                 types: #[#[-10800, 0, 0]],
                                 abbreviations: "-03\0",
                                 footer: "<-03>3<-02>,M3.5.0/-2,M10.5.0/-1"));
  check-zone-at(zone, #[2030, 1, 15, 0, 0, 0], -10800, "-03", #f);
  check-zone-at(zone, #[2030, 3, 31, 0, 59, 59], -10800, "-03", #f);
  check-zone-at(zone, #[2030, 3, 31, 1, 0, 0], -7200, "-02", #t);
  check-zone-at(zone, #[2030, 7, 1, 0, 0, 0], -7200, "-02", #t);
  check-zone-at(zone, #[2030, 10, 27, 0, 59, 59], -7200, "-02", #t);
  check-zone-at(zone, #[2030, 10, 27, 1, 0, 0], -10800, "-03", #f);
  check-zone-at(zone, #[2030, 12, 1, 0, 0, 0], -10800, "-03", #f);
end test;

// A zero-based day of the year, which counts February 29, and a one-based Julian day, which doesn't.
define test test-footer-julian-days ()
  let zone = load-test-zone("Test/Julian",
                             make-tzif-bytes(version: 2,
                                 types: #[#[-18000, 0, 0]],
                                 abbreviations: "EST\0",
                                 footer: "EST5EDT,59/2,J305/2"));
  check-zone-at(zone, #[2031, 2, 28, 12, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2031, 3, 1, 6, 59, 59], -18000, "EST", #f);
  check-zone-at(zone, #[2031, 3, 1, 7, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2032, 2, 29, 6, 59, 59], -18000, "EST", #f);
  check-zone-at(zone, #[2032, 2, 29, 7, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2032, 3, 1, 12, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2031, 11, 1, 5, 59, 59], -14400, "EDT", #t);
  check-zone-at(zone, #[2031, 11, 1, 6, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2032, 11, 1, 5, 59, 59], -14400, "EDT", #t);
  check-zone-at(zone, #[2032, 11, 1, 6, 0, 0], -18000, "EST", #f);
end test;

// One-based Julian days never count February 29.
define test test-footer-julian-1-leap ()
  let zone = load-test-zone("Test/Julian1",
                             make-tzif-bytes(version: 2,
                                 types: #[#[-18000, 0, 0]],
                                 abbreviations: "EST\0",
                                 footer: "EST5EDT,J60/2,J300/2"));
  check-zone-at(zone, #[2031, 2, 28, 12, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2031, 3, 1, 6, 59, 59], -18000, "EST", #f);
  check-zone-at(zone, #[2031, 3, 1, 7, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2032, 2, 29, 12, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2032, 3, 1, 6, 59, 59], -18000, "EST", #f);
  check-zone-at(zone, #[2032, 3, 1, 7, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2032, 10, 26, 5, 59, 59], -14400, "EDT", #t);
  check-zone-at(zone, #[2032, 10, 26, 6, 0, 0], -14400, "EDT", #t);
end test;

// DST is one hour ahead of standard time if no offset is given for it.
define test test-footer-default-dst-offset ()
  let zone = load-test-zone("Test/DefaultDst",
                             make-tzif-bytes(version: 2,
                                 types: #[#[-7200, 0, 0]],
                                 abbreviations: "AAA\0",
                                 footer: "AAA2BBB,M3.2.0,M11.1.0"));
  check-zone-at(zone, #[2030, 1, 15, 0, 0, 0], -7200, "AAA", #f);
  check-zone-at(zone, #[2030, 7, 1, 0, 0, 0], -3600, "BBB", #t);
  check-zone-at(zone, #[2030, 3, 10, 3, 59, 59], -7200, "AAA", #f);
  check-zone-at(zone, #[2030, 3, 10, 4, 0, 0], -3600, "BBB", #t);
  check-zone-at(zone, #[2030, 11, 3, 2, 59, 59], -3600, "BBB", #t);
  check-zone-at(zone, #[2030, 11, 3, 3, 0, 0], -7200, "AAA", #f);
end test;

// No rules after the DST name gives the current US rules.
define test test-footer-default-rules ()
  let zone = load-test-zone("Test/DefaultRules",
                             make-tzif-bytes(version: 2,
                                 types: #[#[-18000, 0, 0]],
                                 abbreviations: "EST\0",
                                 footer: "EST5EDT"));
  check-zone-at(zone, #[2030, 1, 15, 0, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[2030, 7, 1, 0, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2030, 3, 10, 6, 59, 59], -18000, "EST", #f);
  check-zone-at(zone, #[2030, 3, 10, 7, 0, 0], -14400, "EDT", #t);
end test;

// Week 5 is the last such weekday in the month, even when there are only four.
define test test-footer-last-week ()
  let zone = load-test-zone("Test/LastWeek",
                             make-tzif-bytes(version: 2,
                                 types: #[#[3600, 0, 0]],
                                 abbreviations: "CET\0",
                                 footer: "CET-1CEST,M3.5.0,M10.5.0/3"));
  check-zone-at(zone, #[2030, 3, 31, 0, 59, 59], 3600, "CET", #f);
  check-zone-at(zone, #[2030, 3, 31, 1, 0, 0], 7200, "CEST", #t);
  check-zone-at(zone, #[2031, 3, 30, 0, 59, 59], 3600, "CET", #f);
  check-zone-at(zone, #[2031, 3, 30, 1, 0, 0], 7200, "CEST", #t);
  check-zone-at(zone, #[2030, 10, 27, 0, 59, 59], 7200, "CEST", #t);
  check-zone-at(zone, #[2030, 10, 27, 1, 0, 0], 3600, "CET", #f);
  check-zone-at(zone, #[2024, 2, 29, 12, 0, 0], 3600, "CET", #f);
end test;

// With no transitions and no DST, the footer is used instead of time type 0.
define test test-footer-footer-only-standard ()
  let zone = load-test-zone("Test/Footer",
                             make-tzif-bytes(version: 2,
                                 types: #[#[0, 0, 0]],
                                 abbreviations: "UTC\0",
                                 footer: "<+0530>-5:30"));
  check-zone-at(zone, #[1900, 1, 1, 0, 0, 0], 19800, "+0530", #f);
  check-zone-at(zone, #[2030, 7, 1, 0, 0, 0], 19800, "+0530", #f);
end test;

// An empty footer leaves the zone with just time type 0.
define test test-footer-no-footer-no-transitions ()
  let zone = load-test-zone("Test/UTC",
                             make-tzif-bytes(version: 2,
                                 types: #[#[0, 0, 0]],
                                 abbreviations: "UTC\0",
                                 footer: ""));
  check-zone-at(zone, #[1900, 1, 1, 0, 0, 0], 0, "UTC", #f);
  check-zone-at(zone, #[2030, 7, 1, 0, 0, 0], 0, "UTC", #f);
end test;

// Transitions but an empty footer: the last subzone lasts forever.
define test test-footer-transitions-only-empty-footer ()
  let zone = load-test-zone("Test/Empty",
                             make-tzif-bytes(version: 2,
                                 transitions: #[631152000, 946684800],
                                 transition-types: #[1, 2],
                                 types: #[#[3600, 0, 0], #[7200, 1, 4], #[10800, 0, 9]],
                                 abbreviations: "AAA\0BBB\0CCC\0",
                                 footer: ""));
  check-zone-at(zone, #[1980, 1, 1, 0, 0, 0], 3600, "AAA", #f);
  check-zone-at(zone, #[1989, 12, 31, 23, 59, 59], 3600, "AAA", #f);
  check-zone-at(zone, #[1990, 1, 1, 0, 0, 0], 7200, "BBB", #t);
  check-zone-at(zone, #[1999, 12, 31, 23, 59, 59], 7200, "BBB", #t);
  check-zone-at(zone, #[2000, 1, 1, 0, 0, 0], 10800, "CC", #f);
  check-zone-at(zone, #[2500, 1, 1, 0, 0, 0], 10800, "CC", #f);
end test;

// Always DST; the end of DST and the start of the next DST are at the same instant.
define test test-footer-all-year-dst ()
  let zone = load-test-zone("Test/AllYearDst",
                             make-tzif-bytes(version: 2,
                                 types: #[#[-10800, 0, 0]],
                                 abbreviations: "XXX\0",
                                 footer: "XXX3EDT4,0/0,J365/23"));
  check-zone-at(zone, #[2030, 1, 1, 2, 59, 59], -14400, "EDT", #t);
  check-zone-at(zone, #[2030, 1, 1, 3, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2030, 7, 1, 0, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2032, 12, 31, 23, 59, 59], -14400, "EDT", #t);
  check-zone-at(zone, #[2033, 1, 1, 0, 0, 0], -14400, "EDT", #t);
end test;

// --- The footer rule in more detail ---

// A zone that has two transitions in 2007, the last of which is where the footer starts to
// be used.
define function new-york-zone () => (zone :: <aware-zone>)
  load-test-zone("Test/New_York",
                 make-tzif-bytes(version: 3,
                                 transitions: #[1173596400, 1194156000],
                                 transition-types: #[1, 0],
                                 types: #[#[-18000, 0, 0], #[-14400, 1, 4]],
                                 abbreviations: "EST\0EDT\0",
                                 footer: "EST5EDT,M3.2.0,M11.1.0"))
end function;

define test test-footer-subzone-start-times ()
  let zone = new-york-zone();
  assert-true(zone.zone-rule);
  assert-equal(3, zone.subzones.size);
  // The rule applies from the start of the newest subzone, which is the last transition.
  assert-equal(compose-time(2007, $november, 4, 6, 0, 0, 0),
               zone.subzones[0].subzone-start-time);

  // After that, the subzones are made up from the rule and start at each DST change.
  let summer = zone-subzone(zone, compose-time(2030, $july, 4, 12, 0, 0, 0));
  assert-equal(compose-time(2030, $march, 10, 7, 0, 0, 0), summer.subzone-start-time);
  assert-equal("EDT", summer.subzone-abbrev);
  assert-equal(-14400, summer.subzone-offset-seconds);
  assert-true(summer.subzone-dst?);

  let winter = zone-subzone(zone, compose-time(2030, $january, 15, 12, 0, 0, 0));
  assert-equal(compose-time(2029, $november, 4, 6, 0, 0, 0), winter.subzone-start-time);
  assert-equal("EST", winter.subzone-abbrev);
  assert-equal(-18000, winter.subzone-offset-seconds);
  assert-false(winter.subzone-dst?);

  // The instant of a change belongs to the subzone that starts there.
  let at-change = zone-subzone(zone, compose-time(2030, $march, 10, 7, 0, 0, 0));
  assert-equal(compose-time(2030, $march, 10, 7, 0, 0, 0), at-change.subzone-start-time);

  // Before the last transition the rule isn't used.
  let before = zone-subzone(zone, compose-time(2007, $july, 1, 0, 0, 0, 0));
  assert-equal(compose-time(2007, $march, 11, 7, 0, 0, 0), before.subzone-start-time);
end test;

// The Gregorian calendar repeats every 400 years, which is used to keep the arithmetic small.
// Make sure that doesn't change the answers.
define test test-footer-far-from-now ()
  let zone = new-york-zone();
  for (year in #[2030, 2430, 2830, 12030, 70030])
    check-zone-at(zone, vector(year, 1, 15, 12, 0, 0), -18000, "EST", #f);
    check-zone-at(zone, vector(year, 7, 4, 12, 0, 0), -14400, "EDT", #t);
    check-zone-at(zone, vector(year, 3, 10, 6, 59, 59), -18000, "EST", #f);
    check-zone-at(zone, vector(year, 3, 10, 7, 0, 0), -14400, "EDT", #t);
  end;
  let summer = zone-subzone(zone, compose-time(2430, $july, 4, 12, 0, 0, 0));
  assert-equal(compose-time(2430, $march, 10, 7, 0, 0, 0), summer.subzone-start-time);
  // The extremes of time don't cause any trouble.
  for (extreme in vector($minimum-time, $maximum-time))
    assert-no-errors(zone-offset-seconds(extreme, zone));
    assert-true(member?(zone-offset-seconds(extreme, zone), #[-18000, -14400]));
  end;
  let sydney = load-test-zone("Test/Sydney",
                              make-tzif-bytes(types: #[#[36000, 0, 0]],
                                              abbreviations: "AEST\0",
                                              footer: "AEST-10AEDT,M10.1.0,M4.1.0/3"));
  for (extreme in vector($minimum-time, $maximum-time))
    assert-no-errors(zone-offset-seconds(extreme, sydney));
    assert-true(member?(zone-offset-seconds(extreme, sydney), #[36000, 39600]));
  end;
  // A period that began before the earliest representable time starts there.
  assert-equal($minimum-time, zone-subzone(sydney, $minimum-time).subzone-start-time);
end test;

define test test-aware-zone-rule ()
  let rule = parse-posix-tz("EST5EDT,M3.2.0,M11.1.0");
  let zone = make(<aware-zone>,
                  name: "Zone",
                  subzones: vector(make(<subzone>,
                                        start-time: $epoch,
                                        offset-seconds: -18000,
                                        abbrev: "EST",
                                        dst?: #f)),
                  rule: rule);
  assert-equal(rule, zone.zone-rule);
  // The rule is in charge from the start of the newest subzone on.
  check-zone-at(zone, #[1970, 1, 1, 0, 0, 0], -18000, "EST", #f);
  check-zone-at(zone, #[1970, 7, 1, 12, 0, 0], -14400, "EDT", #t);
  check-zone-at(zone, #[2030, 7, 1, 12, 0, 0], -14400, "EDT", #t);
  // Before that, the oldest subzone is used no matter what the rule says.
  check-zone-at(zone, #[1969, 7, 1, 12, 0, 0], -18000, "EST", #f);

  // Without a rule the newest subzone lasts forever.
  let no-rule = make(<aware-zone>,
                     name: "No rule",
                     subzones: vector(make(<subzone>,
                                           start-time: $epoch,
                                           offset-seconds: -18000,
                                           abbrev: "EST",
                                           dst?: #f)));
  assert-false(no-rule.zone-rule);
  check-zone-at(no-rule, #[2030, 7, 1, 12, 0, 0], -18000, "EST", #f);
end test;

define test test-posix-tz-period ()
  let tz = parse-posix-tz("EST5EDT,M3.2.0,M11.1.0");
  local method period-at (year, month, day, hour)
          let at = compose-time(year, as(<month>, month), day, hour, 0, 0, 0);
          posix-tz-period(tz, at.%microseconds)
        end method;
  local method micros (year, month, day, hour)
          compose-time(year, month, day, hour, 0, 0, 0).%microseconds
        end method;

  let (start, offset, abbrev, dst?) = period-at(2030, 7, 4, 12);
  assert-equal(micros(2030, $march, 10, 7), start);
  assert-equal(-14400, offset);
  assert-equal("EDT", abbrev);
  assert-true(dst?);

  let (start, offset, abbrev, dst?) = period-at(2030, 1, 15, 12);
  assert-equal(micros(2029, $november, 4, 6), start);
  assert-equal(-18000, offset);
  assert-equal("EST", abbrev);
  assert-false(dst?);

  // Same thing four centuries later.
  let (start, offset, abbrev, dst?) = period-at(2430, 7, 4, 12);
  assert-equal(micros(2430, $march, 10, 7), start);
  assert-equal("EDT", abbrev);
end test;

// --- Parsing TZ strings ---

// FreeBSD's "Factory" zone uses a sentence, with spaces, as its abbreviation.
define test test-parse-posix-tz-liberal-quoted-abbreviation ()
  let tz = parse-posix-tz("<Local time zone must be set--use tzsetup>0");
  assert-equal("Local time zone must be set--use tzsetup", tz.posix-tz-std-abbrev);
  assert-equal(0, tz.posix-tz-std-offset);
end test;

define test test-parse-posix-tz-standard-time-only ()
  let tz = parse-posix-tz("HST10");
  assert-equal("HST10", tz.posix-tz-string);
  assert-equal("HST", tz.posix-tz-std-abbrev);
  // POSIX offsets are positive west of UTC. Ours are positive east of UTC.
  assert-equal(-36000, tz.posix-tz-std-offset);
  assert-equal(-36000, tz.posix-tz-dst-offset);
  assert-false(tz.posix-tz-dst-abbrev);
  assert-false(tz.posix-tz-start-rule);
  assert-false(tz.posix-tz-end-rule);
  assert-false(tz.posix-tz-extended?);

  let east = parse-posix-tz("CST-8");
  assert-equal("CST", east.posix-tz-std-abbrev);
  assert-equal(28800, east.posix-tz-std-offset);

  assert-equal(0, parse-posix-tz("UTC0").posix-tz-std-offset);
  assert-equal(0, parse-posix-tz("UTC+0").posix-tz-std-offset);
  assert-equal(-18000, parse-posix-tz("EST+5").posix-tz-std-offset);

  // Minutes and seconds.
  assert-equal(19800, parse-posix-tz("IST-5:30").posix-tz-std-offset);
  assert-equal(75, parse-posix-tz("LMT-0:01:15").posix-tz-std-offset);
  assert-equal(-(3 * 3600 + 25 * 60 + 45), parse-posix-tz("AAA3:25:45").posix-tz-std-offset);

  // Names in angle brackets may have digits and signs.
  let quoted = parse-posix-tz("<+0530>-5:30");
  assert-equal("+0530", quoted.posix-tz-std-abbrev);
  assert-equal(19800, quoted.posix-tz-std-offset);
  assert-equal("-03", parse-posix-tz("<-03>3").posix-tz-std-abbrev);
  assert-equal("AB1", parse-posix-tz("<AB1>0").posix-tz-std-abbrev);

  // The largest and smallest offsets that TZif allows.
  assert-equal($min-offset-seconds, parse-posix-tz("EST24:59:59").posix-tz-std-offset);
  assert-equal($max-offset-seconds, parse-posix-tz("EST-25:59:59").posix-tz-std-offset);
end test;

define test test-parse-posix-tz-dst ()
  let tz = parse-posix-tz("EST5EDT,M3.2.0,M11.1.0");
  assert-equal("EST", tz.posix-tz-std-abbrev);
  assert-equal("EDT", tz.posix-tz-dst-abbrev);
  assert-equal(-18000, tz.posix-tz-std-offset);
  // DST defaults to an hour ahead of standard time.
  assert-equal(-14400, tz.posix-tz-dst-offset);
  assert-false(tz.posix-tz-extended?);
  let start-rule = tz.posix-tz-start-rule;
  assert-equal(#"month-week-day", start-rule.tz-rule-kind);
  assert-equal(3, start-rule.tz-rule-month);
  assert-equal(2, start-rule.tz-rule-week);
  assert-equal(0, start-rule.tz-rule-day);
  assert-equal(2 * 3600, start-rule.tz-rule-seconds);    // the default time is 02:00
  let end-rule = tz.posix-tz-end-rule;
  assert-equal(#"month-week-day", end-rule.tz-rule-kind);
  assert-equal(11, end-rule.tz-rule-month);
  assert-equal(1, end-rule.tz-rule-week);
  assert-equal(0, end-rule.tz-rule-day);
  assert-equal(2 * 3600, end-rule.tz-rule-seconds);

  // An explicit DST offset and times.
  let nz = parse-posix-tz("NZST-12NZDT-13,M9.5.0/2:30,M4.1.0/3");
  assert-equal(43200, nz.posix-tz-std-offset);
  assert-equal(46800, nz.posix-tz-dst-offset);
  assert-equal(9, nz.posix-tz-start-rule.tz-rule-month);
  assert-equal(5, nz.posix-tz-start-rule.tz-rule-week);
  assert-equal(2 * 3600 + 30 * 60, nz.posix-tz-start-rule.tz-rule-seconds);
  assert-equal(3 * 3600, nz.posix-tz-end-rule.tz-rule-seconds);

  // DST that is only half an hour ahead of standard time (Lord Howe Island).
  let lord-howe = parse-posix-tz("<+1030>-10:30<+11>-11,M10.1.0,M4.1.0");
  assert-equal("+1030", lord-howe.posix-tz-std-abbrev);
  assert-equal(37800, lord-howe.posix-tz-std-offset);
  assert-equal(39600, lord-howe.posix-tz-dst-offset);
end test;

define test test-parse-posix-tz-rule-kinds ()
  let tz = parse-posix-tz("EST5EDT,J60/1,300/3:30:15");
  assert-equal(#"julian-1", tz.posix-tz-start-rule.tz-rule-kind);
  assert-equal(60, tz.posix-tz-start-rule.tz-rule-day);
  assert-equal(3600, tz.posix-tz-start-rule.tz-rule-seconds);
  assert-equal(#"julian-0", tz.posix-tz-end-rule.tz-rule-kind);
  assert-equal(300, tz.posix-tz-end-rule.tz-rule-day);
  assert-equal(3 * 3600 + 30 * 60 + 15, tz.posix-tz-end-rule.tz-rule-seconds);
  assert-false(tz.posix-tz-extended?);

  // Day 0 is January 1 and J365 is December 31.
  let edges = parse-posix-tz("EST5EDT,0,J365");
  assert-equal(0, edges.posix-tz-start-rule.tz-rule-day);
  assert-equal(365, edges.posix-tz-end-rule.tz-rule-day);
  assert-equal(365, parse-posix-tz("EST5EDT,0,365").posix-tz-end-rule.tz-rule-day);

  // No rules means the default US rules.
  let defaults = parse-posix-tz("EST5EDT");
  assert-equal("EDT", defaults.posix-tz-dst-abbrev);
  assert-equal(3, defaults.posix-tz-start-rule.tz-rule-month);
  assert-equal(2, defaults.posix-tz-start-rule.tz-rule-week);
  assert-equal(11, defaults.posix-tz-end-rule.tz-rule-month);
  assert-equal(1, defaults.posix-tz-end-rule.tz-rule-week);

  // Only some hours need the RFC 9636 extension, which is for TZif version 3 and up.
  assert-false(parse-posix-tz("EST5EDT,M3.2.0/0,M11.1.0/24").posix-tz-extended?);
  assert-true(parse-posix-tz("EST5EDT,M3.2.0/25,M11.1.0").posix-tz-extended?);
  assert-true(parse-posix-tz("EST5EDT,M3.2.0,M11.1.0/-1").posix-tz-extended?);
  assert-true(parse-posix-tz("EST5EDT,M3.2.0/167:59:59,M11.1.0").posix-tz-extended?);
  let extended = parse-posix-tz("<-03>3<-02>,M3.5.0/-2,M10.5.0/-1");
  assert-equal("-03", extended.posix-tz-std-abbrev);
  assert-equal("-02", extended.posix-tz-dst-abbrev);
  assert-equal(-7200, extended.posix-tz-start-rule.tz-rule-seconds);
  assert-equal(-3600, extended.posix-tz-end-rule.tz-rule-seconds);
  assert-equal(26 * 3600,
               parse-posix-tz("IST-2IDT,M3.4.4/26,M10.5.0").posix-tz-start-rule.tz-rule-seconds);
end test;

define test test-parse-posix-tz-errors ()
  for (string in #["",
                   "E",
                   "ES5",           // standard abbreviation too short
                   "EST",           // missing offset
                   "EST5:",         // missing minutes
                   "EST5:60",
                   "EST5:00:60",
                   "EST25",         // offsets are limited to what TZif allows
                   "EST-26",
                   "EST5EDT,M13.1.0,M11.1.0",
                   "EST5EDT,M0.1.0,M11.1.0",
                   "EST5EDT,M3.0.0,M11.1.0",
                   "EST5EDT,M3.6.0,M11.1.0",
                   "EST5EDT,M3.2.7,M11.1.0",
                   "EST5EDT,M3.2,M11.1.0",
                   "EST5EDT,M3,M11.1.0",
                   "EST5EDT,J0,J300",
                   "EST5EDT,J366,J300",
                   "EST5EDT,366,300",
                   "EST5EDT,M3.2.0",            // end rule is required
                   "EST5EDT,M3.2.0,",
                   "EST5EDT,M3.2.0,M11.1.0,",
                   "EST5EDT,M3.2.0,M11.1.0x",
                   "EST5EDT,M3.2.0/168,M11.1.0",
                   "EST5EDT,M3.2.0/1:60,M11.1.0",
                   "EST5EDT,M3.2.0/,M11.1.0",
                   "EST5EDT,X3.2.0,M11.1.0",
                   "EST5 EDT",
                   "EST5ED",
                   "<EST5",         // unterminated quote
                   "<>5",
                   "<EST>",
                   "EST5<EDT",
                   "EST5EDT4EDT",
                   "EST1234567890"])
    assert-signals(<posix-tz-error>, parse-posix-tz(string),
                   format-to-string("parsing %=", string));
  end;
end test;

// --- Checking TZif data ---

define function string-bytes (string :: <string>) => (bytes :: <byte-vector>)
  map-as(<byte-vector>, curry(as, <integer>), string)
end function;

define test test-tzif-not-tzif ()
  assert-signals(<not-tzif-format-error>, load-test-zone("x", as(<byte-vector>, #[])));
  assert-signals(<not-tzif-format-error>, load-test-zone("x", string-bytes("TZi")));
  assert-signals(<not-tzif-format-error>,
                 load-test-zone("x", string-bytes("This is certainly not a TZif file.\n")));
  assert-signals(<not-tzif-format-error>,
                 load-test-zone("x", string-bytes("tzif2 and the wrong case")));
  // The magic number has to come first.
  assert-signals(<not-tzif-format-error>,
                 load-test-zone("x", as(<byte-vector>,
                                        concatenate(string-bytes("  "), make-tzif-bytes()))));
end test;

define test test-tzif-versions ()
  for (version in #[1, 2, 3, 4])
    let tzif = make-test-tzif("Test/UTC", make-tzif-bytes(version: version));
    assert-no-errors(load-zone(tzif));
    assert-equal(version, tzif.tzif-version);
  end;
  // None of these is a version. (Version 1 is a NUL, not '1'.)
  for (version-char in "1056x")
    let bytes = make-tzif-bytes(version: 2);
    bytes[4] := as(<integer>, version-char);
    assert-signals(<tzif-error>, load-test-zone("x", bytes),
                   format-to-string("version %=", version-char));
    let bytes = make-tzif-bytes(version: 1);
    bytes[4] := as(<integer>, version-char);
    assert-signals(<tzif-error>, load-test-zone("x", bytes),
                   format-to-string("version %=", version-char));
  end;
  // The first and second headers must agree.
  let bytes = make-tzif-bytes(version: 2);
  bytes[$stub-v1-size + 4] := as(<integer>, '3');
  assert-signals(<tzif-error>, load-test-zone("x", bytes));
  // The second header is required for version 2 and up.
  assert-signals(<tzif-error>,
                 load-test-zone("x", copy-sequence(make-tzif-bytes(version: 3),
                                                   end: $stub-v1-size)));
end test;

define test test-tzif-truncated ()
  let bytes = make-tzif-bytes(version: 3,
                              transitions: #[100, 200],
                              transition-types: #[0, 1],
                              types: #[#[0, 0, 0], #[3600, 1, 4]],
                              abbreviations: "AAA\0BBB\0",
                              footer: "");
  assert-no-errors(load-test-zone("x", bytes));
  // Cutting the file off anywhere is an error, but never a bad array index or similar.
  for (size from 4 below bytes.size)
    assert-signals(<tzif-error>, load-test-zone("x", copy-sequence(bytes, end: size)),
                   format-to-string("file truncated to %d bytes", size));
  end;
end test;

define test test-tzif-counts ()
  // There must be at least one local time type and one character of designations.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(types: #[], abbreviations: "UTC\0")));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(types: #[#[0, 0, 0]], abbreviations: "")));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(version: 1, types: #[],
                                                     abbreviations: "UTC\0")));
  // The number of indicators is zero or the number of local time types.
  for (version in #[1, 2])
    assert-no-errors(load-test-zone("x", make-tzif-bytes(version: version)));
    assert-no-errors(load-test-zone("x", make-tzif-bytes(version: version,
                                                         std-indicators: #[1],
                                                         ut-indicators: #[1])));
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version,
                                                       std-indicators: #[0, 0])));
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version,
                                                       ut-indicators: #[0, 0])));
  end;
  // A count that is too large for the file, or for a signed 32 bit integer.
  let bytes = make-tzif-bytes();
  bytes[$stub-v1-size + 35] := 100;                   // second header timecnt, low byte
  assert-signals(<tzif-error>, load-test-zone("x", bytes));
  let bytes = make-tzif-bytes();
  bytes[$stub-v1-size + 32] := 255;                   // second header timecnt, high byte: negative
  assert-signals(<tzif-error>, load-test-zone("x", bytes));
end test;

define test test-tzif-local-time-types ()
  // The first of the two local time types is used before the first transition.
  let zone = load-test-zone("Test/Types",
                            make-tzif-bytes(transitions: #[1000],
                                            transition-types: #[1],
                                            types: #[#[-3600, 0, 4], #[7200, 1, 0]],
                                            abbreviations: "AAA\0BBB\0",
                                            footer: ""));
  check-zone-at(zone, #[1969, 1, 1, 0, 0, 0], -3600, "BBB", #f);
  check-zone-at(zone, #[1970, 1, 1, 0, 0, 0], -3600, "BBB", #f);
  check-zone-at(zone, #[1970, 1, 1, 0, 16, 40], 7200, "AAA", #t);
  check-zone-at(zone, #[2100, 1, 1, 0, 0, 0], 7200, "AAA", #t);

  // Designations may share suffixes. The index is of any character, not only the first
  // in a string.
  let overlap = load-test-zone("Test/Overlap",
                               make-tzif-bytes(types: #[#[0, 0, 1]],
                                               abbreviations: "xUTC\0"));
  check-zone-at(overlap, #[2000, 1, 1, 0, 0, 0], 0, "UTC", #f);
  let suffix = load-test-zone("Test/Suffix",
                              make-tzif-bytes(types: #[#[0, 0, 2]],
                                              abbreviations: "EDT\0"));
  check-zone-at(suffix, #[2000, 1, 1, 0, 0, 0], 0, "T", #f);

  // utoff of an unusual number of seconds
  let odd = load-test-zone("Test/Odd",
                           make-tzif-bytes(types: #[#[-37886, 0, 0]], abbreviations: "LMT\0"));
  check-zone-at(odd, #[2000, 1, 1, 0, 0, 0], -37886, "LMT", #f);

  // isdst is 0 or 1.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(types: #[#[0, 2, 0]])));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(types: #[#[0, 255, 0]])));
  // utoff must not be -2^31 and has to be a valid offset, as for any other subzone.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(types: #[#[-2147483648, 0, 0]])));
  assert-signals(<time-error>,
                 load-test-zone("x", make-tzif-bytes(types: vector(vector($max-offset-seconds + 1, 0, 0)))));
  assert-no-errors(load-test-zone("x", make-tzif-bytes(types: vector(vector($max-offset-seconds, 0, 0)))));
  assert-signals(<time-error>,
                 load-test-zone("x", make-tzif-bytes(types: vector(vector($min-offset-seconds - 1, 0, 0)))));
  assert-no-errors(load-test-zone("x", make-tzif-bytes(types: vector(vector($min-offset-seconds, 0, 0)))));
  // The designation index has to be in the designations, and the designation has to end.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(types: #[#[0, 0, 4]],
                                                     abbreviations: "UTC\0")));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(types: #[#[0, 0, 0]],
                                                     abbreviations: "UTC")));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(types: #[#[0, 0, 5]],
                                                     abbreviations: "UTC\0")));
end test;

define test test-tzif-transitions ()
  // Transition types have to be local time types.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(transitions: #[100],
                                                     transition-types: #[1])));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(transitions: #[100],
                                                     transition-types: #[255])));
  assert-no-errors(load-test-zone("x", make-tzif-bytes(transitions: #[100],
                                                       transition-types: #[0])));
  // Transition times must be strictly increasing.
  let two-types = #[#[0, 0, 0], #[3600, 1, 0]];
  assert-no-errors(load-test-zone("x", make-tzif-bytes(transitions: #[100, 200],
                                                       transition-types: #[1, 0],
                                                       types: two-types)));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(transitions: #[100, 100],
                                                     transition-types: #[1, 0],
                                                     types: two-types)));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(transitions: #[200, 100],
                                                     transition-types: #[1, 0],
                                                     types: two-types)));
  // Version 1 transitions are 32 bit, so check that the sign works.
  let v1 = load-test-zone("Test/V1",
                          make-tzif-bytes(version: 1,
                                          transitions: #[-2147483647, 0, 2147483647],
                                          transition-types: #[1, 0, 1],
                                          types: two-types));
  // -2^31 is 1901-12-13T20:45:52Z, so the first transition is one second after that.
  check-zone-at(v1, #[1901, 12, 13, 20, 45, 52], 0, "UTC", #f);
  check-zone-at(v1, #[1901, 12, 13, 20, 45, 53], 3600, "UTC", #t);
  check-zone-at(v1, #[1969, 12, 31, 23, 59, 59], 3600, "UTC", #t);
  check-zone-at(v1, #[1970, 1, 1, 0, 0, 0], 0, "UTC", #f);
  // 2^31-1 is 2038-01-19T03:14:07Z, the last transition.
  check-zone-at(v1, #[2038, 1, 19, 3, 14, 6], 0, "UTC", #f);
  check-zone-at(v1, #[2038, 1, 19, 3, 14, 7], 3600, "UTC", #t);
  // 64 bit transitions far outside the range of 32 bit ones: roughly the years -124,000 and
  // 128,000. Both are also outside the range of <time>.
  let v2 = load-test-zone("Test/V2",
                          make-tzif-bytes(transitions: #[-4000000000000, 4000000000000],
                                          transition-types: #[1, 0],
                                          types: two-types));
  check-zone-at(v2, #[2000, 1, 1, 0, 0, 0], 3600, "UTC", #t);
  check-zone-at(v2, #[70000, 1, 1, 0, 0, 0], 3600, "UTC", #t);
  assert-equal(1, v2.subzones.size);
  assert-equal($minimum-time, v2.subzones[0].subzone-start-time);
end test;

// Transitions outside the range of <time>.
define test test-tzif-transitions-out-of-range ()
  let types = #[#[0, 0, 0], #[3600, 0, 0]];
  // The last of several transitions before $minimum-time is the one in effect.
  let early = load-test-zone("Test/Early",
                             make-tzif-bytes(transitions: #[-5000000000000, -4000000000000],
                                             transition-types: #[0, 1],
                                             types: types));
  assert-equal(1, early.subzones.size);
  check-zone-at(early, #[2000, 1, 1, 0, 0, 0], 3600, "UTC", #f);
  // The footer rule only applies after the last transition, so it is unused if that
  // transition is after $maximum-time.
  let late = load-test-zone("Test/Late",
                            make-tzif-bytes(transitions: #[0, 4000000000000],
                                            transition-types: #[1, 0],
                                            types: types,
                                            footer: "EST5EDT,M3.2.0,M11.1.0"));
  assert-false(late.zone-rule);
  check-zone-at(late, #[2030, 7, 1, 0, 0, 0], 3600, "UTC", #f);
  // Out of range transitions must still be in order.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(transitions: #[4000000000000, 0],
                                                     transition-types: #[1, 0],
                                                     types: types)));
end test;

define test test-tzif-indicators ()
  // Each of these is valid: standard time, wall time, or UT. (UT is also standard time.)
  for (flags in #[#[0, 0], #[1, 0], #[1, 1]])
    assert-no-errors(load-test-zone("x", make-tzif-bytes(std-indicators: vector(flags[0]),
                                                         ut-indicators: vector(flags[1]))));
  end;
  // Wall time and UT is not.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(std-indicators: #[0], ut-indicators: #[1])));
  // UT without any standard/wall indicators means UT and wall.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(ut-indicators: #[1])));
  assert-no-errors(load-test-zone("x", make-tzif-bytes(ut-indicators: #[0])));
  // Values other than 0 and 1.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(std-indicators: #[2])));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(std-indicators: #[1], ut-indicators: #[2])));
end test;

define test test-tzif-leap-seconds ()
  // Version 2 and 3 leap second records have 64 bit occurrence times.
  for (version in #[2, 3, 4])
    let tzif = make-test-tzif("Test/Leaps",
                              make-tzif-bytes(version: version,
                                              leaps: #[#[78796800, 1], #[94694401, 2],
                                                       #[126230402, 3], #[157766403, 2],
                                                       #[189302404, 1]]));
    load-zone(tzif);
    let leaps = tzif.tzif-leap-seconds;
    assert-equal(5, leaps.size);
    assert-equal(78796800, leaps[0].leap-second-occurrence);
    assert-equal(1, leaps[0].leap-second-correction);
    assert-equal(157766403, leaps[3].leap-second-occurrence);
    assert-equal(2, leaps[3].leap-second-correction);      // a negative leap second
    assert-equal(1, leaps[4].leap-second-correction);
    assert-false(tzif.tzif-leap-expiration);
  end;
  // The leap seconds don't change how the zone works.
  let zone = load-test-zone("Test/Leaps",
                            make-tzif-bytes(types: #[#[3600, 0, 0]],
                                            abbreviations: "ABC\0",
                                            leaps: #[#[78796800, 1]],
                                            footer: ""));
  check-zone-at(zone, #[2000, 1, 1, 0, 0, 0], 3600, "ABC", #f);
  // No leap seconds.
  let tzif = make-test-tzif("Test/NoLeaps", make-tzif-bytes());
  load-zone(tzif);
  assert-equal(0, tzif.tzif-leap-seconds.size);
  assert-false(tzif.tzif-leap-expiration);

  for (version in #[1, 2, 3])
    // The first occurrence can't be negative and the correction starts with +1 or -1.
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version, leaps: #[#[-1, 1]])));
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version, leaps: #[#[100, 0]])));
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version, leaps: #[#[100, 2]])));
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version, leaps: #[#[100, 3]])));
    assert-no-errors(load-test-zone("x", make-tzif-bytes(version: version,
                                                         leaps: #[#[100, -1]])));
    // Occurrences are strictly increasing.
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version,
                                                       leaps: #[#[100, 1], #[100, 2]])));
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version,
                                                       leaps: #[#[200, 1], #[100, 2]])));
    // Each correction differs from the last by one.
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version,
                                                       leaps: #[#[100, 1], #[200, 3]])));
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version,
                                                       leaps: #[#[100, 1], #[200, 1]])));
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version,
                                                       leaps: #[#[100, 1], #[200, 2],
                                                                #[300, 4]])));
  end;
end test;

define test test-tzif-version-4 ()
  // Version 4 is like version 3 but leap second records may be truncated at the start
  // and the table may expire.
  let tzif = make-test-tzif("Test/V4", make-tzif-bytes(version: 4));
  assert-no-errors(load-zone(tzif));
  assert-equal(4, tzif.tzif-version);

  // Expiration: the last correction is a repeat of the one before it.
  let expiring = make-test-tzif("Test/Expiring",
                                make-tzif-bytes(version: 4,
                                                leaps: #[#[100, 1], #[200, 2], #[300, 2]]));
  load-zone(expiring);
  assert-equal(2, expiring.tzif-leap-seconds.size);
  assert-equal(200, expiring.tzif-leap-seconds[1].leap-second-occurrence);
  assert-equal(300, expiring.tzif-leap-expiration);
  // Only the last record can be an expiration, and only if there is a record before it.
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(version: 4,
                                                     leaps: #[#[100, 1], #[200, 1],
                                                              #[300, 2]])));
  assert-signals(<tzif-error>,
                 load-test-zone("x", make-tzif-bytes(version: 4,
                                                     leaps: #[#[100, 1], #[200, 2],
                                                              #[300, 2], #[400, 2]])));
  // Earlier versions don't have expiration.
  for (version in #[2, 3])
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version,
                                                       leaps: #[#[100, 1], #[200, 2],
                                                                #[300, 2]])));
  end;

  // Truncation at the start: the first correction can be anything.
  let truncated = make-test-tzif("Test/Truncated",
                                 make-tzif-bytes(version: 4,
                                                 leaps: #[#[100, 5], #[200, 6]]));
  load-zone(truncated);
  assert-equal(2, truncated.tzif-leap-seconds.size);
  assert-equal(5, truncated.tzif-leap-seconds[0].leap-second-correction);
  assert-false(truncated.tzif-leap-expiration);
  for (version in #[2, 3])
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version,
                                                       leaps: #[#[100, 5], #[200, 6]])));
  end;
  // Both at once.
  let both = make-test-tzif("Test/Both",
                            make-tzif-bytes(version: 4,
                                            leaps: #[#[100, 5], #[200, 6], #[300, 6]]));
  load-zone(both);
  assert-equal(2, both.tzif-leap-seconds.size);
  assert-equal(300, both.tzif-leap-expiration);

  // A version 4 file has a footer like any other version 2+ file.
  let zone = load-test-zone("Test/V4/Footer",
                            make-tzif-bytes(version: 4,
                                            types: #[#[-18000, 0, 0]],
                                            abbreviations: "EST\0",
                                            footer: "EST5EDT,M3.2.0,M11.1.0"));
  check-zone-at(zone, #[2030, 7, 4, 12, 0, 0], -14400, "EDT", #t);
end test;

define test test-tzif-footer ()
  let valid = make-tzif-bytes(types: #[#[0, 0, 0]], footer: "UTC0");
  let tzif = make-test-tzif("Test/Footer", valid);
  load-zone(tzif);
  assert-equal("UTC0", tzif.tzif-footer.posix-tz-string);

  // The footer is optional in the sense that it can be empty. Then there is no footer rule.
  let empty = make-test-tzif("Test/EmptyFooter", make-tzif-bytes(footer: ""));
  load-zone(empty);
  assert-false(empty.tzif-footer);

  // Version 1 files have no footer, and whatever follows the data is ignored.
  let v1 = make-test-tzif("Test/V1",
                          as(<byte-vector>,
                             concatenate(make-tzif-bytes(version: 1),
                                         string-bytes("\nnot a TZ string\n"))));
  load-zone(v1);
  assert-false(v1.tzif-footer);

  // Nothing wrong with extra stuff after the footer.
  assert-no-errors(load-test-zone("x", as(<byte-vector>,
                                          concatenate(valid, string-bytes("stuff")))));

  // The footer is required for version 2 and up.
  for (version in #[2, 3, 4])
    assert-signals(<tzif-error>,
                   load-test-zone("x", make-tzif-bytes(version: version, footer: #f)));
  end;
  // It starts with a newline and ends with one.
  let bytes = copy-sequence(valid);
  bytes[bytes.size - 6] := as(<integer>, 'x');
  assert-signals(<tzif-error>, load-test-zone("x", bytes));
  assert-signals(<tzif-error>,
                 load-test-zone("x", copy-sequence(valid, end: valid.size - 1)));
  // ASCII only, and no NUL.
  let bytes = copy-sequence(valid);
  bytes[bytes.size - 2] := 200;
  assert-signals(<tzif-error>, load-test-zone("x", bytes));
  let bytes = copy-sequence(valid);
  bytes[bytes.size - 2] := 0;
  assert-signals(<tzif-error>, load-test-zone("x", bytes));
  // It has to be a valid TZ string.
  for (footer in #["bogus", "UTC", "EST5EDT,M13.1.0,M11.1.0", "EST5EDT,M3.2.0,M11.1.0,",
                   ":UTC0", " UTC0", "UTC0 "])
    assert-signals(<tzif-error>, load-test-zone("x", make-tzif-bytes(footer: footer)),
                   format-to-string("footer %=", footer));
  end;
  // The RFC 9636 extension to the hours in a TZ string requires version 3.
  for (footer in #["<-03>3<-02>,M3.5.0/-2,M10.5.0/-1", "IST-2IDT,M3.4.4/26,M10.5.0",
                   "EST5EDT,M3.2.0,M11.1.0/25"])
    assert-signals(<tzif-error>, load-test-zone("x", make-tzif-bytes(version: 2, footer: footer)),
                   format-to-string("version 2 footer %=", footer));
    assert-no-errors(load-test-zone("x", make-tzif-bytes(version: 3, footer: footer)));
    assert-no-errors(load-test-zone("x", make-tzif-bytes(version: 4, footer: footer)));
  end;
  // But 24 hours is fine for any version.
  assert-no-errors(load-test-zone("x", make-tzif-bytes(version: 2,
                                                       footer: "EST5EDT,M3.2.0/24,M11.1.0/0")));
end test;

define test test-bytes-to-int32 ()
  assert-equal(0, bytes-to-int32(#[0, 0, 0, 0], 0, "test"));
  assert-equal(1, bytes-to-int32(#[0, 0, 0, 1], 0, "test"));
  assert-equal(3, bytes-to-int32(#[0, 0, 0, 3], 0, "test"));
  assert-equal((2 ^ 31) - 1, bytes-to-int32(#[127, 255, 255, 255], 0, "test"));
  assert-equal(-1, bytes-to-int32(#[255, 255, 255, 255], 0, "test"));
  assert-equal(-2, bytes-to-int32(#[255, 255, 255, 254], 0, "test"));
  assert-equal(-(2 ^ 31), bytes-to-int32(#[128, 0, 0, 0], 0, "test"));
end test;

define test test-bytes-to-int64 ()
  assert-equal(0, bytes-to-int64(#[0, 0, 0, 0, 0, 0, 0, 0], 0, "test"));
  assert-equal(1, bytes-to-int64(#[0, 0, 0, 0, 0, 0, 0, 1], 0, "test"));
  assert-equal(ga--(ga-^(2, 63), 1),
               bytes-to-int64(#[127, 255, 255, 255, 255, 255, 255, 255], 0, "test"));
  assert-equal(-1, bytes-to-int64(#[255, 255, 255, 255, 255, 255, 255, 255], 0, "test"));
  assert-equal(-2, bytes-to-int64(#[255, 255, 255, 255, 255, 255, 255, 254], 0, "test"));
  assert-equal(ga-^(-2, 63),
               bytes-to-int64(#[128, 0, 0, 0, 0, 0, 0, 0], 0, "test"));
end test;

// Just a couple of checks that my own TZ is working correctly.
define test test-us-eastern-sanity-check ()
  let us-eastern :: <aware-zone> = find-zone("America/New_York");

  // {<subzone> EST o=-18000 dst=#f 2021-11-07T06:00:00.0Z...}
  // {<subzone> EDT o=-14400 dst=#t 2021-03-14T07:00:00.0Z...}

  // From US/Eastern TZif file according to zdump.py:
  // 2021-03-14 07:00:00 UTC = 2021-03-14 03:00:00 EDT   isdst=1 +1

  // One microsecond before 2021-03-14T07:00:00Z it is still EST.
  let t1 = compose-time(2021, $march, 14, 6, 59, 59, 999_999);
  assert-equal(-5 * 60 * 60, zone-offset-seconds(t1, us-eastern));

  // At 2021-03-14T07:00:00Z it has switched to EDT.
  let t2 = compose-time(2021, $march, 14, 7, 0, 0, 0);
  assert-equal(-4 * 60 * 60, zone-offset-seconds(t2, us-eastern));

  // Formatting applies the offset in effect at the time being formatted.
  let fmt = "{yyyy}-{mm}-{dd}T{HH}:{MM}:{SS}.{micros}{offset}";
  local method formatted (time, zone)
          with-output-to-string (s)
            format-time(s, fmt, time, zone: zone)
          end
        end method;
  assert-equal("2021-03-14T07:00:00.000000+0000", formatted(t2, $utc));
  assert-equal("2021-03-14T01:59:59.999999-0500", formatted(t1, us-eastern));
  assert-equal("2021-03-14T03:00:00.000000-0400", formatted(t2, us-eastern));

  // One microsecond before 2021-11-07T06:00:00Z it is still EDT.
  let t3 = compose-time(2021, $november, 7, 5, 59, 59, 999_999);
  assert-equal(-4 * 60 * 60, zone-offset-seconds(t3, us-eastern));

  // At 2021-11-07T06:00:00Z it has switched back to EST.
  let t4 = compose-time(2021, $november, 7, 6, 0, 0, 0);
  assert-equal(-5 * 60 * 60, zone-offset-seconds(t4, us-eastern));
end test;

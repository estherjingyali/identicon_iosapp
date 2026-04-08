#import "IdenticonRenderer.h"
#import <CommonCrypto/CommonDigest.h>

static void IdenticonMD5Hex(NSString *input, char outHex[33]) {
    NSData *data = [input dataUsingEncoding:NSUTF8StringEncoding];
    unsigned char digest[CC_MD5_DIGEST_LENGTH];
    CC_MD5(data.bytes, (CC_LONG)data.length, digest);

    static const char *hex = "0123456789abcdef";
    for (int i = 0; i < CC_MD5_DIGEST_LENGTH; i++) {
        outHex[i * 2] = hex[(digest[i] >> 4) & 0xF];
        outHex[i * 2 + 1] = hex[digest[i] & 0xF];
    }
    outHex[32] = '\0';
}

static int IdenticonHexNibble(char c) {
    if (c >= '0' && c <= '9') return (int)(c - '0');
    if (c >= 'a' && c <= 'f') return 10 + (int)(c - 'a');
    if (c >= 'A' && c <= 'F') return 10 + (int)(c - 'A');
    return 0;
}

static void IdenticonHSLToRGB(double hDeg, double s, double l, double *outR, double *outG, double *outB) {
    double h = fmod(hDeg, 360.0) / 360.0;

    if (s <= 0.0) {
        *outR = l;
        *outG = l;
        *outB = l;
        return;
    }

    double q = (l < 0.5) ? (l * (1.0 + s)) : (l + s - l * s);
    double p = 2.0 * l - q;

    double t[3] = { h + 1.0 / 3.0, h, h - 1.0 / 3.0 };
    double rgb[3];
    for (int i = 0; i < 3; i++) {
        double tt = t[i];
        if (tt < 0.0) tt += 1.0;
        if (tt > 1.0) tt -= 1.0;

        double c;
        if (tt < 1.0 / 6.0) c = p + (q - p) * 6.0 * tt;
        else if (tt < 1.0 / 2.0) c = q;
        else if (tt < 2.0 / 3.0) c = p + (q - p) * (2.0 / 3.0 - tt) * 6.0;
        else c = p;
        rgb[i] = c;
    }

    *outR = rgb[0];
    *outG = rgb[1];
    *outB = rgb[2];
}

static void IdenticonColorFromHash(const char md5Hex[33], double *outR, double *outG, double *outB) {
    // Last 7 nibbles: HHH (12 bits hue), SS (8 bits), LL (8 bits)
    int hue12 = (IdenticonHexNibble(md5Hex[32 - 6]) << 8)
              | (IdenticonHexNibble(md5Hex[32 - 5]) << 4)
              | (IdenticonHexNibble(md5Hex[32 - 4]));

    int sat8 = (IdenticonHexNibble(md5Hex[32 - 3]) << 4)
             | (IdenticonHexNibble(md5Hex[32 - 2]));

    int light8 = (IdenticonHexNibble(md5Hex[32 - 1]) << 4)
               | (IdenticonHexNibble(md5Hex[32 - 0]));

    double hueDeg = ((double)hue12 / 4095.0) * 360.0;
    double satReduction = ((double)sat8 / 255.0) * 20.0;
    double saturation = (65.0 - satReduction) / 100.0;
    double lightReduction = ((double)light8 / 255.0) * 20.0;
    double lightness = (75.0 - lightReduction) / 100.0;

    double r, g, b;
    IdenticonHSLToRGB(hueDeg, saturation, lightness, &r, &g, &b);
    *outR = r;
    *outG = g;
    *outB = b;
}

static void IdenticonPatternFromHash(const char md5Hex[33], BOOL pattern[5][5]) {
    // First 15 nibbles, fill order: middle column (2), then col 1, then col 0; top->bottom.
    for (int r = 0; r < 5; r++) {
        for (int c = 0; c < 5; c++) pattern[r][c] = NO;
    }

    int idx = 0;
    // Column 2
    for (int row = 0; row < 5; row++, idx++) {
        int nib = IdenticonHexNibble(md5Hex[idx]);
        pattern[row][2] = (nib % 2 == 0);
    }
    // Column 1
    for (int row = 0; row < 5; row++, idx++) {
        int nib = IdenticonHexNibble(md5Hex[idx]);
        pattern[row][1] = (nib % 2 == 0);
    }
    // Column 0
    for (int row = 0; row < 5; row++, idx++) {
        int nib = IdenticonHexNibble(md5Hex[idx]);
        pattern[row][0] = (nib % 2 == 0);
    }
    // Mirror
    for (int row = 0; row < 5; row++) {
        pattern[row][3] = pattern[row][1];
        pattern[row][4] = pattern[row][0];
    }
}

static CGImageRef _Nullable IdenticonCreateCGImageInternal(NSString *seed, size_t size, BOOL fillBackground) {
    if (seed.length == 0 || size == 0) return NULL;

    char md5Hex[33];
    IdenticonMD5Hex(seed, md5Hex);

    BOOL pattern[5][5];
    IdenticonPatternFromHash(md5Hex, pattern);

    double r, g, b;
    IdenticonColorFromHash(md5Hex, &r, &g, &b);

    size_t blockSize = size / 6;
    size_t margin = blockSize / 2;
    if (blockSize == 0) return NULL;

    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(NULL, size, size, 8, 0, cs, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(cs);
    if (!ctx) return NULL;

    if (fillBackground) {
        CGContextSetRGBFillColor(ctx, 1.0, 1.0, 1.0, 1.0);
        CGContextFillRect(ctx, CGRectMake(0, 0, (CGFloat)size, (CGFloat)size));
    } else {
        CGContextClearRect(ctx, CGRectMake(0, 0, (CGFloat)size, (CGFloat)size));
    }

    CGContextSetRGBFillColor(ctx, r, g, b, 1.0);
    for (int row = 0; row < 5; row++) {
        for (int col = 0; col < 5; col++) {
            if (!pattern[row][col]) continue;
            CGFloat x = (CGFloat)(col * blockSize + margin);
            CGFloat y = (CGFloat)(row * blockSize + margin);
            CGContextFillRect(ctx, CGRectMake(x, y, (CGFloat)blockSize, (CGFloat)blockSize));
        }
    }

    CGImageRef img = CGBitmapContextCreateImage(ctx);
    CGContextRelease(ctx);
    return img;
}

CGImageRef _Nullable IdenticonCreateCGImage(NSString *seed, size_t size) {
    return IdenticonCreateCGImageInternal(seed, size, YES);
}

CGImageRef _Nullable IdenticonCreateTransparentCGImage(NSString *seed, size_t size) {
    return IdenticonCreateCGImageInternal(seed, size, NO);
}


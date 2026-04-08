#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Create a GitHub-style identicon as a CGImage.
/// - Parameters:
///   - seed: Input string (username/user id).
///   - size: Output image size in pixels (e.g. 420).
/// - Returns: New CGImage you own (release with CGImageRelease), or NULL on failure.
CGImageRef _Nullable IdenticonCreateCGImage(NSString *seed, size_t size) CF_RETURNS_RETAINED;

/// Create a GitHub-style identicon as a CGImage with a transparent background.
/// - Parameters:
///   - seed: Input string (username/user id).
///   - size: Output image size in pixels (e.g. 420).
/// - Returns: New CGImage you own (release with CGImageRelease), or NULL on failure.
CGImageRef _Nullable IdenticonCreateTransparentCGImage(NSString *seed, size_t size) CF_RETURNS_RETAINED;

NS_ASSUME_NONNULL_END


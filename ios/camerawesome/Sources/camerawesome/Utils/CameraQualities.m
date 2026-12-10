//
//  CameraQualities.m
//  camerawesome
//
//  Created by Dimitri Dessus on 24/07/2020.
//

#import "CameraQualities.h"

// TODO: rework how qualities are working to be more easy
@implementation CameraQualities

+ (AVCaptureSessionPreset)selectVideoCapturePreset:(CGSize)size session:(AVCaptureSession *)session device:(AVCaptureDevice *)device {
  if (!CGSizeEqualToSize(CGSizeZero, size)) {
    AVCaptureSessionPreset bestPreset = [CameraQualities selectPresetForSize:size session:session];
    if ([session canSetSessionPreset:bestPreset]) {
      return bestPreset;
    }
  }
  
  return [self computeBestPresetWithSession:session device:device];
}

+ (NSString *)selectVideoCapturePreset:(AVCaptureSession *)session device:(AVCaptureDevice *)device {
  return [self computeBestPresetWithSession:session device:device];
}

+ (CGSize)getSizeForPreset:(NSString *)preset {
  if ([preset isEqualToString:AVCaptureSessionPreset3840x2160]) {
    return CGSizeMake(3840, 2160);
  } else if ([preset isEqualToString:AVCaptureSessionPreset1920x1080]) {
    return CGSizeMake(1920, 1080);
  } else if ([preset isEqualToString:AVCaptureSessionPreset1280x720]) {
    return CGSizeMake(1280, 720);
  } else if ([preset isEqualToString:AVCaptureSessionPresetiFrame960x540]) {
    return CGSizeMake(960, 540);
  } else if ([preset isEqualToString:AVCaptureSessionPreset640x480]) {
    return CGSizeMake(640, 480);
  } else if ([preset isEqualToString:AVCaptureSessionPreset352x288]) {
    return CGSizeMake(352, 288);
  } else {
    // Default to HD
    return CGSizeMake(1280, 720);
  }
}

+ (AVCaptureSessionPreset)computeBestPresetWithSession:(AVCaptureSession *)session device:(AVCaptureDevice *)device {
  NSArray *qualities = [CameraQualities captureFormatsForDevice:device];
  
  for (PreviewSize *quality in qualities) {
    CGSize qualitySize = CGSizeMake([quality.width floatValue], [quality.height floatValue]);
    AVCaptureSessionPreset currentPreset = [CameraQualities selectPresetForSize:qualitySize session:session];
    
    if ([session canSetSessionPreset:currentPreset]) {
      return currentPreset;
    }
  }
  
  // Default to HD
  return AVCaptureSessionPreset1280x720;
}

/// Session preset for a video recording quality.
///
/// Video mode used to ask for the "best" preset, which walked the device's
/// formats from the smallest up and settled on the 1280x720 fallback, so
/// every recording was capped at 720p whatever quality was requested. This
/// takes the requested quality's preset, stepping down only when the
/// session can't use it (e.g. no 4K on this lens).
+ (AVCaptureSessionPreset)videoPresetForQuality:(VideoRecordingQuality)quality session:(AVCaptureSession *)session {
  NSArray<AVCaptureSessionPreset> *ladder;
  switch (quality) {
    case VideoRecordingQualityUhd:
    case VideoRecordingQualityHighest:
      ladder = @[AVCaptureSessionPreset3840x2160, AVCaptureSessionPreset1920x1080, AVCaptureSessionPreset1280x720];
      break;
    case VideoRecordingQualityFhd:
      ladder = @[AVCaptureSessionPreset1920x1080, AVCaptureSessionPreset1280x720];
      break;
    case VideoRecordingQualityHd:
      ladder = @[AVCaptureSessionPreset1280x720];
      break;
    case VideoRecordingQualitySd:
    case VideoRecordingQualityLowest:
      ladder = @[AVCaptureSessionPresetiFrame960x540, AVCaptureSessionPreset640x480];
      break;
  }
  for (AVCaptureSessionPreset preset in ladder) {
    if ([session canSetSessionPreset:preset]) {
      return preset;
    }
  }
  return AVCaptureSessionPreset1280x720;
}

+ (NSString *)selectPresetForSize:(CGSize)size session:(AVCaptureSession *)session {
  if (size.width >= 2160 || size.height >= 3840) {
    if (@available(iOS 9.0, *)) {
      // we don't know the exact size, so we check if it can apply
      // if not, apply basic 1920x1080
      if ([session canSetSessionPreset:AVCaptureSessionPreset3840x2160]) {
        return AVCaptureSessionPreset3840x2160;
      } else {
        return AVCaptureSessionPreset1920x1080;
      }
      return AVCaptureSessionPreset3840x2160;
    } else {
      return AVCaptureSessionPreset1920x1080;
    }
  } else if (size.width == 1080 && size.height == 1920) {
    return AVCaptureSessionPreset1920x1080;
  } else if (size.width == 720 && size.height == 1280) {
    return AVCaptureSessionPreset1280x720;
  } else if (size.width == 480 && size.height == 640) {
    return AVCaptureSessionPreset640x480;
  } else if (size.width == 288 && size.height == 352) {
    return AVCaptureSessionPreset352x288;
  } else {
    // Default to HD
    return AVCaptureSessionPreset1280x720;
  }
}

+ (NSArray *)captureFormatsForDevice:(AVCaptureDevice *)device  {
  NSMutableArray *qualities = [[NSMutableArray alloc] init];
  NSArray<AVCaptureDeviceFormat *>* formats = [device formats];
  for(int i = 0; i < formats.count; i++) {
    AVCaptureDeviceFormat *format = formats[i];
    [qualities addObject:
       [PreviewSize makeWithWidth:[NSNumber numberWithDouble:CMVideoFormatDescriptionGetDimensions(format.formatDescription).width] height:[NSNumber numberWithDouble:CMVideoFormatDescriptionGetDimensions(format.formatDescription).height]]
    ];
  }
  return qualities;
}

@end

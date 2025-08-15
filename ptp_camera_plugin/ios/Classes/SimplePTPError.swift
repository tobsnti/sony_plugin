import Foundation

/// Simplified PTP Error implementation for testing
enum SimplePTPError: Error, LocalizedError {
    case deviceNotFound
    case sessionNotFound
    case sessionAlreadyOpen
    case commandFailed(String)
    case invalidDataPayload
    case transportNotAvailable
    case deviceNotSupported
    case operationNotSupported
    case parameterNotSupported
    case deviceBusy
    case accessDenied
    case timeout
    case connectionLost
    case connectionFailed
    case connectionTimeout
    case deviceDisconnected
    case invalidResponse
    case unsupportedFormat
    case storageFull
    case objectNotFound
    case objectWriteProtected
    case storeReadOnly
    case storeNotAvailable
    case captureAlreadyTerminated
    case selfTestFailed
    case partialDeletion
    case noValidObjectInfo
    case invalidCodeFormat
    case unknownVendorCode
    case invalidParentObject
    case invalidDevicePropFormat
    case invalidDevicePropValue
    case invalidParameter
    case transactionCancelled
    case specificationOfDestinationUnsupported
    case incompleteTransfer
    case invalidStorageID
    case invalidObjectHandle
    case devicePropNotSupported
    case invalidObjectFormatCode
    case noThumbnailPresent
    case specificationByFormatUnsupported
    case handshakeFailed(String)
    case captureFailed(String)
    case shutterTriggerFailed
    case imageCaptureTimeout
    case imageDownloadFailed
    
    var errorDescription: String? {
        switch self {
        case .deviceNotFound:
            return "PTP device not found"
        case .sessionNotFound:
            return "PTP session not found"
        case .sessionAlreadyOpen:
            return "PTP session already open"
        case .commandFailed(let reason):
            return "PTP command failed: \(reason)"
        case .invalidDataPayload:
            return "Invalid PTP data payload"
        case .transportNotAvailable:
            return "PTP transport not available"
        case .deviceNotSupported:
            return "Device not supported"
        case .operationNotSupported:
            return "Operation not supported by device"
        case .parameterNotSupported:
            return "Parameter not supported by device"
        case .deviceBusy:
            return "Device is busy"
        case .accessDenied:
            return "Access denied"
        case .timeout:
            return "Operation timed out"
        case .connectionLost:
            return "Connection to device lost"
        case .connectionFailed:
            return "Failed to establish connection to device"
        case .connectionTimeout:
            return "Connection attempt timed out"
        case .deviceDisconnected:
            return "Device physically disconnected"
        case .invalidResponse:
            return "Invalid response from device"
        case .unsupportedFormat:
            return "Unsupported format"
        case .storageFull:
            return "Storage is full"
        case .objectNotFound:
            return "Object not found"
        case .objectWriteProtected:
            return "Object is write protected"
        case .storeReadOnly:
            return "Store is read only"
        case .storeNotAvailable:
            return "Store not available"
        case .captureAlreadyTerminated:
            return "Capture already terminated"
        case .selfTestFailed:
            return "Device self test failed"
        case .partialDeletion:
            return "Partial deletion occurred"
        case .noValidObjectInfo:
            return "No valid object info"
        case .invalidCodeFormat:
            return "Invalid code format"
        case .unknownVendorCode:
            return "Unknown vendor code"
        case .invalidParentObject:
            return "Invalid parent object"
        case .invalidDevicePropFormat:
            return "Invalid device property format"
        case .invalidDevicePropValue:
            return "Invalid device property value"
        case .invalidParameter:
            return "Invalid parameter"
        case .transactionCancelled:
            return "Transaction cancelled"
        case .specificationOfDestinationUnsupported:
            return "Specification of destination unsupported"
        case .incompleteTransfer:
            return "Incomplete transfer"
        case .invalidStorageID:
            return "Invalid storage ID"
        case .invalidObjectHandle:
            return "Invalid object handle"
        case .devicePropNotSupported:
            return "Device property not supported"
        case .invalidObjectFormatCode:
            return "Invalid object format code"
        case .noThumbnailPresent:
            return "No thumbnail present"
        case .specificationByFormatUnsupported:
            return "Specification by format unsupported"
        case .handshakeFailed(let reason):
            return "PTP handshake failed: \(reason)"
        case .captureFailed(let reason):
            return "PTP capture failed: \(reason)"
        case .shutterTriggerFailed:
            return "Shutter trigger failed"
        case .imageCaptureTimeout:
            return "Image capture timed out"
        case .imageDownloadFailed:
            return "Image download failed"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .deviceNotFound:
            return "Check if the camera is connected and powered on"
        case .sessionNotFound:
            return "Try reconnecting to the device"
        case .sessionAlreadyOpen:
            return "Close the existing session before opening a new one"
        case .commandFailed:
            return "Check if the device supports this operation"
        case .invalidDataPayload:
            return "Check the data format and try again"
        case .transportNotAvailable:
            return "Check USB connection and try reconnecting"
        case .deviceNotSupported:
            return "This device is not supported by the PTP implementation"
        case .operationNotSupported:
            return "This operation is not supported by your camera"
        case .parameterNotSupported:
            return "This parameter is not supported by your camera"
        case .deviceBusy:
            return "Wait for the device to become available and try again"
        case .accessDenied:
            return "Check device permissions and try again"
        case .timeout:
            return "The operation took too long, try again"
        case .connectionLost:
            return "Check USB connection and reconnect"
        case .connectionFailed:
            return "Failed to establish connection, check USB connection and try again"
        case .connectionTimeout:
            return "Connection attempt timed out, check USB connection and try again"
        case .deviceDisconnected:
            return "Device was physically disconnected, reconnect the USB cable"
        case .invalidResponse:
            return "The device returned an invalid response, try reconnecting"
        case .unsupportedFormat:
            return "The requested format is not supported by your camera"
        case .storageFull:
            return "Free up space on the camera storage"
        case .objectNotFound:
            return "The requested object does not exist"
        case .objectWriteProtected:
            return "The object is protected and cannot be modified"
        case .storeReadOnly:
            return "The storage is read-only"
        case .storeNotAvailable:
            return "The storage is not available"
        case .captureAlreadyTerminated:
            return "The capture session has already ended"
        case .selfTestFailed:
            return "The device self-test failed, try restarting the camera"
        case .partialDeletion:
            return "Some objects could not be deleted"
        case .noValidObjectInfo:
            return "No valid object information available"
        case .invalidCodeFormat:
            return "The code format is invalid"
        case .unknownVendorCode:
            return "The vendor code is not recognized"
        case .invalidParentObject:
            return "The parent object is invalid"
        case .invalidDevicePropFormat:
            return "The device property format is invalid"
        case .invalidDevicePropValue:
            return "The device property value is invalid"
        case .invalidParameter:
            return "One or more parameters are invalid"
        case .transactionCancelled:
            return "The transaction was cancelled"
        case .specificationOfDestinationUnsupported:
            return "The destination specification is not supported"
        case .incompleteTransfer:
            return "The transfer was incomplete, try again"
        case .invalidStorageID:
            return "The storage ID is invalid"
        case .invalidObjectHandle:
            return "The object handle is invalid"
        case .devicePropNotSupported:
            return "The device property is not supported"
        case .invalidObjectFormatCode:
            return "The object format code is invalid"
        case .noThumbnailPresent:
            return "No thumbnail is available for this object"
        case .specificationByFormatUnsupported:
            return "The format specification is not supported"
        case .handshakeFailed(let reason):
            return "PTP handshake failed: \(reason)"
        case .captureFailed(let reason):
            return "PTP capture failed: \(reason)"
        case .shutterTriggerFailed:
            return "Shutter trigger failed"
        case .imageCaptureTimeout:
            return "Image capture timed out"
        case .imageDownloadFailed:
            return "Image download failed"
        }
    }
}



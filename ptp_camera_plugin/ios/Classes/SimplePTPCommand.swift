import Foundation

/// Simplified PTP Command implementation for testing
struct SimplePTPCommand {
    
    // MARK: - Command Codes
    enum CommandCode: UInt16 {
        case getDeviceInfo = 0x1001
        case openSession = 0x1002
        case closeSession = 0x1003
        case getStorageIDs = 0x1004
        case getStorageInfo = 0x1005
        case getNumObjects = 0x1006
        case getObjectHandles = 0x1007
        case getObjectInfo = 0x1008
        case getObject = 0x1009
        case deleteObject = 0x100A
        case sendObjectInfo = 0x100B
        case sendObject = 0x100C
        case initiateCapture = 0x100D
        case initiateOpenCapture = 0x100E
        case terminateCapture = 0x100F
        case terminateOpenCapture = 0x1010
        case getDevicePropDesc = 0x1015
        case getDevicePropValue = 0x1016
        case setDevicePropValue = 0x1017
        case resetDevicePropValue = 0x1018
        
        // Sony-specific commands
        case startLiveView = 0x9201
        case stopLiveView = 0x9202
        case getLiveViewFrame = 0x9203
    }
    
    // MARK: - Response Codes
    enum ResponseCode: UInt16 {
        case ok = 0x2001
        case generalError = 0x2002
        case sessionNotOpen = 0x2003
        case invalidTransactionID = 0x2004
        case operationNotSupported = 0x2005
        case parameterNotSupported = 0x2006
        case incompleteTransfer = 0x2007
        case invalidStorageID = 0x2008
        case invalidObjectHandle = 0x2009
        case devicePropNotSupported = 0x200A
        case invalidObjectFormatCode = 0x200B
        case storeFull = 0x200C
        case objectWriteProtected = 0x200D
        case storeReadOnly = 0x200E
        case accessDenied = 0x200F
        case noThumbnailPresent = 0x2010
        case selfTestFailed = 0x2011
        case partialDeletion = 0x2012
        case storeNotAvailable = 0x2013
        case specificationByFormatUnsupported = 0x2014
        case noValidObjectInfo = 0x2015
        case invalidCodeFormat = 0x2016
        case unknownVendorCode = 0x2017
        case captureAlreadyTerminated = 0x2018
        case deviceBusy = 0x2019
        case invalidParentObject = 0x201A
        case invalidDevicePropFormat = 0x201B
        case invalidDevicePropValue = 0x201C
        case invalidParameter = 0x201D
        case sessionAlreadyOpen = 0x201E
        case transactionCancelled = 0x201F
        case specificationOfDestinationUnsupported = 0x2020
    }
    
    // MARK: - Container Types
    enum ContainerType: UInt16 {
        case command = 0x0001
        case data = 0x0002
        case response = 0x0003
        case event = 0x0004
    }
    
    // MARK: - Command Structure
    let containerType: ContainerType
    let code: UInt16
    let transactionID: UInt32
    let payload: Data?
    
    init(containerType: ContainerType, code: UInt16, transactionID: UInt32, payload: Data? = nil) {
        self.containerType = containerType
        self.code = code
        self.transactionID = transactionID
        self.payload = payload
    }
    
    // MARK: - Serialization
    
    func toData() -> Data {
        var data = Data()
        
        // Calculate length
        let headerLength: UInt32 = 12
        let length = headerLength + UInt32(payload?.count ?? 0)
        
        // Add length (4 bytes, little endian)
        data.append(contentsOf: withUnsafeBytes(of: length.littleEndian) { Array($0) })
        
        // Add type (2 bytes, little endian)
        data.append(contentsOf: withUnsafeBytes(of: containerType.rawValue.littleEndian) { Array($0) })
        
        // Add code (2 bytes, little endian)
        data.append(contentsOf: withUnsafeBytes(of: code.littleEndian) { Array($0) })
        
        // Add transaction ID (4 bytes, little endian)
        data.append(contentsOf: withUnsafeBytes(of: transactionID.littleEndian) { Array($0) })
        
        // Add payload if present
        if let payload = payload {
            data.append(payload)
        }
        
        return data
    }
    
    // MARK: - Static Methods
    
    static func createResponse(code: ResponseCode, transactionID: UInt32, payload: Data? = nil) -> SimplePTPCommand {
        return SimplePTPCommand(
            containerType: .response,
            code: code.rawValue,
            transactionID: transactionID,
            payload: payload
        )
    }
    
    static func isSuccessResponse(_ response: Data) -> Bool {
        guard response.count >= 8 else { return false }
        
        let responseCode = response.dropFirst(6).prefix(2).withUnsafeBytes { $0.load(as: UInt16.self).littleEndian }
        return responseCode == ResponseCode.ok.rawValue
    }
    
    static func getErrorDescription(from response: Data) -> String {
        guard response.count >= 8 else { return "Invalid response" }
        
        let responseCode = response.dropFirst(6).prefix(2).withUnsafeBytes { $0.load(as: UInt16.self).littleEndian }
        
        if let code = ResponseCode(rawValue: responseCode) {
            return code.errorDescription
        }
        
        return "Unknown response code: 0x\(String(format: "%04X", responseCode))"
    }
    
    static func parseDataPayload(from response: Data) -> Data? {
        guard response.count >= 12 else { return nil }
        
        // Check if this is a data container
        let containerType = response.dropFirst(4).prefix(2).withUnsafeBytes { $0.load(as: UInt16.self).littleEndian }
        guard containerType == ContainerType.data.rawValue else { return nil }
        
        // Extract payload (everything after the 12-byte header)
        return response.dropFirst(12)
    }
}

// MARK: - Response Code Extensions
extension SimplePTPCommand.ResponseCode {
    var errorDescription: String {
        switch self {
        case .ok:
            return "OK"
        case .generalError:
            return "General Error"
        case .sessionNotOpen:
            return "Session Not Open"
        case .invalidTransactionID:
            return "Invalid Transaction ID"
        case .operationNotSupported:
            return "Operation Not Supported"
        case .parameterNotSupported:
            return "Parameter Not Supported"
        case .incompleteTransfer:
            return "Incomplete Transfer"
        case .invalidStorageID:
            return "Invalid Storage ID"
        case .invalidObjectHandle:
            return "Invalid Object Handle"
        case .devicePropNotSupported:
            return "Device Property Not Supported"
        case .invalidObjectFormatCode:
            return "Invalid Object Format Code"
        case .storeFull:
            return "Store Full"
        case .objectWriteProtected:
            return "Object Write Protected"
        case .storeReadOnly:
            return "Store Read Only"
        case .accessDenied:
            return "Access Denied"
        case .noThumbnailPresent:
            return "No Thumbnail Present"
        case .selfTestFailed:
            return "Self Test Failed"
        case .partialDeletion:
            return "Partial Deletion"
        case .storeNotAvailable:
            return "Store Not Available"
        case .specificationByFormatUnsupported:
            return "Specification By Format Unsupported"
        case .noValidObjectInfo:
            return "No Valid Object Info"
        case .invalidCodeFormat:
            return "Invalid Code Format"
        case .unknownVendorCode:
            return "Unknown Vendor Code"
        case .captureAlreadyTerminated:
            return "Capture Already Terminated"
        case .deviceBusy:
            return "Device Busy"
        case .invalidParentObject:
            return "Invalid Parent Object"
        case .invalidDevicePropFormat:
            return "Invalid Device Property Format"
        case .invalidDevicePropValue:
            return "Invalid Device Property Value"
        case .invalidParameter:
            return "Invalid Parameter"
        case .sessionAlreadyOpen:
            return "Session Already Open"
        case .transactionCancelled:
            return "Transaction Cancelled"
        case .specificationOfDestinationUnsupported:
            return "Specification Of Destination Unsupported"
        }
    }
}

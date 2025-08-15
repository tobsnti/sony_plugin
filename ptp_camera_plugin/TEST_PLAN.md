# PTP Camera Plugin - Test Plan

## Overview

This test plan validates the PTP Camera Plugin implementation against the requirements specified in the "Anforderungskatalog und Implementierungsrichtlinie für das PTP-USB-Plugin" document.

## Test Environment

- **Hardware**: Sony ZV-E10 camera
- **Platform**: iOS 18.0+ with USB-C connection
- **Plugin Version**: 2.0.0 (Production Ready)
- **Test Duration**: 2-3 hours per test suite

---

## Test Suite 1: PTP Authentication Handshake (Priority 1 - Critical)

### Test Case 1.1: Complete PTP Handshake Sequence

**Objective**: Validate the exact 4-phase PTP authentication sequence

**Prerequisites**:
- Sony ZV-E10 camera connected via USB
- Camera in PC-Remote mode
- Plugin initialized

**Test Steps**:
1. Connect to camera via plugin
2. Monitor PTP handshake sequence in logs
3. Verify each phase completes successfully

**Expected Results**:
- ✅ Phase 1: SDIO_Connect (0x9201) with PhaseType=0x01 - SUCCESS
- ✅ Phase 2: SDIO_Connect (0x9201) with PhaseType=0x02 - SUCCESS
- ✅ Phase 3: SDIO_GetExtDeviceInfo (0x9202) - SUCCESS, SDIExtensionVersion=0x00C8
- ✅ Phase 4: SDIO_Connect (0x9201) with PhaseType=0x03 - SUCCESS
- ✅ Connection status declared as successful only after Phase 4

**Pass Criteria**: All phases complete successfully in exact sequence

### Test Case 1.2: SDIExtensionVersion Validation

**Objective**: Validate SDIExtensionVersion is exactly 0x00C8 (2.00)

**Test Steps**:
1. Execute PTP handshake
2. Extract SDIExtensionVersion from Phase 3 response
3. Verify value equals 0x00C8

**Expected Results**:
- ✅ SDIExtensionVersion = 0x00C8 (2.00)
- ✅ Handshake fails if version is incorrect

**Pass Criteria**: Version validation succeeds with correct value

---

## Test Suite 2: Connection Stability (Priority 1 - Critical)

### Test Case 2.1: USB Cable Disconnection During Live View

**Objective**: Validate plugin stability during physical disconnection

**Prerequisites**:
- Camera connected and live view active
- Plugin in stable state

**Test Steps**:
1. Start live view streaming
2. Physically disconnect USB cable during streaming
3. Observe plugin behavior
4. Reconnect USB cable
5. Verify automatic reconnection

**Expected Results**:
- ✅ Plugin detects disconnection within 6 seconds
- ✅ No crashes or freezes
- ✅ Error state communicated to Flutter layer
- ✅ Automatic reconnection attempt when cable reconnected
- ✅ Live view resumes after successful reconnection

**Pass Criteria**: Plugin remains stable and recovers automatically

### Test Case 2.2: Camera Power Off During Active Session

**Objective**: Validate plugin behavior when camera is powered off

**Prerequisites**:
- Camera connected and session active
- Live view or capture operation in progress

**Test Steps**:
1. Start live view or capture operation
2. Power off camera during operation
3. Observe plugin behavior
4. Power on camera
5. Verify recovery

**Expected Results**:
- ✅ Plugin detects camera shutdown
- ✅ No crashes or freezes
- ✅ Clean error communication
- ✅ Automatic recovery when camera powered on
- ✅ Session can be re-established

**Pass Criteria**: Plugin handles camera shutdown gracefully

### Test Case 2.3: Connection Heartbeat Monitoring

**Objective**: Validate continuous connection monitoring

**Prerequisites**:
- Camera connected and session active

**Test Steps**:
1. Monitor connection heartbeat every 2 seconds
2. Verify heartbeat success/failure detection
3. Test automatic reconnection after 3 consecutive failures

**Expected Results**:
- ✅ Heartbeat every 2 seconds
- ✅ Connection loss detected within 6 seconds
- ✅ Automatic reconnection with exponential backoff
- ✅ Maximum 5 reconnection attempts

**Pass Criteria**: Heartbeat monitoring works correctly

---

## Test Suite 3: Live View Implementation (Priority 2 - High)

### Test Case 3.1: Live View Status Validation

**Objective**: Validate live view starts only when status is Enabled

**Prerequisites**:
- Camera connected
- Camera in appropriate mode for live view

**Test Steps**:
1. Check Live View Status (Property-Code 0xD221) before starting
2. Start live view only if status is Enabled (0x01)
3. Verify stream starts correctly

**Expected Results**:
- ✅ Live View Status checked before stream start
- ✅ Stream starts only when status is Enabled
- ✅ Proper error if status is not Enabled

**Pass Criteria**: Live view respects status validation

### Test Case 3.2: Live View Frame Rate Performance

**Objective**: Validate stable frame rate approaching 30 fps

**Prerequisites**:
- Live view active and streaming

**Test Steps**:
1. Start live view streaming
2. Monitor frame rate for 60 seconds
3. Calculate average frame rate
4. Verify minimum 33ms intervals

**Expected Results**:
- ✅ Frame rate approaches 30 fps
- ✅ No intervals under 33ms
- ✅ Stable performance over time
- ✅ Warnings if frame rate drops below 25 fps

**Pass Criteria**: Frame rate meets performance requirements

### Test Case 3.3: Access_Denied Error Handling

**Objective**: Validate proper handling of skipped frames

**Prerequisites**:
- Live view active and streaming

**Test Steps**:
1. Monitor for Access_Denied (0x200F) errors
2. Verify plugin continues streaming on skipped frames
3. Test multiple consecutive Access_Denied errors

**Expected Results**:
- ✅ Access_Denied (0x200F) errors handled gracefully
- ✅ Streaming continues without interruption
- ✅ No connection termination on frame skips
- ✅ Automatic recovery from temporary errors

**Pass Criteria**: Skipped frames handled correctly

---

## Test Suite 4: Capture Workflow (Priority 1 - Critical)

### Test Case 4.1: S1/S2 Shutter Sequence

**Objective**: Validate exact S1/S2 sequence implementation

**Prerequisites**:
- Camera connected and ready for capture

**Test Steps**:
1. Trigger image capture
2. Monitor S1/S2 sequence in logs
3. Verify each step completes successfully

**Expected Results**:
- ✅ S1 Down: SDIO_ControlDevice (0x9207) with Control-Code 0xD2C1, Value 0x0002
- ✅ S2 Down: SDIO_ControlDevice (0x9207) with Control-Code 0xD2C2, Value 0x0002
- ✅ S2 Up: SDIO_ControlDevice (0x9207) with Control-Code 0xD2C2, Value 0x0001
- ✅ S1 Up: SDIO_ControlDevice (0x9207) with Control-Code 0xD2C1, Value 0x0001
- ✅ All steps complete successfully

**Pass Criteria**: Exact S1/S2 sequence implemented correctly

### Test Case 4.2: Shooting File Info Validation

**Objective**: Validate Shooting File Info property after capture

**Prerequisites**:
- S1/S2 sequence completed successfully

**Test Steps**:
1. Complete S1/S2 sequence
2. Poll Shooting File Info (Property-Code 0xD215)
3. Verify value > 0 and highest bit (0x8000) set
4. Extract object handle from property

**Expected Results**:
- ✅ Shooting File Info > 0x0000
- ✅ Highest bit (0x8000) set
- ✅ Object handle extracted correctly
- ✅ Image ready for transfer

**Pass Criteria**: Shooting File Info validation works correctly

### Test Case 4.3: Image Transfer

**Objective**: Validate captured image download

**Prerequisites**:
- Shooting File Info indicates image ready

**Test Steps**:
1. Get object handle from Shooting File Info
2. Use GetObject (0x1009) with correct handle
3. Download image data
4. Save image to file system

**Expected Results**:
- ✅ GetObject command with correct handle
- ✅ Image data downloaded successfully
- ✅ Image saved to file system
- ✅ File accessible and valid

**Pass Criteria**: Image transfer completes successfully

---

## Test Suite 5: Error Handling and Recovery

### Test Case 5.1: PTP Command Failures

**Objective**: Validate error handling for PTP command failures

**Prerequisites**:
- Camera connected

**Test Steps**:
1. Attempt invalid PTP commands
2. Monitor error handling
3. Verify plugin remains stable

**Expected Results**:
- ✅ Invalid commands handled gracefully
- ✅ Proper error messages
- ✅ Plugin remains stable
- ✅ No crashes or freezes

**Pass Criteria**: Error handling works correctly

### Test Case 5.2: Memory and Resource Management

**Objective**: Validate proper resource cleanup

**Prerequisites**:
- Multiple connection/disconnection cycles

**Test Steps**:
1. Connect to camera
2. Start live view
3. Capture images
4. Disconnect
5. Repeat multiple times
6. Monitor memory usage

**Expected Results**:
- ✅ No memory leaks
- ✅ Resources properly cleaned up
- ✅ Stable performance over multiple cycles
- ✅ No resource exhaustion

**Pass Criteria**: Resource management works correctly

---

## Test Suite 6: Performance and Stress Testing

### Test Case 6.1: Extended Live View Streaming

**Objective**: Validate stability during extended streaming

**Prerequisites**:
- Camera connected

**Test Steps**:
1. Start live view streaming
2. Maintain stream for 30 minutes
3. Monitor performance and stability

**Expected Results**:
- ✅ Stable frame rate throughout
- ✅ No memory leaks
- ✅ No crashes or freezes
- ✅ Consistent performance

**Pass Criteria**: Extended streaming remains stable

### Test Case 6.2: Rapid Capture Sequence

**Objective**: Validate rapid capture performance

**Prerequisites**:
- Camera connected

**Test Steps**:
1. Capture 10 images in rapid succession
2. Monitor success rate and timing
3. Verify all images captured correctly

**Expected Results**:
- ✅ All 10 images captured successfully
- ✅ Consistent capture timing
- ✅ No failures or errors
- ✅ All images saved correctly

**Pass Criteria**: Rapid capture works reliably

---

## Test Execution Instructions

### Pre-Test Setup
1. Ensure Sony ZV-E10 camera is fully charged
2. Set camera to PC-Remote mode
3. Connect via USB-C cable
4. Verify camera appears in device list
5. Clear any previous test data

### Test Execution
1. Execute test suites in order of priority
2. Document all results and observations
3. Capture logs for analysis
4. Note any deviations from expected behavior
5. Record performance metrics

### Post-Test Analysis
1. Review all test results
2. Analyze performance metrics
3. Identify any issues or improvements
4. Generate test report
5. Update implementation if needed

---

## Acceptance Criteria

### Critical Requirements (Must Pass)
- ✅ All Priority 1 test cases pass
- ✅ No crashes or freezes
- ✅ Exact PTP protocol compliance
- ✅ Robust error handling

### High Priority Requirements (Should Pass)
- ✅ All Priority 2 test cases pass
- ✅ Performance meets specifications
- ✅ Resource management works correctly

### Overall Acceptance
- ✅ 100% of critical test cases pass
- ✅ 95% of high priority test cases pass
- ✅ No blocking issues identified
- ✅ Ready for production deployment

---

## Test Report Template

### Test Summary
- **Test Date**: [Date]
- **Test Duration**: [Duration]
- **Test Environment**: [Environment Details]
- **Overall Result**: [Pass/Fail]

### Test Results
- **Critical Tests**: X/Y passed
- **High Priority Tests**: X/Y passed
- **Performance Tests**: X/Y passed

### Issues Found
- [List any issues found during testing]

### Recommendations
- [List any recommendations for improvement]

### Final Status
- **Acceptance Decision**: [Accept/Reject]
- **Ready for Production**: [Yes/No]

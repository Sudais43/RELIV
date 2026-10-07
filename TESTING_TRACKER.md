# 🧪 MANUAL TESTING EXECUTION TRACKER

**Project**: Reliv MVP  
**Date Started**: December 19, 2025  
**Tester**: Lead QA Engineer  
**Objective**: Verify runtime behavior and catch silent failures  

---

## 📋 TESTING PROGRESS

### ✅ Pre-Testing Setup
- [ ] App running in debug mode
- [ ] Debug Console open (Ctrl+Shift+Y in VS Code)
- [ ] Device/Emulator WiFi enabled
- [ ] Initial diagnostics baseline captured

### 🔧 CRITICAL FIXES APPLIED (Dec 19, 2025)
- ✅ Fixed snackbar showing after Navigator.pop() (medication, food, activity)
- ✅ Added notification permission request on dashboard load
- ✅ Added validation messages for empty fields
- ✅ Added 500ms delay so users can see success messages
- ✅ Changed to green success messages with checkmark emojis
- ✅ All files compile successfully (0 errors)

**See [FIXES_APPLIED.md](FIXES_APPLIED.md) for detailed changelog**

---

## 🔴 CRITICAL TESTS (Must Pass for MVP)

### Test Suite 1: Data Persistence (Offline Mode)

#### ⬜ Test 1.1: Medication Persistence
**Status**: Not Started  
**Priority**: 🔴 CRITICAL  

**Steps**:
1. ⬜ Turn OFF WiFi/Mobile Data
2. ⬜ Navigate to Medications screen
3. ⬜ Tap "Add Medication"
4. ⬜ Enter: Name="Test Med", Dosage="500mg", Time="10:00 AM"
5. ⬜ Tap "Save Medication"
6. ⬜ Verify snackbar: "Medication added & Reminder set!"
7. ⬜ Force close the app (swipe away)
8. ⬜ Wait 10 seconds
9. ⬜ Reopen the app
10. ⬜ Navigate back to Medications screen

**Expected Result**:
- ✅ "Test Med" is still visible in the list
- ✅ Shows "500mg" and "10:00 AM"

**Actual Result**: _[Record here after testing]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

**Notes**: 

---

#### ⬜ Test 1.2: Food Log Persistence
**Status**: Not Started  
**Priority**: 🟡 HIGH  

**Steps**:
1. ⬜ WiFi OFF
2. ⬜ Navigate to Nutrition screen
3. ⬜ Tap "Add Food"
4. ⬜ Enter: Meal="Test Food", Type="Breakfast", Calories=300
5. ⬜ Save
6. ⬜ Force close app
7. ⬜ Reopen
8. ⬜ Check Nutrition screen

**Expected Result**:
- ✅ "Test Food" appears in food log list
- ✅ Shows 300 calories

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

#### ⬜ Test 1.3: Workout Log Persistence
**Status**: Not Started  
**Priority**: 🟡 HIGH  

**Steps**:
1. ⬜ WiFi OFF
2. ⬜ Navigate to Logs → Workout tab
3. ⬜ Add workout: Exercise="Walking", Duration=30
4. ⬜ Save
5. ⬜ Force close app
6. ⬜ Reopen
7. ⬜ Check Workout tab

**Expected Result**:
- ✅ Workout appears in list with correct duration and calories

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

### Test Suite 2: Notification Scheduling

#### ⬜ Test 2.1: Notification Scheduling
**Status**: Not Started  
**Priority**: 🔴 CRITICAL  

**Steps**:
1. ⬜ Settings → System Diagnostics → Run Full Diagnostics
2. ⬜ Check console output for "Pending Notifications"
3. ⬜ Note the count: ____ notifications
4. ⬜ Add a new medication with time = (current time + 2 minutes)
5. ⬜ Run diagnostics again
6. ⬜ New count: ____ notifications

**Expected Result**:
- ✅ Pending notifications count increased by 1
- ✅ New notification ID matches medication ID

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

#### ⬜ Test 2.2: Notification Triggering
**Status**: Not Started  
**Priority**: 🔴 CRITICAL  

**Steps**:
1. ⬜ Add medication with time = (current time + 1 minute)
2. ⬜ Wait 1-2 minutes
3. ⬜ Lock your phone screen
4. ⬜ Wait for notification

**Expected Result**:
- ✅ Notification appears with correct title and body
- ✅ Shows medication name and dosage

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

#### ⬜ Test 2.3: Notification Cancellation
**Status**: Not Started  
**Priority**: 🟡 HIGH  

**Steps**:
1. ⬜ Run diagnostics, note pending notification count: ____
2. ⬜ Delete a medication from the list
3. ⬜ Run diagnostics again
4. ⬜ New count: ____

**Expected Result**:
- ✅ Pending notifications count decreased by 1

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

### Test Suite 3: Auth State Management

#### ⬜ Test 3.1: Session Persistence
**Status**: Not Started  
**Priority**: 🔴 CRITICAL  

**Steps**:
1. ⬜ Ensure you're logged in
2. ⬜ Note your email in Settings: ______________
3. ⬜ Force close app
4. ⬜ Reopen app

**Expected Result**:
- ✅ App opens directly to Dashboard (not Login screen)
- ✅ Session is maintained

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

#### ⬜ Test 3.2: Logout Behavior
**Status**: Not Started  
**Priority**: 🟡 HIGH  

**Steps**:
1. ⬜ Navigate to Settings
2. ⬜ Tap "Log Out"
3. ⬜ Wait for navigation

**Expected Result**:
- ✅ App automatically navigates to Login screen
- ✅ No manual navigation needed

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

### Test Suite 4: Data Visualization (Charts)

#### ⬜ Test 4.1: Nutrition Chart
**Status**: Not Started  
**Priority**: 🟡 HIGH  

**Steps**:
1. ⬜ Add 3 food logs with different calorie values
2. ⬜ Navigate to Nutrition → View Charts
3. ⬜ Check if chart displays data points

**Expected Result**:
- ✅ Chart shows 3 data points
- ✅ Values match food log calories

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

#### ⬜ Test 4.2: Activity Chart
**Status**: Not Started  
**Priority**: 🟡 HIGH  

**Steps**:
1. ⬜ Add 3 activity logs
2. ⬜ Check activity chart displays data

**Expected Result**:
- ✅ Chart reflects actual activity data

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

### Test Suite 5: Profile Data

#### ⬜ Test 5.1: Profile Persistence
**Status**: Not Started  
**Priority**: 🟡 HIGH  

**Steps**:
1. ⬜ Navigate to Settings/Profile
2. ⬜ Enter profile data: Name, Age, Height, Weight, Goals
3. ⬜ Save
4. ⬜ Force close app
5. ⬜ Reopen and check profile

**Expected Result**:
- ✅ All profile data persists

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

### Test Suite 6: Edge Cases & Error Handling

#### ⬜ Test 6.1: Empty Field Validation
**Status**: Not Started  
**Priority**: 🟢 MEDIUM  

**Steps**:
1. ⬜ Try to add medication with empty name
2. ⬜ Try to add food with empty meal name
3. ⬜ Check if validation prevents submission

**Expected Result**:
- ✅ Form shows validation error
- ✅ Does not save invalid data

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

#### ⬜ Test 6.2: Past Time Notification
**Status**: Not Started  
**Priority**: 🟢 MEDIUM  

**Steps**:
1. ⬜ Add medication with time in the past (e.g., 6:00 AM when it's now 2:00 PM)
2. ⬜ Run diagnostics
3. ⬜ Check if notification scheduled for tomorrow

**Expected Result**:
- ✅ Notification scheduled for next occurrence (tomorrow)

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

#### ⬜ Test 6.3: Large Data Volume
**Status**: Not Started  
**Priority**: 🟢 MEDIUM  

**Steps**:
1. ⬜ Add 20+ medications
2. ⬜ Add 50+ food logs
3. ⬜ Check if UI performs well

**Expected Result**:
- ✅ No lag in scrolling
- ✅ Data loads correctly

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

## 📊 TESTING SUMMARY

### Test Suite 7: AI Insights (Added for FYP)

#### ⬜ Test 7.1: Insights Refresh
**Status**: Not Started  
**Priority**: 🔴 CRITICAL  

**Steps**:
1. ⬜ Log at least one meal and one medication
2. ⬜ Ensure network is ON
3. ⬜ Open Insights tab
4. ⬜ Tap refresh button
5. ⬜ Wait for AI summary to load

**Expected Result**:
- ✅ AI summary text appears
- ✅ Health score ring renders without overlap
- ✅ Charts are readable (not compact/overlapping)

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

#### ⬜ Test 7.2: Prescription OCR (Genkit)
**Status**: Not Started  
**Priority**: 🟡 HIGH  

**Steps**:
1. ⬜ Open Logs → Records → Scan
2. ⬜ Capture clear prescription image
3. ⬜ Wait for AI analysis modal
4. ⬜ Save to records

**Expected Result**:
- ✅ Analysis text displayed
- ✅ Record appears in Prescriptions tab

**Actual Result**: _[Record here]_

**Pass/Fail**: ⬜ PASS  |  ⬜ FAIL

---

**Note:** Mood logging test removed — feature not implemented in current MVP. See `fyp-docs/chapters/chapter-06-testing.md` for full test matrix.

**Total Tests**: 16  
**Tests Passed**: 0  
**Tests Failed**: 0  
**Tests Skipped**: 0  
**Pass Rate**: 0%  

### Critical Tests Status
- [ ] Medication Persistence (1.1)
- [ ] Insights Refresh (7.1)
- [ ] Notification Scheduling (2.1)
- [ ] Notification Triggering (2.2)
- [ ] Session Persistence (3.1)

### Acceptance Criteria
**MVP is ready for FYP defense if**:
- ✅ All CRITICAL tests pass (5/5)
- ✅ At least 80% of HIGH priority tests pass
- ✅ No data loss on app restart
- ✅ Notifications work reliably

---

## 🐛 ISSUES FOUND

### Issue #1: [Title]
**Severity**: 🔴 Critical / 🟡 High / 🟢 Medium / 🔵 Low  
**Test**: [Test number]  
**Description**: [What went wrong]  
**Steps to Reproduce**: [How to recreate]  
**Expected**: [What should happen]  
**Actual**: [What actually happened]  
**Fix Applied**: [What you did to fix it]  
**Retest Status**: ⬜ PASS  |  ⬜ FAIL  

---

### Issue #2: [Title]
_[Same format as above]_

---

## 📝 TESTING NOTES

**Environment**:
- Device: [Phone model or Emulator]
- Android Version: [e.g., Android 12]
- App Version: [Your MVP version]
- Test Duration: [Start time] - [End time]

**Observations**:
- [Any notable behavior]
- [Performance observations]
- [User experience notes]

---

## ✅ SIGN-OFF

**Tested By**: [Your name]  
**Date**: December 19, 2025  
**Overall Assessment**: ⬜ READY FOR DEMO  |  ⬜ NEEDS FIXES  
**Confidence Level**: ⬜ High  |  ⬜ Medium  |  ⬜ Low  

**Final Notes**: [Your summary of testing results]

# Flutter APK Login Fix Guide

## Problem Summary
- ✅ Web login works perfectly for all users
- ❌ APK login only works for super admin, fails for other users

## Implemented Fixes

### 1. Enhanced API Service with Debugging
- Added comprehensive request/response logging
- Improved error handling with specific error messages
- Increased timeout values for mobile networks
- Added SSL certificate handling

### 2. Better Error Handling
- Replaced generic error messages with specific API errors
- Added detailed network error classification
- Improved user feedback for different error types

### 3. Debug Tools
- Created network debugging screen for testing
- Added device info logging
- Implemented connection testing utilities

## Step-by-Step Diagnosis Process

### Step 1: Install Dependencies
```bash
flutter pub get
```

### Step 2: Build Debug APK
```bash
flutter build apk --debug
```

### Step 3: Test with Debug Screen
1. Install the debug APK on your Android device
2. Navigate to the debug screen (you'll need to add a route to it)
3. Test connection and login with detailed logging

### Step 4: Monitor Console Logs
```bash
flutter logs
```

Look for these specific log patterns:
- 🚀 API Request: Shows outgoing requests
- ❌ API Error: Shows detailed error information
- ✅ API Response: Shows successful responses

## Common Issues and Solutions

### Issue 1: SSL Certificate Problems
**Symptoms**: SSL handshake errors, certificate validation failures
**Solution**: The SSL fix in `NetworkConfig` handles this automatically

### Issue 2: Network Timeouts
**Symptoms**: Connection timeout errors
**Solution**: Increased timeout to 15 seconds in `ApiService`

### Issue 3: Backend Role Restrictions
**Symptoms**: 403 Forbidden errors for non-admin users
**Solution**: Check backend authentication logic (see BACKEND_CHECKLIST.md)

### Issue 4: CORS Issues
**Symptoms**: Cross-origin request blocked
**Solution**: Ensure backend allows mobile app origins

## Testing Checklist

### Before Testing
- [ ] Backend is running and accessible
- [ ] Test user credentials are correct
- [ ] Debug APK is installed
- [ ] Flutter logs are being monitored

### During Testing
- [ ] Test with super admin account (should work)
- [ ] Test with regular user account (currently failing)
- [ ] Check console logs for detailed error messages
- [ ] Verify request format matches backend expectations

### After Testing
- [ ] Document specific error messages
- [ ] Compare web vs mobile request differences
- [ ] Check backend logs for authentication attempts

## Quick Debug Commands

### Test API Directly
```bash
curl -X POST "https://duka-saleapp.onrender.com/auth/login" \
     -H "Content-Type: application/json" \
     -d '{"email": "user@example.com", "password": "password123"}'
```

### Monitor Flutter Logs
```bash
flutter logs --verbose
```

### Build with Different Options
```bash
# Debug build
flutter build apk --debug

# Release build
flutter build apk --release

# Profile build
flutter build apk --profile
```

## Expected Outcomes

After implementing these fixes:

1. **Detailed Error Messages**: You'll see exactly why login fails
2. **Request Logging**: You can verify what's being sent to the backend
3. **Network Diagnostics**: You can test connectivity independently
4. **SSL Handling**: Certificate issues are resolved

## Next Steps if Issues Persist

1. **Check Backend Logs**: Verify the backend receives login requests
2. **Compare Requests**: Use tools like Charles Proxy to compare web vs mobile requests
3. **Test Different Users**: Ensure the issue affects all non-admin users
4. **Network Analysis**: Use Android's Network Inspector to analyze traffic

## Files Modified

1. `lib/services/api_service.dart` - Enhanced with logging and error handling
2. `lib/services/auth_service.dart` - Improved error handling
3. `lib/providers/auth_provider.dart` - Better error message display
4. `lib/main.dart` - Added debugging initialization
5. `pubspec.yaml` - Added debugging dependencies
6. `lib/utils/network_config.dart` - New SSL handling utilities
7. `lib/utils/debug_helper.dart` - New debugging utilities
8. `lib/screens/debug/network_debug_screen.dart` - New debug interface

## Backend Checklist

See `BACKEND_CHECKLIST.md` for comprehensive backend verification steps.

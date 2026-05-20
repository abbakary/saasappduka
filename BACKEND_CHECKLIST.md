# FastAPI Backend Authentication Checklist

## Issues to Check in Your FastAPI Backend

### 1. CORS Configuration
Make sure your backend allows requests from mobile apps:

```python
from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify your app domains
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

### 2. JWT Token Configuration
Check if your JWT tokens have proper expiration and are correctly signed:

```python
from datetime import datetime, timedelta
from jose import JWTError, jwt

SECRET_KEY = "your-secret-key"  # Use environment variable
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 30

def create_access_token(data: dict, expires_delta: timedelta = None):
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=15)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt
```

### 3. User Role Validation
Ensure your login endpoint doesn't have role restrictions that block non-admin users:

```python
@app.post("/auth/login")
async def login(email: str, password: str, db: Session = Depends(get_db)):
    user = authenticate_user(db, email, password)
    if not user:
        raise HTTPException(
            status_code=401,
            detail="Incorrect email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    # Make sure this line exists and works for ALL users
    access_token = create_access_token(data={"sub": user.email})
    
    return {
        "access_token": access_token,
        "token_type": "bearer",
        "user": {
            "id": user.id,
            "email": user.email,
            "role": user.role,  # Ensure role is included
        }
    }
```

### 4. Database Connection Issues
Check if your database connection is stable and not timing out:

```python
# Check database connection timeout
engine = create_engine(
    DATABASE_URL,
    pool_pre_ping=True,
    pool_recycle=300,  # Recycle connections every 5 minutes
    connect_args={"connect_timeout": 10}
)
```

### 5. Request Logging
Add logging to debug authentication issues:

```python
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

@app.post("/auth/login")
async def login(request: Request, email: str, password: str, db: Session = Depends(get_db)):
    logger.info(f"Login attempt for email: {email} from IP: {request.client.host}")
    
    user = authenticate_user(db, email, password)
    if not user:
        logger.warning(f"Failed login attempt for email: {email}")
        raise HTTPException(status_code=401, detail="Incorrect email or password")
    
    logger.info(f"Successful login for email: {email}, role: {user.role}")
    
    access_token = create_access_token(data={"sub": user.email})
    return {"access_token": access_token, "token_type": "bearer"}
```

### 6. User Authentication Function
Verify your authenticate_user function works for all user types:

```python
def authenticate_user(db: Session, email: str, password: str):
    user = db.query(User).filter(User.email == email).first()
    if not user:
        return False
    if not verify_password(password, user.hashed_password):
        return False
    return user
```

## Common Backend Issues That Cause Mobile Login Problems

1. **Role-based restrictions** - Backend might only allow admin users to authenticate
2. **Database connection timeouts** - Mobile requests might timeout faster than web
3. **CORS issues** - Mobile apps might be blocked by CORS policies
4. **JWT token issues** - Token generation might fail for non-admin users
5. **Rate limiting** - Backend might block repeated login attempts from mobile
6. **User status validation** - Backend might check user.active field that's False for non-admins

## Testing Your Backend

Test your backend endpoint directly:

```bash
# Test login with curl
curl -X POST "https://duka-saleapp.onrender.com/auth/login" \
     -H "Content-Type: application/json" \
     -d '{"email": "user@example.com", "password": "password123"}'
```

Check the response structure and ensure it returns the same data for admin and non-admin users.

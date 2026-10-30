from typing import List, Optional
from pydantic import BaseModel


class PhoneRequest(BaseModel):
    phone_number: str


class VerifyRequest(BaseModel):
    phone_number: str
    code: str


class AuthResponse(BaseModel):
    access_token: str
    is_new_user: bool
    message: str


class ProfileUpdateRequest(BaseModel):
    phone_number: str
    name: str
    bio: Optional[str] = None
    interests: Optional[List[str]] = None
    discovery_source: Optional[str] = None
    avatar_base64: Optional[str] = None
    cover_base64: Optional[str] = None
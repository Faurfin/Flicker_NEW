from typing import List, Literal, Optional
from pydantic import BaseModel


class RecommendedUser(BaseModel):
    id: str
    username: str
    subtitle: str
    avatar: str


class HideUserRequest(BaseModel):
    hidden_user_id: int


class UserProfileDetailResponse(BaseModel):
    id: int
    username: str
    avatar_url: Optional[str] = None
    cover_url: Optional[str] = None
    bio: str
    friends_count: int
    friendship_status: Literal["none", "request_sent", "friends", "self"]


class ProfileUpdateRequest(BaseModel):
    phone_number: str
    name: str
    bio: Optional[str] = None
    interests: Optional[list[str]] = None
    discovery_source: Optional[str] = None
    avatar_base64: Optional[str] = None
    cover_base64: Optional[str] = None
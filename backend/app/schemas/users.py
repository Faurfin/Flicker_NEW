from typing import List, Literal, Optional
from pydantic import BaseModel

PrivacyKey = Literal[
    "who_can_message",
    "who_can_add_friend",
    "who_sees_online",
    "who_sees_stories",
]
PrivacyValue = Literal["all", "friends", "nobody", "contacts"]


class PrivacySettingUpdateRequest(BaseModel):
    key: PrivacyKey
    value: PrivacyValue
    phone_number: Optional[str] = None


class PrivacySettingsResponse(BaseModel):
    who_can_message: PrivacyValue = "friends"
    who_can_add_friend: PrivacyValue = "friends"
    who_sees_online: PrivacyValue = "friends"
    who_sees_stories: PrivacyValue = "friends"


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
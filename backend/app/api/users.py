from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, and_, not_, or_, func
from pydantic import BaseModel

from app.db.database import get_db
from app.db.models import User, HiddenRecommendation, Friendship
from app.schemas.users import (
    RecommendedUser,
    HideUserRequest,
    UserProfileDetailResponse,
    PrivacySettingUpdateRequest,
    PrivacySettingsResponse,
)

router = APIRouter(prefix="/users", tags=["Пользователи"])


@router.get("/recommendations", response_model=list[RecommendedUser])
async def get_recommendations(
    phone_number: str,
    db: AsyncSession = Depends(get_db),
):
    user_query = await db.execute(
        select(User).where(User.phone_number == phone_number)
    )
    current_user = user_query.scalars().first()

    if not current_user or not current_user.interests:
        return []

    hidden_query = await db.execute(
        select(HiddenRecommendation.hidden_user_id).where(
            HiddenRecommendation.user_id == current_user.id
        )
    )
    hidden_ids = hidden_query.scalars().all()

    query = select(User).where(
        and_(
            User.id != current_user.id,
            User.interests.overlap(current_user.interests),
        )
    )

    if hidden_ids:
        query = query.where(not_(User.id.in_(hidden_ids)))

    query = query.limit(5)
    result = await db.execute(query)
    matching_users = result.scalars().all()

    recommendations = []
    for u in matching_users:
        common = set(current_user.interests) & set(u.interests)
        common_str = ", ".join(list(common)[:2])

        avatar = u.avatar_url
        if avatar and not avatar.startswith("http"):
            avatar = f"http://localhost:8000/{avatar.lstrip('/')}"
        elif not avatar:
            avatar = "https://i.pravatar.cc/150"

        recommendations.append(
            RecommendedUser(
                id=str(u.id),
                username=u.name or "Без имени",
                subtitle=f"Общие интересы: {common_str}",
                avatar=avatar,
            )
        )

    return recommendations


@router.post("/hide-recommendation")
async def hide_recommendation(
    request: HideUserRequest,
    phone_number: str,
    db: AsyncSession = Depends(get_db),
):
    user_query = await db.execute(
        select(User).where(User.phone_number == phone_number)
    )
    current_user = user_query.scalars().first()

    if not current_user:
        raise HTTPException(status_code=404)

    hidden_record = HiddenRecommendation(
        user_id=current_user.id,
        hidden_user_id=request.hidden_user_id,
    )
    db.add(hidden_record)
    await db.commit()

    return {"message": "Пользователь скрыт"}


class UserProfile(BaseModel):
    id: str
    username: str
    avatar: str
    link: str


@router.get("/me", response_model=UserProfile)
async def get_my_profile(
    phone_number: str,
    db: AsyncSession = Depends(get_db),
):
    user_query = await db.execute(
        select(User).where(User.phone_number == phone_number)
    )
    current_user = user_query.scalars().first()

    if not current_user:
        raise HTTPException(status_code=404, detail="Пользователь не найден")

    avatar = current_user.avatar_url
    if avatar and not avatar.startswith("http"):
        avatar = f"http://localhost:8000/{avatar.lstrip('/')}"
    elif not avatar:
        avatar = "https://i.pravatar.cc/150"

    username = current_user.name or f"user_{current_user.id}"

    return UserProfile(
        id=str(current_user.id),
        username=username,
        avatar=avatar,
        link=f"fliker://app/profile/{username}",
    )


@router.get("/me/privacy", response_model=PrivacySettingsResponse)
async def get_my_privacy_settings(
    phone_number: str = Query(...),
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(
        select(User).where(User.phone_number == phone_number)
    )
    current_user = result.scalars().first()
    if not current_user:
        raise HTTPException(status_code=404, detail="Пользователь не найден")

    return PrivacySettingsResponse(
        who_can_message=current_user.who_can_message or "friends",
        who_can_add_friend=current_user.who_can_add_friend or "friends",
        who_sees_online=current_user.who_sees_online or "friends",
        who_sees_stories=current_user.who_sees_stories or "friends",
    )


@router.patch("/me/privacy", response_model=PrivacySettingsResponse)
async def update_my_privacy_setting(
    payload: PrivacySettingUpdateRequest,
    phone_number: Optional[str] = Query(None),
    db: AsyncSession = Depends(get_db),
):
    target_phone = phone_number or payload.phone_number
    if not target_phone:
        raise HTTPException(status_code=400, detail="Не указан phone_number")

    result = await db.execute(
        select(User).where(User.phone_number == target_phone)
    )
    current_user = result.scalars().first()
    if not current_user:
        raise HTTPException(status_code=404, detail="Пользователь не найден")

    setattr(current_user, payload.key, payload.value)
    await db.commit()
    await db.refresh(current_user)

    return PrivacySettingsResponse(
        who_can_message=current_user.who_can_message or "friends",
        who_can_add_friend=current_user.who_can_add_friend or "friends",
        who_sees_online=current_user.who_sees_online or "friends",
        who_sees_stories=current_user.who_sees_stories or "friends",
    )


@router.get("/search")
async def search_users(
    q: str = Query(""),
    phone_number: str = Query(None),
    db: AsyncSession = Depends(get_db),
):
    stmt = select(User)
    if phone_number:
        stmt = stmt.filter(User.phone_number != phone_number)

    if q.strip():
        stmt = stmt.filter(User.name.ilike(f"%{q}%")).limit(20)
    else:
        stmt = stmt.limit(5)

    result = await db.execute(stmt)
    users = result.scalars().all()

    results = []
    for user in users:
        results.append(
            {
                "id": user.id,
                "username": user.name,
                "avatar": getattr(user, "avatar_url", None)
                or "https://via.placeholder.com/150",
                "followers_count": getattr(user, "followers_count", 24),
            }
        )
    return results


@router.get("/{user_id}", response_model=UserProfileDetailResponse)
async def get_user_profile_by_id(
    user_id: int,
    phone_number: str = Query(None),
    db: AsyncSession = Depends(get_db),
):
    target_query = await db.execute(select(User).where(User.id == user_id))
    target_user = target_query.scalars().first()

    if not target_user:
        raise HTTPException(status_code=404, detail="Пользователь не найден")

    friends_count_query = await db.execute(
        select(func.count(Friendship.id)).where(
            and_(
                Friendship.status == "accepted",
                or_(
                    Friendship.requester_id == target_user.id,
                    Friendship.addressee_id == target_user.id,
                ),
            )
        )
    )
    friends_count = friends_count_query.scalar() or 0

    friendship_status = "none"
    if phone_number:
        current_query = await db.execute(
            select(User).where(User.phone_number == phone_number)
        )
        current_user = current_query.scalars().first()

        if current_user:
            if current_user.id == target_user.id:
                friendship_status = "self"
            else:
                rel_query = await db.execute(
                    select(Friendship).where(
                        or_(
                            and_(
                                Friendship.requester_id == current_user.id,
                                Friendship.addressee_id == target_user.id,
                            ),
                            and_(
                                Friendship.requester_id == target_user.id,
                                Friendship.addressee_id == current_user.id,
                            ),
                        )
                    )
                )
                relation = rel_query.scalars().first()
                if relation:
                    if relation.status == "accepted":
                        friendship_status = "friends"
                    elif relation.status == "pending":
                        friendship_status = "request_sent"

    avatar_url = target_user.avatar_url
    if avatar_url and not avatar_url.startswith("http"):
        avatar_url = f"http://localhost:8000/{avatar_url.lstrip('/')}"

    cover_url = getattr(target_user, "cover_url", None)
    if cover_url and not cover_url.startswith("http"):
        cover_url = f"http://localhost:8000/{cover_url.lstrip('/')}"

    if target_user.bio:
        bio_text = target_user.bio
    elif target_user.interests:
        bio_text = f"Интересы: {', '.join(target_user.interests)}"
    else:
        bio_text = "Пользователь пока ничего не рассказал о себе"

    username = target_user.name or f"user_{target_user.id}"

    return UserProfileDetailResponse(
        id=target_user.id,
        username=username,
        avatar_url=avatar_url,
        cover_url=cover_url,
        bio=bio_text,
        friends_count=friends_count,
        friendship_status=friendship_status,
    )
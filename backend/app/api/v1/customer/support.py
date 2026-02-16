from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from sqlalchemy.orm import selectinload

from app.db.database import get_db
from app.core.security import get_current_user
from app.models.user import User
from app.models.support import SupportTicket, TicketMessage, TicketStatus
from app.schemas.support import (
    SupportTicketCreate,
    SupportTicketResponse,
    TicketMessageCreate,
    TicketMessageResponse
)

router = APIRouter()

@router.post("/", response_model=SupportTicketResponse, status_code=status.HTTP_201_CREATED)
async def create_ticket(
    ticket_in: SupportTicketCreate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Create a new support ticket.
    """
    ticket = SupportTicket(
        user_id=current_user.id,
        subject=ticket_in.subject,
        description=ticket_in.description,
        category=ticket_in.category,
        priority=ticket_in.priority
    )
    db.add(ticket)
    await db.commit()
    await db.refresh(ticket)
    
    # Reload with messages to satisfy Pydantic response model
    result = await db.execute(
        select(SupportTicket)
        .options(selectinload(SupportTicket.messages))
        .where(SupportTicket.id == ticket.id)
    )
    ticket = result.scalar_one()
    return ticket

@router.get("/", response_model=List[SupportTicketResponse])
async def list_my_tickets(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    List all tickets created by the current user.
    """
    result = await db.execute(
        select(SupportTicket)
        .where(SupportTicket.user_id == current_user.id)
        .options(selectinload(SupportTicket.messages))
        .order_by(SupportTicket.created_at.desc())
    )
    tickets = result.scalars().all()
    return tickets

@router.get("/{ticket_id}", response_model=SupportTicketResponse)
async def get_ticket_detail(
    ticket_id: str,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Get details of a specific ticket, including messages.
    """
    result = await db.execute(
        select(SupportTicket)
        .where(SupportTicket.id == ticket_id, SupportTicket.user_id == current_user.id)
        .options(selectinload(SupportTicket.messages))
    )
    ticket = result.scalar_one_or_none()
    
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found")
        
    return ticket

@router.post("/{ticket_id}/reply", response_model=TicketMessageResponse)
async def reply_to_ticket(
    ticket_id: str,
    message_in: TicketMessageCreate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Reply to an existing ticket.
    """
    # Verify ticket ownership
    result = await db.execute(
        select(SupportTicket)
        .where(SupportTicket.id == ticket_id, SupportTicket.user_id == current_user.id)
    )
    ticket = result.scalar_one_or_none()
    
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found")

    if ticket.status == TicketStatus.CLOSED:
         raise HTTPException(status_code=400, detail="Cannot reply to a closed ticket")

    # Create message
    new_message = TicketMessage(
        ticket_id=ticket.id,
        sender_id=current_user.id,
        message=message_in.message
    )
    
    # Optional: Re-open ticket if it was resolved?
    # For now, let's just add the message.
    
    db.add(new_message)
    await db.commit()
    await db.refresh(new_message)
    return new_message

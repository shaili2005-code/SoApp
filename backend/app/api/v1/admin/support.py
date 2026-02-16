from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from sqlalchemy.orm import selectinload

from app.db.database import get_db
from app.core.security import require_admin, get_current_user
from app.models.user import User
from app.models.support import SupportTicket, TicketMessage, TicketStatus, TicketPriority
from app.schemas.support import (
    SupportTicketResponse,
    SupportTicketUpdate,
    TicketMessageCreate,
    TicketMessageResponse
)

router = APIRouter()

@router.get("/", response_model=List[SupportTicketResponse])
async def list_all_tickets(
    status_filter: Optional[TicketStatus] = Query(None, alias="status"),
    priority_filter: Optional[TicketPriority] = Query(None, alias="priority"),
    skip: int = 0,
    limit: int = 50,
    db: AsyncSession = Depends(get_db)
):
    """
    List all support tickets with optional filtering.
    """
    query = select(SupportTicket).order_by(SupportTicket.created_at.desc())
    
    if status_filter:
        query = query.where(SupportTicket.status == status_filter)
    if priority_filter:
        query = query.where(SupportTicket.priority == priority_filter)
        
    query = query.options(selectinload(SupportTicket.messages)).offset(skip).limit(limit)
    
    result = await db.execute(query)
    tickets = result.scalars().all()
    return tickets

@router.get("/{ticket_id}", response_model=SupportTicketResponse)
async def get_ticket_detail_admin(
    ticket_id: str,
    db: AsyncSession = Depends(get_db)
):
    """
    Get details of any ticket.
    """
    result = await db.execute(
        select(SupportTicket)
        .where(SupportTicket.id == ticket_id)
        .options(selectinload(SupportTicket.messages))
    )
    ticket = result.scalar_one_or_none()
    
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found")
        
    return ticket

@router.patch("/{ticket_id}", response_model=SupportTicketResponse)
async def update_ticket(
    ticket_id: str,
    update_in: SupportTicketUpdate,
    db: AsyncSession = Depends(get_db)
):
    """
    Update ticket status, priority, or admin notes.
    """
    result = await db.execute(select(SupportTicket).where(SupportTicket.id == ticket_id))
    ticket = result.scalar_one_or_none()
    
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found")
        
    if update_in.status:
        ticket.status = update_in.status
    if update_in.priority:
        ticket.priority = update_in.priority
    if update_in.admin_notes:
        ticket.admin_notes = update_in.admin_notes
        
    await db.commit()
    # Reload with messages
    result = await db.execute(
        select(SupportTicket)
        .where(SupportTicket.id == ticket.id)
        .options(selectinload(SupportTicket.messages))
    )
    ticket = result.scalar_one()
    return ticket

@router.post("/{ticket_id}/reply", response_model=TicketMessageResponse)
async def admin_reply(
    ticket_id: str,
    message_in: TicketMessageCreate,
    current_user: User = Depends(get_current_user), # Should be admin due to router dependency
    db: AsyncSession = Depends(get_db)
):
    """
    Admin reply to a ticket.
    """
    result = await db.execute(select(SupportTicket).where(SupportTicket.id == ticket_id))
    ticket = result.scalar_one_or_none()
    
    if not ticket:
        raise HTTPException(status_code=404, detail="Ticket not found")

    new_message = TicketMessage(
        ticket_id=ticket.id,
        sender_id=current_user.id,
        message=message_in.message
    )
    
    # Auto-update status to IN_PROGRESS if currently OPEN
    if ticket.status == TicketStatus.OPEN:
        ticket.status = TicketStatus.IN_PROGRESS
        
    db.add(new_message)
    await db.commit()
    await db.refresh(new_message)
    return new_message

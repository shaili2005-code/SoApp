from typing import Optional, List
from datetime import datetime
from uuid import UUID
from pydantic import BaseModel
from app.models.support import TicketStatus, TicketPriority, TicketCategory

# --- Message Schemas ---
class TicketMessageBase(BaseModel):
    message: str

class TicketMessageCreate(TicketMessageBase):
    pass

class TicketMessageResponse(TicketMessageBase):
    id: UUID
    ticket_id: UUID
    sender_id: UUID
    created_at: datetime
    sender_name: Optional[str] = None # Calculated field

    class Config:
        from_attributes = True

# --- Ticket Schemas ---
class SupportTicketBase(BaseModel):
    subject: str
    description: str
    category: TicketCategory = TicketCategory.GENERAL
    priority: TicketPriority = TicketPriority.MEDIUM

class SupportTicketCreate(SupportTicketBase):
    pass

class SupportTicketUpdate(BaseModel):
    status: Optional[TicketStatus] = None
    priority: Optional[TicketPriority] = None
    admin_notes: Optional[str] = None

class SupportTicketResponse(SupportTicketBase):
    id: UUID
    user_id: UUID
    status: TicketStatus
    admin_notes: Optional[str] = None
    created_at: datetime
    updated_at: Optional[datetime] = None
    messages: List[TicketMessageResponse] = []

    class Config:
        from_attributes = True

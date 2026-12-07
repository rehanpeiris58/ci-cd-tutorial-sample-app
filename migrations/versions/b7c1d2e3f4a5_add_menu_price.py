"""add menu price

Revision ID: b7c1d2e3f4a5
Revises: 461de817e3d2
"""
from alembic import op
import sqlalchemy as sa


revision = 'b7c1d2e3f4a5'
down_revision = '461de817e3d2'
branch_labels = None
depends_on = None


def upgrade():
    op.add_column('menu', sa.Column('price', sa.Integer(), nullable=False, server_default='0'))


def downgrade():
    op.drop_column('menu', 'price')

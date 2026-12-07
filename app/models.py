from app import db

class Menu(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(64), index=True)
    price = db.Column(db.Integer, nullable=False, default=0, server_default='0')

    def __repr__(self):
        return '<Menu {}>'.format(self.name)

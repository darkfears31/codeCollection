from sqlalchemy.orm import DeclarativeBase, mapped_column, Mapped

class Helper(DeclarativeBase):
    pass

class Student(Helper):
    __tablename__='students'
    Id:Mapped[int] = mapped_column(Integer, primary_key=True)
    LName:Mapped[str] = mapped_column(String(30), nullable=False)
    FName:Mapped[str] = mapped_column(String(30), nullable=False)
    Semester:Mapped[int] = mapped_column(Integer, nullable=False)
    GPA:Mapped[Decimal] = mapped_column(Numberic(3,2), default='0.0', nullable=False)

    __table_args__ = (
        CheckConstraint('Semester > 0 AND Semester <= 8', name = 'Check Semester Value'),
        CheckConstraint('GPA > 0.0 AND GPA <= 4.0', name = 'Check GPA Value'),
    )

engine = create_engine('sqlite://students.db', echo=True) # chnge this to false
Helper.metadata.create_all(engine)

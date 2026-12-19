from sqlalchemy import create_engine, select, func, String, Float
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, sessionmaker
import csv
import json

engine = create_engine("sqlite:///real_estate.db")


class Base(DeclarativeBase):
    pass


class Apartment(Base):
    __tablename__ = "apartments"
    id: Mapped[int] = mapped_column(primary_key=True)
    district: Mapped[str] = mapped_column(String(50), nullable=False)
    rooms: Mapped[int] = mapped_column(nullable=False)
    area_sqm: Mapped[float] = mapped_column(nullable=False)
    price_usd: Mapped[float] = mapped_column(nullable=False)
    floor: Mapped[int] = mapped_column(nullable=False)

    def __repr__(self) -> str:
        return f"<Apartment(id={self.id}, district='{self.district}', rooms={self.rooms})>"


Base.metadata.create_all(engine)
SessionLocal = sessionmaker(bind=engine, expire_on_commit=False)

aparments = []
with open("apartments.csv", 'r', newline="") as f:
    for row in csv.DictReader(f):
        aparments.append(Apartment(district=row["district"], rooms=int(row["rooms"]), area_sqm=float(
            row["area_sqm"]), price_usd=float(row["price_usd"]), floor=int(row["floor"])))
with SessionLocal() as session:
    session.add_all(aparments)
    session.commit()

stmt = (select(Apartment.district, func.avg(Apartment.price_usd).label("avg_price"),
               func.min(Apartment.area_sqm).label("min_area"),
               func.max(Apartment.area_sqm).label("max_area"),
               func.count(Apartment.id).label("apartment_count")).group_by(Apartment.district).order_by(Apartment.district))
with SessionLocal() as session:
    rows = session.execute(stmt).all()

for row in rows:
    print(row)

report = []
for row in rows:
    report.append({"district": row.district, "avg_price_usd": round(row.avg_price, 2), "min_area_sqm": round(row.min_area, 2), "max_area_sqm": round(row.max_area, 2),
                   "apartment_count": row.apartment_count})

with open("district_report.json", 'w') as f:
    json.dump(report, f, indent=2)

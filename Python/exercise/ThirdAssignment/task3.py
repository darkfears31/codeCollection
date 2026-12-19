import json
from pydantic import BaseModel, Field, ValidationError, model_validator


class Produt(BaseModel):
    sku: str
    name: str
    price: float = Field(gt=0)
    discount_price: float = Field(ge=0)

    @model_validator(mode="after")
    def check_discount(self) -> "Produt":
        if self.discount_price >= self.price:
            raise ValueError("Discount price can't be greater than price.")
        return self


with open("products.json", 'r') as f:
    rawData = json.load(f)

normalData = []
invalid = 0
for item in rawData:
    try:
        product = Produt(**item)
    except ValidationError:
        invalid += 1
        continue
    normalData.append(product.model_dump())

with open("normalData.json", 'w') as f:
    json.dump(normalData, f, indent=2)

print(len(normalData), "valid,", invalid, "invalid")

class CarUs::ShopInventory < ApplicationRecord
  # Shelf quantities from the filter stock audit - POS territory: table now, UI later.
  validates :part_number, presence: true
end

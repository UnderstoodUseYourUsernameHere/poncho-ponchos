class_name Act

enum Type { NONE, CHOP, PLANT, WATER, HARVEST, REFILL, BANK, SHOP }

const DURATION := {
	Type.CHOP: 0.5, Type.PLANT: 0.35, Type.WATER: 0.4, Type.HARVEST: 0.4,
	Type.REFILL: 0.6, Type.BANK: 0.3, Type.SHOP: 0.0
}

const LABEL := {
	Type.NONE: "", Type.CHOP: "Chop", Type.PLANT: "Plant", Type.WATER: "Water", 
	Type.HARVEST: "Harvest", Type.REFILL: "Refill can", Type.BANK: "Bank berries",
	Type.SHOP: "Buy seds"
}

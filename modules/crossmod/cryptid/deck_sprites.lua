local zero_edeck_sprites = {
	suit = {
		zero_Brights = { atlas = "zero_decks", pos = { x = 1, y = 0 } },
	},
	enhancement = {
		m_zero_suit_yourself = { atlas = "zero_decks", pos = { x = 2, y = 0 } },
		m_zero_sunsteel = { atlas = "zero_decks", pos = { x = 3, y = 0 } },
	},
	edition = {
		e_zero_gala = { atlas = "zero_decks", pos = { x = 0, y = 2 } },
		e_zero_occult = { atlas = "zero_decks", pos = { x = 1, y = 2 } },
	},
}

local alias__SMODS_injectItems = SMODS.injectItems
function SMODS.injectItems(...)
	alias__SMODS_injectItems(...)
	local sprites = Cryptid and Cryptid.edeck_sprites
	if not sprites then return end
	for deck_type, entries in pairs(zero_edeck_sprites) do
		if sprites[deck_type] then
			for key, sprite in pairs(entries) do
				sprites[deck_type][key] = sprite
			end
		end
	end
end

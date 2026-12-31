local zero_fcg_code_fu_rate = 0.003
local zero_fcg_replace_rate = 0.2

local function zero_fcg_pack(key, pos, size, choose, cost)
	SMODS.Booster {
		key = key,
		kind = "zero_FCG",
		atlas = "zero_booster",
		pos = pos,
		config = { extra = size, choose = choose },
		cost = cost,
		weight = 0,
		unlocked = true,
		discovered = true,
		group_key = "k_zero_fcg_pack",
		in_pool = function(self, args)
			return false
		end,
		create_card = function(self, card, i)
			if pseudorandom("zero_fcg_code_fu") < zero_fcg_code_fu_rate then
				return { set = "Spectral", key = "c_zero_code_fu", area = G.pack_cards, skip_materialize = true, key_append = "zero_fcg" }
			end
			return { set = "zero_FCG", area = G.pack_cards, skip_materialize = true, key_append = "zero_fcg" }
		end,
		ease_background_colour = function(self)
			ease_background_colour_blind(G.STATES.BUFFOON_PACK)
		end,
	}
end

zero_fcg_pack("fcg_normal_1", { x = 4, y = 1 }, 2, 1, 4)
zero_fcg_pack("fcg_normal_2", { x = 5, y = 1 }, 2, 1, 4)
zero_fcg_pack("fcg_jumbo_1", { x = 6, y = 1 }, 4, 1, 6)
zero_fcg_pack("fcg_mega_1", { x = 7, y = 1 }, 4, 2, 8)

local zero_fcg_equivalents = {
	p_buffoon_normal_1 = "p_zero_fcg_normal_1",
	p_buffoon_normal_2 = "p_zero_fcg_normal_2",
	p_buffoon_jumbo_1 = "p_zero_fcg_jumbo_1",
	p_buffoon_mega_1 = "p_zero_fcg_mega_1",
}

local alias__get_pack = get_pack
function get_pack(_key, _type)
	local center = alias__get_pack(_key, _type)
	local replacement = center and zero_fcg_equivalents[center.key]
	if _key == "shop_pack" and replacement and G.P_CENTERS[replacement] and not G.GAME.banned_keys[replacement]
		and pseudorandom("zero_fcg_replace") < zero_fcg_replace_rate then
		return G.P_CENTERS[replacement]
	end
	return center
end

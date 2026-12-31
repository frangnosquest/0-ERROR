CardPronouns.Pronoun {
	colour = HEX("99E0E8"),
	text_colour = G.C.WHITE,
	pronoun_table = { "mirror :P" },
	in_pool = function()
		return false
	end,
	key = "mirror"
}

CardPronouns.Pronoun {
	colour = HEX("000000"),
	text_colour = G.C.WHITE,
	pronoun_table = { "" },
	in_pool = function()
		return false
	end,
	key = "empty"
}

CardPronouns.Pronoun {
	colour = HEX("948066"),
	text_colour = G.C.WHITE,
	pronoun_table = { "It", "They", "Thon" },
	in_pool = function()
		return false
	end,
	key = "it_they_thon"
}

CardPronouns.Pronoun {
	colour = HEX("FF90FF"),
    text_colour = G.C.WHITE,
    pronoun_table = { "She", "Any" },
	in_pool = function()
		return false
	end,
	key = "she_any"
}

CardPronouns.Pronoun {
	colour = HEX("E791E7"),
    text_colour = G.C.WHITE,
    pronoun_table = { "She", "They" },
	in_pool = function()
		return false
	end,
	key = "she_they"
}

CardPronouns.Pronoun {
	colour = SMODS.Gradients.zero_she_he,
    text_colour = G.C.WHITE,
    pronoun_table = { "She", "He" },
	in_pool = function()
		return false
	end,
	key = "she_he"
}

CardPronouns.Pronoun {
	colour = HEX("6FA0E8"),
    text_colour = G.C.WHITE,
    pronoun_table = { "He", "Any" },
	in_pool = function()
		return false
	end,
	key = "he_any"
}

CardPronouns.Pronoun {
	colour = HEX("8F5FBF"),
	text_colour = G.C.WHITE,
	pronoun_table = { "It", "They" },
	in_pool = function()
		return false
	end,
	key = "it_they"
}

CardPronouns.Pronoun {
	colour = HEX("8579FC"),
	text_colour = G.C.WHITE,
	pronoun_table = { "They", "He" },
	in_pool = function()
		return false
	end,
	key = "they_he"
}

CardPronouns.Pronoun {
	colour = HEX("E58FC4"),
	text_colour = G.C.WHITE,
	pronoun_table = { "They", "It" },
	in_pool = function()
		return false
	end,
	key = "they_it"
}


-- small tweaks so that one joker can have TWO pronoun badges, for star-colored sky

local function zero_pronoun_badge(badge)
	return {
		n = G.UIT.R,
		config = { align = "cm" },
		nodes = {
			{
				n = G.UIT.R,
				config = { align = "cm", colour = badge.colour, r = 0.1, minw = 2, minh = 0.36, emboss = 0.05, padding = 0.027 },
				nodes = {
					{ n = G.UIT.B, config = { h = 0.1, w = 0.03 } },
					{
						n = G.UIT.O,
						config = {
							object = DynaText({
								string = CardPronouns.format(badge.pronoun_table),
								colours = { badge.text_colour or G.C.WHITE },
								silent = true,
								float = true,
								shadow = true,
								offset_y = -0.03,
								spacing = 1,
								scale = 0.33 * 0.9,
							}),
						},
					},
					{ n = G.UIT.B, config = { h = 0.1, w = 0.03 } },
				},
			},
		},
	}
end

local alias__SMODS_create_mod_badges = SMODS.create_mod_badges
function SMODS.create_mod_badges(obj, badges)
	alias__SMODS_create_mod_badges(obj, badges)
	if not obj or not obj.key or obj.is_rank or obj.is_suit then return end
	local center = G.P_CENTERS[obj.key]
	if not center or not center.pronoun_badges then return end
	if obj.mod and center.original_mod and obj.mod ~= center.original_mod then return end
	badges[#badges] = nil
	for _, key in ipairs(center.pronoun_badges) do
		local badge = CardPronouns.badge_types[key]
		if badge then
			badges[#badges + 1] = zero_pronoun_badge(badge)
		end
	end
end
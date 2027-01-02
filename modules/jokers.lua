SMODS.Atlas {
  key = "zero_jokers",
  px = 71,
  py = 95,
  path = "zero_jokers.png"
}

SMODS.Atlas {
  key = "zero_jokers_2",
  px = 71,
  py = 95,
  path = "zero_jokers_2.png"
}

if not SMODS.ObjectTypes.Food then
	SMODS.ObjectType {
		key = "Food",
		default = "j_egg",
		cards = {
			j_gros_michel = true,
			j_egg = true,
			j_ice_cream = true,
			j_cavendish = true,
			j_turtle_bean = true,
			j_diet_cola = true,
			j_popcorn = true,
			j_ramen = true,
			j_selzer = true,
		},
	}
end

SMODS.ObjectType {
	key = "zero_Glitch",
	default = "j_misprint",
	cards = {
		j_misprint = true,
	},
}

SMODS.ObjectType {
	key = "zero_VocalSynth",
	default = "j_zero_miriam",
	cards = {},
}

function zero_is_vocal_synth(center)
	return center and ((center.pools and center.pools.zero_VocalSynth) or SMODS.ObjectTypes.zero_VocalSynth.cards[center.key]) and true or false
end

function zero_is_glitch(center)
	return center and ((center.pools and center.pools.zero_Glitch) or SMODS.ObjectTypes.zero_Glitch.cards[center.key]) and true or false
end

SMODS.ObjectType {
	key = "zero_FCG",
	default = "j_zero_e_supercharge",
	cards = {},
}

function zero_is_fcg(center)
	return center and ((center.pools and center.pools.zero_FCG) or SMODS.ObjectTypes.zero_FCG.cards[center.key]) and true or false
end

SMODS.ObjectType {
	key = "zero_Cat",
	default = "j_lucky_cat",
	cards = {
		j_lucky_cat = true,
	},
}

function zero_is_cat(center)
	return center and ((center.pools and center.pools.zero_Cat) or SMODS.ObjectTypes.zero_Cat.cards[center.key]) and true or false
end

SMODS.Atlas {
  key = "zero_patrons",
  px = 71,
  py = 95,
  path = "zero_patrons.png"
}

SMODS.Joker {
  key = "mad",
  name = "Mutual Assured Destruction",
  config = {
  },
  pos = {x = 0, y = 0},
  atlas = "zero_jokers",
  rarity = 2,
  cost = 6,
  unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'round_win' and G.GAME.blind.boss and G.GAME.current_round.hands_left <= 0
	end,
  blueprint_compat = true,
  eternal_compat = true,
  perishable_compat = true,
  demicoloncompat = true,
  loc_vars = function(self, info_queue, center)
  end,
  calculate = function(self, card, context)
    if context.end_of_round and context.cardarea == G.jokers then
      if G.GAME.current_round.hands_left == 0 and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
        G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
        G.E_MANAGER:add_event(Event({
          trigger = 'before',
          delay = 0.0,
          func = (function()
              local card = create_card('Prestige',G.consumeables, nil, nil, nil, nil, nil, 'mad')
              card:add_to_deck()
              G.consumeables:emplace(card)
              G.GAME.consumeable_buffer = 0
            return true
          end)}))
        return {
          message = localize('k_plus_prestige'),
          colour = G.C.SECONDARY_SET.Spectral,
          card = card
        }
      end
    end
    if context.forcetrigger then
      if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
        G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
        G.E_MANAGER:add_event(Event({
          trigger = 'before',
          delay = 0.0,
          func = (function()
              local card = create_card('Prestige',G.consumeables, nil, nil, nil, nil, nil, 'mad')
              card:add_to_deck()
              G.consumeables:emplace(card)
              G.GAME.consumeable_buffer = 0
            return true
          end)}))
        return {
          message = localize('k_plus_prestige'),
          colour = G.C.SECONDARY_SET.Spectral,
          card = card
        }
      end
    end
  end
}

SMODS.Joker {
  key = "paraquiet",
  name = "Paraquiet",
  config = {
    extra = {
      odds = 2,
      my_mult = 0,
      mult_per = 1,
    }
  },
  pos = {x = 2, y = 0},
  atlas = "zero_jokers",
  rarity = 2,
  cost = 6,
  unlocked = true,
  blueprint_compat = true,
  eternal_compat = true,
  perishable_compat = true,
  demicoloncompat = true,
  loc_vars = function(self, info_queue, center)
    local new_numerator, new_denominator = SMODS.get_probability_vars(center, 1, center.ability.extra.odds, 'paraquiet')
    return {vars = {
      new_numerator, new_denominator,
      center.ability.extra.mult_per,
      center.ability.extra.my_mult,
    }}
  end,
  calculate = function(self, card, context)
    if context.before and context.cardarea == G.jokers then
      local returns = {}
      for _, other_card in ipairs(context.full_hand) do
        if other_card.base.id ~= 2 and SMODS.pseudorandom_probability(card, 'paraquiet_poison', 1, card.ability.extra.odds, 'paraquiet') then
          card.ability.extra.my_mult = card.ability.extra.my_mult + card.ability.extra.mult_per
          returns[#returns + 1] = {
            message = localize("k_poisoned_ex"),
            colour = G.C.PURPLE,
            func = function()
              other_card:juice_up(0.5, 0.5)
              assert(SMODS.modify_rank(other_card, -1))
            end
          }
        end
      end
      return SMODS.merge_effects(returns)
    end
    if context.forcetrigger or context.joker_main then
      if card.ability.extra.my_mult ~= 0 then
        return {
          mult = card.ability.extra.my_mult
        }
      end
    end
  end,
  pronouns = "it_its"
}

SMODS.Joker {
  key = "e_supercharge",
  name = "Energy Supercharge",
  config = {
    extra = {
      active = true,
    }
  },
  pos = {x = 4, y = 0},
  atlas = "zero_jokers",
  rarity = 2,
  cost = 6,
  pools = { zero_FCG = true },
  unlocked = true,
  blueprint_compat = false,
  eternal_compat = true,
  perishable_compat = true,
  demicoloncompat = false,
  zero_usable = true,
  -- keep_on_use = true,
  can_use = function(self, card)
    return G.STATE == G.STATES.SELECTING_HAND and card.ability.extra.active
  end,
  loc_vars = function(self, info_queue, center)
  end,
  calculate = function(self, card, context)
    if context.end_of_round and not card.ability.extra.active then
      card.ability.extra.active = true
      return {
        message = localize("k_charged_ex")
      }
    end
  end,
  use = function(self, card, area, copier)
    card.ability.extra.active = false

    local target_area = G.hand
    local suits = {"S", "H", "C", "D"}

    for _, _suit in ipairs(suits) do
      G.E_MANAGER:add_event(Event({
        trigger = 'before',
        delay = 0.4,
        func = function() 
          play_sound('tarot1')
          card:juice_up(0.3, 0.5)
          local cards = {}
          cards[1] = true
          local _rank = nil
          _rank = pseudorandom_element({'A', '2', '3', '4', '5', '6', '7', '8', '9', 'T', 'J', 'Q', 'K'}, pseudoseed('energysupercharge'))
          local cen_pool = {}
          for k, v in pairs(G.P_CENTER_POOLS["Enhanced"]) do
            if v.key ~= 'm_stone' and not v.overrides_base_rank then 
              cen_pool[#cen_pool+1] = v
            end
          end
          local card = create_playing_card({front = G.P_CARDS[_suit..'_'.._rank], center = pseudorandom_element(cen_pool, pseudoseed('energysupercharge'))}, target_area, nil, i ~= 1, {G.C.PURPLE})
          card.ability.zero_temporary = true
          playing_card_joker_effects(cards)
          return true end }))
    end
    delay(0.5)
    draw_card(G.play, G.jokers, nil, 'up', nil, card)
  end,
}

SMODS.Joker {
  key = "awesome_face",
  name = "Awesome Face",
  config = {
    extra = {
      active = true,
    }
  },
  pos = {x = 6, y = 0},
  atlas = "zero_jokers",
  rarity = 1,
  cost = 1,
  pools = { zero_FCG = true },
  unlocked = true,
  blueprint_compat = false,
  eternal_compat = false,
  perishable_compat = true,
  demicoloncompat = false,
  zero_usable = true,
  zero_no_recharge = true,
  -- keep_on_use = true,
  can_use = function(self, card)
    return card.ability.extra.active
  end,
  loc_vars = function(self, info_queue, center)
  end,
  calculate = function(self, card, context)
  end,
  use = function(self, card, area, copier)
    card.ability.extra.active = false
    for i = 1,8 do
      G.E_MANAGER:add_event(Event({
        trigger = 'before',
        delay = 0.8 / (i + 3),
        func = function() 
          play_sound('chips1', 0.8 + i * 0.1)
          card:juice_up(0.3, 0.5)

          G.GAME.chips = G.GAME.chips + G.GAME.blind.chips / 10
          return true end }))
    end

    G.E_MANAGER:add_event(Event({
      trigger = 'after',
      delay = 0.7,
      func = function() 
        card:start_dissolve()
        return true end }))

    -- snippet taken from Magic the Jokering
    if not next(SMODS.find_mod("NotJustYet")) then
      G.E_MANAGER:add_event(Event({
      func = (function(t)
        if G.GAME.chips >= G.GAME.blind.chips then 
        G.E_MANAGER:add_event(
          Event({
            trigger = "immediate",
            func = function()
              if G.STATE ~= G.STATES.SELECTING_HAND then
                return false
              end
              G.STATE = G.STATES.HAND_PLAYED
              G.STATE_COMPLETE = true
              end_round()
              return true
            end,
          }),
          "other"
        )
      end
      return true end)
      }))
    end
  end,
}

-- overlay listing the jokers a copy of Perma-Monster has absorbed
local PM_PER_ROW = 5

function zero_display_copy(src, area)
  local c = Card(area.T.x, area.T.y, G.CARD_W, G.CARD_H, G.P_CARDS.empty, G.P_CENTERS.c_base, { bypass_discovery_center = true, bypass_discovery_ui = true, bypass_lock = true })
  copy_card(src, c)
  c.states.drag.can = false
  return c
end

G.FUNCS.zero_perma_monster_view = function(e)
  local monster = e.config.ref_table
  local copies = monster.ability.immutable.copied_jokers
  G.zero_pm_areas = {}
  local rows = {}
  if #copies == 0 then
    rows[1] = { n = G.UIT.R, config = { align = "cm", padding = 0.3 }, nodes = {
      { n = G.UIT.T, config = { text = localize("k_zero_absorbed_empty"), scale = 0.5, colour = G.C.UI.TEXT_LIGHT } }
    } }
  else
    for start = 1, #copies, PM_PER_ROW do
      local count = math.min(PM_PER_ROW, #copies - start + 1)
      local area = CardArea(0, 0, G.CARD_W * 0.95 * PM_PER_ROW, G.CARD_H * 0.95,
        { card_limit = count, type = "title", highlight_limit = 0 })
      G.zero_pm_areas[#G.zero_pm_areas + 1] = area
      for i = start, start + count - 1 do
        area:emplace(zero_display_copy(copies[i], area))
      end
      rows[#rows + 1] = { n = G.UIT.R, config = { align = "cm", padding = 0.05 }, nodes = {
        { n = G.UIT.O, config = { object = area } }
      } }
    end
  end

  G.SETTINGS.paused = true
  G.FUNCS.overlay_menu({
    definition = create_UIBox_generic_options({ contents = {
      { n = G.UIT.R, config = { align = "cm", padding = 0.1 }, nodes = {
        { n = G.UIT.T, config = { text = localize({ type = "variable", key = "zero_absorbed_title", vars = { #copies } }), scale = 0.6, colour = G.C.UI.TEXT_LIGHT, shadow = true } }
      } },
      { n = G.UIT.R, config = { align = "cm", padding = 0.15, r = 0.1, colour = G.C.BLACK, emboss = 0.05 }, nodes = rows },
    } })
  })
end

local pm_exit_overlay = G.FUNCS.exit_overlay_menu
G.FUNCS.exit_overlay_menu = function(...)
  if G.zero_pm_areas then
    for _, area in ipairs(G.zero_pm_areas) do
      area:remove()
    end
    G.zero_pm_areas = nil
  end
  return pm_exit_overlay(...)
end

local function zero_perma_monster_can_consume(target, card)
  return target and target ~= card and not target.getting_sliced
    and target.config.center.key ~= "j_zero_perma_monster"
    and target.config.center.blueprint_compat
    and not SMODS.is_eternal(target, card)
end

SMODS.Joker {
  key = "perma_monster",
  name = "Perma Monster",
  config = {
    extra = {
      active = true,
    },
    immutable = {
      copied_jokers = {}
    }
  },
  pos = {x = 3, y = 0},
  atlas = "zero_jokers",
  rarity = 3,
  cost = 10,
  pools = { zero_FCG = true },
  unlocked = true,
  blueprint_compat = false,
  eternal_compat = true,
  perishable_compat = false,
  demicoloncompat = false,
  zero_usable = true,
  zero_stay_in_area = true,
  -- keep_on_use = true,
  can_use = function(self, card)
    return G.STATE == G.STATES.SELECTING_HAND and card.ability.extra.active
      and zero_perma_monster_can_consume(G.jokers.cards[1], card)
  end,
  loc_vars = function(self, info_queue, center)
    local main_end
    if center.area and center.area == G.jokers then
      local compatible = zero_perma_monster_can_consume(G.jokers.cards[1], center)
      main_end = {
        {
          n = G.UIT.C,
          config = { align = "bm", minh = 0.4 },
          nodes = {
            {
              n = G.UIT.C,
              config = { ref_table = center, align = "m", colour = compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8) or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8), r = 0.05, padding = 0.06 },
              nodes = {
                { n = G.UIT.T, config = { text = ' ' .. localize('k_' .. (compatible and 'compatible' or 'incompatible')) .. ' ', colour = G.C.UI.TEXT_LIGHT, scale = 0.32 * 0.8 } },
              }
            }
          }
        }
      }
    end
    return { vars = { #center.ability.immutable.copied_jokers }, main_end = main_end }
  end,
  calculate = function(self, card, context)
    local returns = {}

    if not context.no_blueprint then

      for _, copied in ipairs(card.ability.immutable.copied_jokers) do

        -- based on code from Maximus (bootlegger)
        context.blueprint = (context.blueprint and (context.blueprint + 1)) or 1
        context.blueprint_card = context.blueprint_card or card
        local ret = copied:calculate_joker(context)
        context.blueprint = nil
        local eff_card = context.blueprint_card or card
        context.blueprint_card = nil
        if ret then
          ret.card = eff_card
          ret.colour = G.C.YELLOW
          returns[#returns + 1] = ret
        end
      end

    end
    
    if context.end_of_round and not context.individual and not context.repetition and not context.blueprint and G.GAME.blind.boss then
      card.ability.extra.active = true
    end

    return SMODS.merge_effects(returns)
  end,
  use = function(self, card, area, copier)
    local my_pos = 0
    -- print("asdf", my_pos)
    if not card.getting_sliced and zero_perma_monster_can_consume(G.jokers.cards[my_pos+1], card) then

      local sliced_card = G.jokers.cards[my_pos+1]
      -- print(sliced_card)
      sliced_card.getting_sliced = true
      G.GAME.joker_buffer = G.GAME.joker_buffer - 1
      G.E_MANAGER:add_event(Event({func = function()
        G.GAME.joker_buffer = 0

        local copied_card = copy_card(sliced_card)
        copied_card.T.x = -1000
        copied_card.T.y = -1000
        copied_card.VT.x = -1000
        copied_card.VT.y = -1000

        card.ability.immutable.copied_jokers[#card.ability.immutable.copied_jokers + 1] = copied_card
        
        card:juice_up(0.8, 0.8)
        sliced_card:start_dissolve({HEX("57ecab")}, nil, 1.6)
        play_sound('slice1', 0.96+math.random()*0.08)
      return true end }))
      
      card.ability.extra.active = false
    end
    -- delay(0.5)
    -- print("wow")
    draw_card(G.play, G.jokers, nil, 'up', nil, card)
  end,
}

SMODS.Joker {
  key = "elite_inferno",
  name = "Elite Inferno",
  config = {
    extra = {
      active = true,
      triggering = false,
      times_mult = 7,
    },
  },
  pos = {x = 5, y = 0},
  atlas = "zero_jokers",
  rarity = 3,
  cost = 9,
  pools = { zero_FCG = true },
  unlocked = false,
	unlock_condition = { type = 'chip_score', chips = 1000000 },
  blueprint_compat = true,
  eternal_compat = true,
  perishable_compat = true,
  demicoloncompat = true,
  zero_usable = true,
  -- keep_on_use = true,
  can_use = function(self, card)
    return G.STATE == G.STATES.SELECTING_HAND and card.ability.extra.active
  end,
  loc_vars = function(self, info_queue, center)
    return { vars = { 
      center.ability.extra.triggering and "active" or "inactive",
      center.ability.extra.times_mult
    } }
  end,
  calculate = function(self, card, context)
    if context.joker_main and card.ability.extra.triggering then
      return {
        x_mult = card.ability.extra.times_mult
      }
    end
    
    if context.end_of_round and not context.individual and not context.repetition and not context.blueprint and G.GAME.blind.boss then
      card.ability.extra.active = true
    end
    if context.end_of_round and not context.individual and not context.repetition and not context.blueprint then
      card.ability.extra.triggering = false
    end
  end,
  use = function(self, card, area, copier)
    card.ability.extra.active = false
    card.ability.extra.triggering = true
    delay(0.5)
    -- print("wow")
    draw_card(G.play, G.jokers, nil, 'up', nil, card)
  end,
}

SMODS.Joker {
  key = "defense_removal",
  name = "Defense Removal",
  config = {
    extra = {
      active = true,
    }
  },
  pos = {x = 8, y = 0},
  atlas = "zero_jokers",
  rarity = 2,
  cost = 8,
  pools = { zero_FCG = true },
  unlocked = true,
  blueprint_compat = false,
  eternal_compat = true,
  perishable_compat = true,
  demicoloncompat = false,
  zero_usable = true,
  -- keep_on_use = true,
  can_use = function(self, card)
    return card.ability.extra.active
  end,
  loc_vars = function(self, info_queue, center)
  end,
  calculate = function(self, card, context)
    if context.end_of_round and not card.ability.extra.active and G.GAME.blind.boss then
      card.ability.extra.active = true
      return {
        message = localize("k_charged_ex")
      }
    end
  end,
  use = function(self, card, area, copier)
    card.ability.extra.active = false
    G.E_MANAGER:add_event(Event({
      trigger = 'before',
      delay = 0.8,
      func = function() 
        card:juice_up(0.3, 0.5)

        G.GAME.blind.chips = math.floor(G.GAME.blind.chips / 4)
        G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
        return true end }))

    -- snippet taken from Magic the Jokering
    if not next(SMODS.find_mod("NotJustYet")) then
      G.E_MANAGER:add_event(Event({
      func = (function(t)
        if G.GAME.chips >= G.GAME.blind.chips then 
        G.E_MANAGER:add_event(
          Event({
            trigger = "immediate",
            func = function()
              if G.STATE ~= G.STATES.SELECTING_HAND then
                return false
              end
              G.STATE = G.STATES.HAND_PLAYED
              G.STATE_COMPLETE = true
              end_round()
              return true
            end,
          }),
          "other"
        )
      end
      return true end)
      }))
    end
    delay(0.5)
    -- print("wow")
    draw_card(G.play, G.jokers, nil, 'up', nil, card)
  end,
}

local function zero_dream_book_reset(card)
  if not card.ability.extra.selected then return end
  card.ability.extra.selected = false
  SMODS.change_play_limit(-1)
  SMODS.change_discard_limit(-1)
end

SMODS.Joker {
  key = "dream_book",
  name = "Dream Book",
  config = {
    extra = {
      active = true,
      selected = false,
    }
  },
  pos = {x = 7, y = 0},
  atlas = "zero_jokers",
  rarity = 2,
  cost = 8,
  pools = { zero_FCG = true },
  unlocked = true,
  blueprint_compat = false,
  eternal_compat = true,
  perishable_compat = true,
  demicoloncompat = false,
  zero_usable = true,
  -- keep_on_use = true,
  can_use = function(self, card)
    return G.STATE == G.STATES.SELECTING_HAND and card.ability.extra.active
  end,
  loc_vars = function(self, info_queue, center)
  end,
  calculate = function(self, card, context)
    if context.end_of_round and context.main_eval then
      zero_dream_book_reset(card)
      if not card.ability.extra.active and G.GAME.blind.boss then
        card.ability.extra.active = true
        return {
          message = localize("k_charged_ex")
        }
      end
    end
  end,
  add_to_deck = function(self, card, from_debuff)
    card.ability.extra.selected = false
  end,
  remove_from_deck = function(self, card, from_debuff)
    zero_dream_book_reset(card)
  end,
  use = function(self, card, area, copier)
    card.ability.extra.active = false
    card.ability.extra.selected = true
    SMODS.change_play_limit(1)
    SMODS.change_discard_limit(1)

    local draw_count = #G.hand.cards
    
    SMODS.draw_cards(draw_count)

    delay(0.5)
    -- print("wow")
    draw_card(G.play, G.jokers, nil, 'up', nil, card)
  end,
}

SMODS.Joker {
	key = "cock_king",
	name = "Cockatrice King",
	config = {
		extra = {
		active = true,
		changed = false,
		h_size = 3,
		mult = 4
		}
	},
	pos = {x = 1, y = 1},
	atlas = "zero_jokers",
	rarity = 2,
	cost = 6,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	can_use = function(self, card)
		return G.STATE == G.STATES.SELECTING_HAND and card.ability.extra.active
	end,
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.mult, card.ability.extra.h_size } }
    end,
	calculate = function(self, card, context)
		if context.end_of_round then
			if card.ability.extra.changed and not context.blueprint then
				card.ability.extra.changed = false
				G.hand:change_size(-card.ability.extra.h_size)
			end
			if not context.individual and not context.repetition and not context.blueprint and G.GAME.blind.boss then
				card.ability.extra.active = true
				return {
					message = localize("k_charged_ex")
				}
			end
		elseif context.individual and context.cardarea == G.hand then
            return {
                mult = card.ability.extra.mult
            }
        end
	end,
	use = function(self, card, area, copier)
		G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function()
                play_sound('tarot1')
                card:juice_up(0.3, 0.5)
                return true
            end
        }))
		card.ability.extra.active = false
		card.ability.extra.changed = true
		G.hand:change_size(card.ability.extra.h_size)
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
	end,
	add_to_deck = function(self, card, from_debuff)
		card.ability.extra.changed = false
	end,
	remove_from_deck = function(self, card, from_debuff)
		if card.ability.extra.changed then
			card.ability.extra.changed = false
			G.hand:change_size(-card.ability.extra.h_size)
		end
	end
}

SMODS.Joker {
	key = "poison_heal",
	name = "Poison Heal",
	config = {
		extra = {
		active = true,
		xchips = 1,
		xchips_mod = 3
		},
	},
	pos = {x = 2, y = 1},
	atlas = "zero_jokers",
	rarity = 2,
	cost = 4,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = true,
	zero_usable = true,
	can_use = function(self, card)
		return G.STATE == G.STATES.SELECTING_HAND and card.ability.extra.active and G.GAME.current_round.hands_left > 1
	end,
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.xchips_mod, card.ability.extra.xchips } }
	end,
	calculate = function(self, card, context)
		if context.joker_main then
		return {
			xchips = card.ability.extra.xchips
		}
		end
		if context.end_of_round and not context.individual and not context.repetition and not context.blueprint then
			card.ability.extra.active = true
		end
	end,
	use = function(self, card, area, copier)
		G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function()
                play_sound('tarot1')
                card:juice_up(0.3, 0.5)
                return true
            end
        }))
		card.ability.extra.active = false
		G.GAME.round_resets.hands = G.GAME.round_resets.hands - 1
		ease_hands_played(-1)
		card.ability.extra.xchips = card.ability.extra.xchips + card.ability.extra.xchips_mod
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
	end,
}

SMODS.Joker {
	key = "stat_wipeout",
	name = "Stat Wipeout",
	config = { extra = {disables = 0, to_clear = 3 } },
	pos = {x = 4, y = 1},
	atlas = "zero_jokers",
	rarity = 2,
	cost = 7,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	can_use = function(self, card)
		if G.hand and G.hand.highlighted and #G.hand.highlighted == math.floor(card.ability.extra.to_clear) then
			for k, v in pairs(G.hand.highlighted) do
				if v.ability.set ~= "Enhanced" then
					return false
				end
			end
			return true
		end
	end,
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.disables, card.ability.extra.disables == 1 and "" or "s", card.ability.extra.to_clear} }
	end,
	calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint and context.blind.boss and card.ability.extra.disables > 0 then
            card.ability.extra.disables = card.ability.extra.disables - 1
			G.E_MANAGER:add_event(Event({
                func = function()
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            G.GAME.blind:disable()
                            play_sound('timpani')
                            delay(0.4)
                            return true
                        end
                    }))
                    SMODS.calculate_effect({ message = localize('ph_boss_disabled') }, card)
                    return true
                end
            }))
            return nil, true
        end
    end,
	use = function(self, card, area, copier)
		G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.4, func = function()
            play_sound('tarot1')
            card:juice_up(0.3, 0.5)
            return true end }))
        for i=1, #G.hand.highlighted do
            local percent = 1.15 - (i-0.999)/(#G.hand.highlighted-0.998)*0.3
            G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.15,func = function() G.hand.highlighted[i]:flip();play_sound('card1', percent);G.hand.highlighted[i]:juice_up(0.3, 0.3);return true end }))
        end
        delay(0.2)
        for i=1, #G.hand.highlighted do
            G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.1,func = function() G.hand.highlighted[i]:set_ability('c_base');return true end }))
        end    
        for i=1, #G.hand.highlighted do
            local percent = 0.85 + (i-0.999)/(#G.hand.highlighted-0.998)*0.3
            G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.15,func = function() G.hand.highlighted[i]:flip();play_sound('tarot2', percent, 0.6);G.hand.highlighted[i]:juice_up(0.3, 0.3);return true end }))
        end
        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.2,func = function() G.hand:unhighlight_all(); return true end }))
		card.ability.extra.disables = card.ability.extra.disables + 1
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
	end,
}

SMODS.Joker {
	key = "holy_symbol",
	name = "Holy Symbol",
	config = {
		extra = { active = false, xchips = 1.5, rounds = 3 }
	},
	pos = {x = 3, y = 1},
	atlas = "zero_jokers",
	rarity = 1,
	cost = 5,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_recharge = function(self, card)
		if not card.ability.extra.active then return false end
		card.ability.extra.rounds = card.ability.extra.rounds + 1
		return true
	end,
	can_use = function(self, card)
		return not card.ability.extra.active
	end,
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.xchips, card.ability.extra.rounds, card.ability.extra.active and "A" or "Not a" } }
    end,
	calculate = function(self, card, context)
        if context.other_joker and card.ability.extra.active then
            return {
                xchips = card.ability.extra.xchips
            }
        end
		if context.end_of_round and not context.individual and not context.repetition and card.ability.extra.active and not context.blueprint then
			card.ability.extra.rounds = card.ability.extra.rounds - 1
			if card.ability.extra.rounds == 1 then
                local eval = function(card) return not card.REMOVED and card.ability.extra.rounds <= 1 end
                juice_card_until(card, eval, true)
            end
			if card.ability.extra.rounds == 0 then
				SMODS.destroy_cards(card, nil, nil, true)
				return {
					message = localize('k_consumed_ex')
				}
			else
				return {
					message = card.ability.extra.rounds .. "!"
				}
			end
		end
	end,
	use = function(self, card, area, copier)
		G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function()
                play_sound('tarot1')
                card:juice_up(0.3, 0.5)
                return true
            end
        }))
		card.ability.extra.active = true
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
	end
}

SMODS.Joker {
	key = "rainbow_generator",
	name = "Rainbow Generator",
	pos = { x = 9, y = 2 },
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 6,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = false,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_no_recharge = true,
	can_use = function(self, card)
		return G.hand and G.hand.cards and #G.hand.cards > 0
	end,
	use = function(self, card, area, copier)
		G.E_MANAGER:add_event(Event({
			trigger = 'after',
			delay = 0.4,
			func = function()
				play_sound('tarot1')
				card:juice_up(0.3, 0.5)
				SMODS.add_card({ set = 'Joker', key_append = 'rainbow_generator' })
				SMODS.add_card({ set = 'Consumeables', key_append = 'rainbow_generator' })
				local cards = {}
				for _, suit in ipairs(SMODS.Suit.obj_buffer) do
					cards[#cards + 1] = SMODS.add_card({ set = 'Base', suit = suit, area = G.hand, key_append = 'rainbow_generator' })
				end
				playing_card_joker_effects(cards)
				return true
			end
		}))
		delay(0.5)
		SMODS.destroy_cards(card, nil, nil, true)
	end
}

SMODS.Joker {
	key = "target_change",
	name = "Target Change",
	config = { extra = { used = false } },
	pos = { x = 1, y = 3 },
	atlas = "zero_jokers_2",
	rarity = 3,
	cost = 8,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_use_in_place = true,
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.used and "Ina" or "A" } }
	end,
	zero_recharge = function(self, card)
		if not card.ability.extra.used then return false end
		card.ability.extra.used = false
		return true
	end,
	can_use = function(self, card)
		return not card.ability.extra.used and G.STATE == G.STATES.BLIND_SELECT and G.blind_select_opts and G.blind_select_opts.boss and not G.CONTROLLER.locks.boss_reroll
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and card.ability.extra.used then
			card.ability.extra.used = false
			return {
				message = localize('k_reset')
			}
		end
	end,
	use = function(self, card, area, copier)
		card.ability.extra.used = true
		card:juice_up(0.3, 0.5)
		local rerolled = G.GAME.round_resets.boss_rerolled
		G.from_boss_tag = true
		G.FUNCS.reroll_boss()
		G.GAME.round_resets.boss_rerolled = rerolled
	end
}

local function zero_final_strikes_target(card)
	if not G.jokers then return end
	for i = #G.jokers.cards, 1, -1 do
		if G.jokers.cards[i] ~= card then return G.jokers.cards[i] end
	end
end

SMODS.Joker {
	key = "final_strikes",
	name = "Final Strikes",
	config = { extra = { used = false } },
	pos = { x = 2, y = 3 },
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 6,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_use_in_place = true,
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = { key = 'zero_gambit', set = 'Other', vars = { 2, 1, 6 } }
		return { vars = { card.ability.extra.used and "Ina" or "A" } }
	end,
	zero_recharge = function(self, card)
		if not card.ability.extra.used then return false end
		card.ability.extra.used = false
		return true
	end,
	can_use = function(self, card)
		return not card.ability.extra.used and zero_final_strikes_target(card) ~= nil
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and card.ability.extra.used then
			card.ability.extra.used = false
			return {
				message = localize('k_reset')
			}
		end
	end,
	use = function(self, card, area, copier)
		local target = zero_final_strikes_target(card)
		card.ability.extra.used = true
		target.ability.zero_gambit_stacks = (target.ability.zero_gambit_stacks or 0) + 1
		target:add_sticker('zero_gambit', true)
		card:juice_up(0.3, 0.5)
		SMODS.calculate_effect({ message = localize('k_zero_struck'), colour = G.C.RED }, target)
	end
}

SMODS.Atlas {
	key = "zero_gambit",
	px = 71,
	py = 95,
	path = "zero_gambit.png"
}

SMODS.Sticker {
	key = "gambit",
	badge_colour = HEX("4FAE78"),
	atlas = "zero_gambit",
	pos = { x = 0, y = 0 },
	sets = { Joker = true },
	rate = 0,
	should_apply = false,
	no_collection = true,
	draw = function(self, card, layer)
		local sprite = G.shared_stickers[self.key]
		sprite:set_sprite_pos({ x = math.min(card.ability.zero_gambit_stacks or 1, 6) - 1, y = 0 })
		sprite.role.draw_major = card
		sprite:draw_shader('dissolve', nil, nil, nil, card.children.center)
		sprite:draw_shader('voucher', nil, card.ARGS.send_to_shader, nil, card.children.center)
	end,
	apply = function(self, card, val)
		card.ability[self.key] = val
		if not val then return end
		card:remove_sticker('eternal')
		if card.ability.perishable then
			card:remove_sticker('perishable')
			if card.debuff then SMODS.recalc_debuff(card) end
		end
	end,
	loc_vars = function(self, info_queue, card)
		local stacks = card.ability.zero_gambit_stacks or 1
		local numerator, denominator = SMODS.get_probability_vars(card, stacks, 6, 'zero_gambit')
		return { vars = { 1 + stacks, numerator, denominator } }
	end,
	calculate = function(self, card, context)
		local stacks = card.ability.zero_gambit_stacks or 1
		if context.joker_main then
			return { xmult = 1 + stacks }
		end
		if context.end_of_round and context.main_eval and context.game_over == false and not context.blueprint then
			if SMODS.pseudorandom_probability(card, 'zero_gambit', stacks, 6, 'zero_gambit') then
				SMODS.destroy_cards(card, true)
				return { message = localize('k_zero_finished'), colour = G.C.RED }
			end
			return { message = localize('k_safe_ex') }
		end
	end
}

local function zero_hide_target(card)
	if not (G.jokers and card.area == G.jokers) then return end
	for i, joker in ipairs(G.jokers.cards) do
		if joker == card then
			local target = G.jokers.cards[i - 1]
			if target and not target.getting_sliced then return target end
			return
		end
	end
end

SMODS.Joker {
	key = "hide",
	name = "Hide",
	config = { extra = { used = false } },
	pos = { x = 3, y = 3 },
	atlas = "zero_jokers_2",
	rarity = 1,
	cost = 4,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_use_in_place = true,
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.used and "Ina" or "A" } }
	end,
	zero_recharge = function(self, card)
		if not card.ability.extra.used then return false end
		card.ability.extra.used = false
		return true
	end,
	can_use = function(self, card)
		return not card.ability.extra.used and zero_hide_target(card) ~= nil
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and card.ability.extra.used then
			card.ability.extra.used = false
			return {
				message = localize('k_reset')
			}
		end
	end,
	use = function(self, card, area, copier)
		local target = zero_hide_target(card)
		card.ability.extra.used = true
		local saved = target:save()
		saved.added_to_deck = nil
		G.GAME.zero_hidden_jokers = G.GAME.zero_hidden_jokers or {}
		table.insert(G.GAME.zero_hidden_jokers, saved)
		target.getting_sliced = true
		card:juice_up(0.3, 0.5)
		SMODS.calculate_effect({ message = localize('k_zero_hidden'), colour = G.C.SECONDARY_SET.Spectral }, target)
		G.E_MANAGER:add_event(Event({
			func = function()
				target:start_dissolve({ G.C.SECONDARY_SET.Spectral })
				return true
			end
		}))
	end
}

local function zero_weaken_blind_chips(factor)
	G.GAME.blind.chips = math.max(1, math.floor(G.GAME.blind.chips * factor))
	G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
	G.FUNCS.blind_chip_UI_scale(G.hand_text_area.blind_chips)
	G.HUD_blind:recalculate()
	G.hand_text_area.blind_chips:juice_up()
end

SMODS.Joker {
	key = "weaken",
	name = "Weaken",
	config = { extra = { cooldown = 2, rounds_left = 0, current = 0.8, showdown = 0.9 } },
	pos = { x = 4, y = 3 },
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 6,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_use_in_place = true,
	loc_vars = function(self, info_queue, card)
		local extra = card.ability.extra
		local stacks = G.GAME and G.GAME.zero_weaken_showdown or 0
		return { vars = {
			extra.cooldown,
			extra.rounds_left > 0 and ("Ready in " .. extra.rounds_left .. " round" .. (extra.rounds_left == 1 and "" or "s")) or "Ready!",
			math.floor((1 - extra.showdown ^ stacks) * 100 + 0.5)
		} }
	end,
	zero_recharge = function(self, card)
		if card.ability.extra.rounds_left <= 0 then return false end
		card.ability.extra.rounds_left = 0
		return true
	end,
	can_use = function(self, card)
		return card.ability.extra.rounds_left <= 0 and G.STATE == G.STATES.SELECTING_HAND and G.GAME.blind and G.GAME.blind.in_blind
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and card.ability.extra.rounds_left > 0 then
			card.ability.extra.rounds_left = card.ability.extra.rounds_left - 1
			if card.ability.extra.rounds_left <= 0 then
				return {
					message = localize('k_reset')
				}
			end
		end
	end,
	use = function(self, card, area, copier)
		local extra = card.ability.extra
		extra.rounds_left = extra.cooldown
		G.GAME.zero_weaken_showdown = (G.GAME.zero_weaken_showdown or 0) + 1
		card:juice_up(0.3, 0.5)
		G.E_MANAGER:add_event(Event({
			func = function()
				zero_weaken_blind_chips(extra.current)
				play_sound('chips2')
				return true
			end
		}))
	end
}

SMODS.Joker {
	key = "poison_arrow",
	name = "Poison Arrow",
	config = { extra = { reduction = 3, used = false, active = false } },
	pos = { x = 5, y = 3 },
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 6,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_use_in_place = true,
	loc_vars = function(self, info_queue, card)
		local extra = card.ability.extra
		return { vars = { extra.reduction, extra.active and "Poisoning!" or (extra.used and "Inactive!" or "Active!") } }
	end,
	zero_recharge = function(self, card)
		if not card.ability.extra.used then return false end
		card.ability.extra.used = false
		return true
	end,
	can_use = function(self, card)
		return not card.ability.extra.used and G.STATE == G.STATES.SELECTING_HAND and G.GAME.blind and G.GAME.blind.in_blind
	end,
	calculate = function(self, card, context)
		if context.blueprint then return end
		local extra = card.ability.extra
		if extra.active and G.GAME.blind and G.GAME.blind.in_blind then
			local count = (context.before and #context.full_hand) or (context.pre_discard and #G.hand.highlighted) or 0
			if count > 0 then
				local factor = (1 - extra.reduction / 100) ^ count
				G.E_MANAGER:add_event(Event({
					func = function()
						zero_weaken_blind_chips(factor)
						return true
					end
				}))
				return {
					message = "-" .. math.floor((1 - factor) * 100 + 0.5) .. "%",
					colour = G.C.GREEN
				}
			end
		end
		if context.end_of_round and context.main_eval and extra.active then
			extra.active = false
		end
		if context.ante_change and context.ante_change > 0 and extra.used then
			extra.used = false
			return {
				message = localize('k_reset')
			}
		end
	end,
	use = function(self, card, area, copier)
		card.ability.extra.used = true
		card.ability.extra.active = true
		card:juice_up(0.3, 0.5)
		local eval = function(c) return c.ability.extra.active and not c.REMOVED end
		juice_card_until(card, eval, true)
	end
}

SMODS.Joker {
	key = "match_delay",
	name = "Match Delay",
	config = { extra = { goal = 100000, progress = 0 } },
	pos = { x = 6, y = 3 },
	atlas = "zero_jokers_2",
	rarity = 3,
	cost = 5,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = false,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_no_recharge = true,
	loc_vars = function(self, info_queue, card)
		local extra = card.ability.extra
		return { vars = { number_format(extra.goal), number_format(extra.progress) } }
	end,
	in_pool = function(self, args)
		return not G.GAME.zero_match_delay_used
	end,
	can_use = function(self, card)
		return card.ability.extra.progress >= card.ability.extra.goal and not (G.GAME.blind and G.GAME.blind.in_blind)
	end,
	calculate = function(self, card, context)
		if context.after and not context.blueprint then
			local extra = card.ability.extra
			if extra.progress >= extra.goal then return end
			local big = to_big or function(x) return x end
			local num = to_number or function(x) return x end
			local score = big(hand_chips) * big(mult)
			if score >= big(extra.goal - extra.progress) then
				extra.progress = extra.goal
				local eval = function(c) return not c.REMOVED end
				juice_card_until(card, eval, true)
				return {
					message = localize('k_active_ex')
				}
			end
			extra.progress = extra.progress + num(score)
		end
	end,
	use = function(self, card, area, copier)
		G.GAME.zero_match_delay_used = true
		G.E_MANAGER:add_event(Event({
			trigger = 'after',
			delay = 0.4,
			func = function()
				play_sound('tarot1')
				card:juice_up(0.3, 0.5)
				return true
			end
		}))
		ease_ante(-1)
		G.GAME.round_resets.blind_ante = G.GAME.round_resets.blind_ante or G.GAME.round_resets.ante
		G.GAME.round_resets.blind_ante = G.GAME.round_resets.blind_ante - 1
		delay(0.5)
		SMODS.destroy_cards(card, nil, nil, true)
	end
}

local function zero_count_mutations(card)
	local count = 0
	if card.ability.zero_ond and card.ability.zero_ond.mutations then
		count = count + #card.ability.zero_ond.mutations
	end
	if type(card.ability.extra) == 'table' and type(card.ability.extra.mutations) == 'table' then
		count = count + #card.ability.extra.mutations
	end
	if card.edition and type(card.edition.extra) == 'table' and type(card.edition.extra.mutations) == 'table' then
		count = count + #card.edition.extra.mutations
	end
	return count
end

SMODS.Joker {
	key = "mutate", --i'm tired boss
	name = "Mutate",
	config = {
		extra = {
			cooldown = 2,
			rounds_left = 0,
			odds = {
				new_effect = 3,
				lose_effect = 3,
				change_effect = 5,
				gain_value = 12,
				lose_value = 8,
				nothing = 1,
			},
			min_new_value = 1,
			max_new_value = 10,
			min_gain_value = 1,
			max_gain_value = 15,
			min_lose_value = 1,
			max_lose_value = 10,
		}
	},
	pos = { x = 7, y = 3 },
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 6,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_use_in_place = true,
	loc_vars = function(self, info_queue, card)
		local extra = card.ability.extra
		return { vars = {
			extra.cooldown,
			extra.rounds_left > 0 and ("Ready in " .. extra.rounds_left .. " round" .. (extra.rounds_left == 1 and "" or "s")) or "Ready!"
		} }
	end,
	zero_recharge = function(self, card)
		if card.ability.extra.rounds_left <= 0 then return false end
		card.ability.extra.rounds_left = 0
		return true
	end,
	can_use = function(self, card)
		return card.ability.extra.rounds_left <= 0 and zero_final_strikes_target(card) ~= nil
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and card.ability.extra.rounds_left > 0 then
			card.ability.extra.rounds_left = card.ability.extra.rounds_left - 1
			if card.ability.extra.rounds_left <= 0 then
				return {
					message = localize('k_reset')
				}
			end
		end
	end,
	use = function(self, card, area, copier)
		local target = zero_final_strikes_target(card)
		card.ability.extra.rounds_left = card.ability.extra.cooldown
		card:juice_up(0.3, 0.5)
		local times = zero_count_mutations(target) + 1
		if not target.ability.zero_ond or #target.ability.zero_ond.mutations == 0 then
			target.ability.zero_ond = { mutations = { { effect = "mult", value = 4 } } }
		end
		local source = { mutation_effects = zero_mutation_effects() }
		SMODS.calculate_effect({ message = localize("k_mutated_ex") }, target)
		for _ = 1, times do
			SMODS.calculate_effect({ message = localize(zero_ond_mutate(source, card, target)) }, target)
		end
	end
}

SMODS.Joker {
	key = "permafreeze",
	name = "Permafreeze",
	pos = { x = 8, y = 3 },
	atlas = "zero_jokers_2",
	rarity = 3,
	cost = 8,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = false,
	perishable_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	zero_no_recharge = true,
	can_use = function(self, card)
		return not G.GAME.zero_permafreeze and G.STATE == G.STATES.SELECTING_HAND and G.GAME.blind and G.GAME.blind.in_blind
	end,
	use = function(self, card, area, copier)
		G.GAME.zero_permafreeze = true
		G.E_MANAGER:add_event(Event({
			trigger = 'after',
			delay = 0.4,
			func = function()
				play_sound('tarot1')
				card:juice_up(0.3, 0.5)
				return true
			end
		}))
		delay(0.5)
		SMODS.destroy_cards(card, nil, nil, true)
	end
}

local zero_permafreeze_ease_hands = ease_hands_played
function ease_hands_played(mod, instant)
	if G.GAME.zero_permafreeze and mod < 0 then return end
	return zero_permafreeze_ease_hands(mod, instant)
end

local zero_permafreeze_ease_discard = ease_discard
function ease_discard(mod, instant, silent)
	if G.GAME.zero_permafreeze and mod < 0 then return end
	return zero_permafreeze_ease_discard(mod, instant, silent)
end

local zero_permafreeze_end_round = end_round
function end_round()
	G.GAME.zero_permafreeze = nil
	return zero_permafreeze_end_round()
end

local zero_nameless_pool = { "mult", "chips", "xmult", "xchips" }

local function zero_nameless_upgrade(state)
	local key = pseudorandom_element(zero_nameless_pool, pseudoseed("zero_nameless_effect"))
	if pseudorandom("zero_nameless_grow") < 2 / 3 then
		key = pseudorandom_element(state.effects, pseudoseed("zero_nameless_pick")).effect
	end
	for _, entry in ipairs(state.effects) do
		if entry.effect == key then
			entry.value = entry.value + pseudorandom("zero_nameless_gain", 2, 5)
			return
		end
	end
	state.effects[#state.effects + 1] = { effect = key, value = pseudorandom("zero_nameless_new", 2, 5) }
end

local function zero_nameless_reveal(card)
	local state = G.GAME.zero_nameless
	if not state then
		state = { effects = { { effect = pseudorandom_element(zero_nameless_pool, pseudoseed("zero_nameless_first")), value = 4 } } }
		G.GAME.zero_nameless = state
	end
	card.ability.extra.seen = true
	card.ability.extra.effects = copy_table(state.effects)
	local snap = state.snapshot
	if snap then
		if snap.edition then
			card:set_edition(snap.edition, true, true)
			if snap.edition_extra and card.edition then
				card.edition.extra = copy_table(snap.edition_extra)
			end
		end
		for _, key in ipairs(snap.stickers) do
			card:add_sticker(key, true)
		end
		if snap.perish_tally and snap.perish_tally > 0 and card.ability.perishable then
			card.ability.perish_tally = snap.perish_tally
		end
		if snap.zero_ond then
			card.ability.zero_ond = copy_table(snap.zero_ond)
		end
		card:set_cost()
	end
	zero_nameless_upgrade(state)
end

SMODS.Joker {
	key = "nameless",
	config = {
		extra = {
			seen = false,
			effects = {},
		}
	},
	pos = { x = 0, y = 3 },
	atlas = "zero_jokers_2",
	rarity = 1,
	cost = 4,
	pools = { zero_FCG = true },
	unlocked = true,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = true,
	loc_vars = function(self, info_queue, card)
		local effects = card.ability.extra.effects
		if not effects or #effects == 0 then
			if card.area and not card.area.config.collection then return { vars = {} } end
			return { vars = {}, main_end = {
				{ n = G.UIT.T, config = { text = localize('k_zero_not_a_bug'), scale = 0.32 * 0.8, colour = G.C.UI.TEXT_INACTIVE } }
			} }
		end
		local rows = {}
		for _, entry in ipairs(effects) do
			localize {
				type = 'descriptions',
				key = "j_zero_alpine_lily_" .. entry.effect,
				set = 'Joker',
				nodes = rows,
				scale = 1,
				text_colour = G.C.UI.TEXT_DARK,
				vars = zero_mutation_effects()[entry.effect]:loc_vars(card, entry.value).vars
			}
		end
		local column = desc_from_rows(rows, true)
		column.config.minh = 0
		column.config.padding = 0
		column.config.r = 0
		return { vars = {}, main_end = { column } }
	end,
	calculate = function(self, card, context)
		if context.joker_main or context.forcetrigger then
			local effects = zero_mutation_effects()
			local ret, tail
			for _, entry in ipairs(card.ability.extra.effects) do
				local result = effects[entry.effect]:calculate(card, entry.value)
				if tail then tail.extra = result else ret = result end
				tail = result
			end
			return ret
		end
	end,
	remove_from_deck = function(self, card, from_debuff)
		if not G.GAME.zero_nameless or card.ability.zero_dreaming then return end
		local snap = { stickers = {} }
		if card.edition then
			snap.edition = card.edition.key
			if type(card.edition.extra) == 'table' then
				snap.edition_extra = copy_table(card.edition.extra)
			end
		end
		for key in pairs(SMODS.Stickers) do
			if card.ability[key] or (key == 'pinned' and card.pinned) then
				snap.stickers[#snap.stickers + 1] = key
			end
		end
		snap.perish_tally = card.ability.perish_tally
		if card.ability.zero_ond then
			snap.zero_ond = copy_table(card.ability.zero_ond)
		end
		G.GAME.zero_nameless.snapshot = snap
	end
}

local zero_nameless_emplace = CardArea.emplace
function CardArea:emplace(card, location, stay_flipped)
	zero_nameless_emplace(self, card, location, stay_flipped)
	if card.config and card.config.center and card.config.center.key == 'j_zero_nameless' and not card.ability.extra.seen
		and (self == G.shop_jokers or self == G.pack_cards or self == G.jokers) then
		zero_nameless_reveal(card)
	end
end

local zero_weaken_set_blind = Blind.set_blind
function Blind:set_blind(blind, reset, silent)
	zero_weaken_set_blind(self, blind, reset, silent)
	local stacks = G.GAME.zero_weaken_showdown or 0
	if not reset and stacks > 0 and self.boss and self.config.blind.boss and self.config.blind.boss.showdown
		and G.GAME.round_resets.ante % G.GAME.win_ante == 0 then
		G.GAME.zero_weaken_showdown = 0
		G.E_MANAGER:add_event(Event({
			func = function()
				zero_weaken_blind_chips(0.9 ^ stacks)
				return true
			end
		}))
	end
end

local zero_hide_ease_ante = ease_ante
function ease_ante(mod)
	local before = G.GAME.round_resets.ante
	zero_hide_ease_ante(mod)
	G.E_MANAGER:add_event(Event({
		func = function()
			if G.GAME.round_resets.ante > before and G.GAME.zero_hidden_jokers and next(G.GAME.zero_hidden_jokers) then
				for _, saved in ipairs(G.GAME.zero_hidden_jokers) do
					local joker = Card(G.jokers.T.x, G.jokers.T.y, G.CARD_W, G.CARD_H, G.P_CENTERS.j_joker, G.P_CENTERS.c_base)
					joker:load(saved)
					joker:add_to_deck()
					G.jokers:emplace(joker)
					joker:start_materialize()
				end
				G.GAME.zero_hidden_jokers = {}
			end
			return true
		end
	}))
end

SMODS.Joker {
	key = "brilliance",
	name = "Brilliance",
	config = {
		extra = {
			xmult = 1.5,
			dollars = 3,
		}
	},
	pos = {x = 9, y = 4},
	atlas = "zero_jokers",
	rarity = 2,
	cost = 6,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'modify_deck' and zero_count_enhanced('m_gold') >= 5 and zero_count_enhanced('m_steel') >= 5
	end,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue+1] = G.P_CENTERS.m_gold
		info_queue[#info_queue+1] = G.P_CENTERS.m_steel
		return { vars = {
			card.ability.extra.xmult,
			card.ability.extra.dollars
		}}
	end,
	calculate = function(self, card, context)
		if context.individual and context.cardarea == G.play and not context.end_of_round then
			local ret = {}
			local function appendextra(tbl, _ret)
				if not tbl.extra then tbl.extra = _ret else
				appendextra(tbl.extra, _ret) end
			end
			if SMODS.has_enhancement(context.other_card,"m_gold") then
				appendextra(ret, {
					xmult = card.ability.extra.xmult,
				})
			end
			if SMODS.has_enhancement(context.other_card,"m_steel") then
				appendextra(ret, {
					dollars = card.ability.extra.dollars,
				})
			end
			if ret.extra then return ret.extra end
		end
	end,
	in_pool = function(self)
		for k,v in ipairs(G.playing_cards or {}) do
			if SMODS.has_enhancement(v,"m_gold") or SMODS.has_enhancement(v,"m_steel") then
				return true
			end
		end
	end,
}

SMODS.Joker {
	key = "dragonsthorn",
	name = "Dragonsthorn",
	config = {
		extra = {
			xmult_mod = 0.05,
		}
	},
	pos = {x = 8, y = 4},
	atlas = "zero_jokers",
	rarity = 2,
	cost = 6,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'modify_deck' and zero_count_enhanced('m_zero_sunsteel') >= 5
	end,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue+1] = G.P_CENTERS.m_zero_sunsteel
		local count = 0
		if G.deck then
			for k,v in ipairs(G.playing_cards) do
				if SMODS.has_enhancement(v, "m_zero_sunsteel") then
					count = count + 1
				end
			end
		end
		return { vars = {
			card.ability.extra.xmult_mod + (G.GAME.zero_sunsteel_pow or 0),
			1 + ((card.ability.extra.xmult_mod + (G.GAME.zero_sunsteel_pow or 0)) * count)
		}}
	end,
	calculate = function(self, card, context)
		if context.individual and context.cardarea == G.play and not context.end_of_round and SMODS.has_enhancement(context.other_card, "m_zero_sunsteel") then
			local count = 0
			for k,v in ipairs(G.playing_cards) do
				if SMODS.has_enhancement(v, "m_zero_sunsteel") then
					count = count + 1
				end
			end
			if count > 1 then -- idk
				return { xmult = 1 + ((card.ability.extra.xmult_mod + (G.GAME.zero_sunsteel_pow or 0)) * count) }
			end
		end
	end,
	enhancement_gate = "m_zero_sunsteel",
	pronouns = "she_her"
}

SMODS.Joker {
  key = "dismantled_cube",
  pos = {x = 1, y = 0},
  atlas = "zero_jokers",
  rarity = 2,
  cost = 8,
  unlocked = true,
  blueprint_compat = false,
}

SMODS.Joker {
	key = "venture_card",
	name = "Venture Card",
	config = {
		extra = {
		}
	},
	pos = {x = 5, y = 4},
	atlas = "zero_jokers",
	rarity = 2,
	cost = 6,
	unlocked = true,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = true,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_zero_suit_yourself
    end,
    calculate = function(self, card, context)
        if context.setting_blind or context.forcetrigger then
            local sy_card = SMODS.create_card { set = "Base", enhancement = "m_zero_suit_yourself", area = G.discard }
            G.playing_card = (G.playing_card and G.playing_card + 1) or 1
            sy_card.playing_card = G.playing_card
            table.insert(G.playing_cards, sy_card)
			sy_card.states.visible = false

            G.E_MANAGER:add_event(Event({
                func = function()
                    G.play:emplace(sy_card)
					sy_card.states.visible = true
                    sy_card:start_materialize({ G.C.SUITS.Spades, G.C.SUITS.Hearts, G.C.SUITS.Clubs, G.C.SUITS.Diamonds })
                    return true
                end
            }))
            return {
                message = localize('k_plus_suit_yourself'),
                colour = G.C.SECONDARY_SET.Enhanced,
                func = function()
                    G.E_MANAGER:add_event(Event({
						trigger = "after",
                        func = function()
                            G.deck.config.card_limit = G.deck.config.card_limit + 1
							draw_card(G.play, G.deck, 100, 'up', nil, sy_card)
							SMODS.calculate_context({ playing_card_added = true, cards = { sy_card } })
                            return true
                        end
                    }))
                end
            }
        end
    end,
	pronouns = "any_all"
}

SMODS.Joker {
	key = "alpine_lily",
	name = "Alpine Lily",
	config = {
		extra = {
			odds = {
				new_effect = 3,
				lose_effect = 3,
				change_effect = 5,
				gain_value = 12,
				lose_value = 8,
				nothing = 1,
				plus_mutation = 2,
				minus_mutation = 1,
			},
			min_new_value = 1,
			max_new_value = 10,
			min_gain_value = 1,
			max_gain_value = 15,
			min_lose_value = 1,
			max_lose_value = 10,
			mutations_per_round = 1,
			mutations = {
				{ effect = "mult", value = 4 },
			}
		}
	},
	pos = {x = 0, y = 1},
	atlas = "zero_jokers",
	rarity = 1,
	cost = 4,
	unlocked = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = true,
	
	blueprint_compat = true,
	
	-- Alright buckle up because this is where it gets weird
	
	mutation_effects = {
		mult = {
			calculate = function(self, card, value)
				return {
					mult = value * 1
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { value * 1 } }
			end,
		},
		chips = {
			calculate = function(self, card, value)
				return {
					chips = value * 5
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { value * 5 } }
			end,
		},
		xmult = {
			calculate = function(self, card, value)
				return {
					xmult = 1 + (value * 0.025)
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { 1 + (value * 0.025) } }
			end,
		},
		xchips = {
			calculate = function(self, card, value)
				return {
					xchips = 1 + (value * 0.025)
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { 1 + (value * 0.025) } }
			end,
		},
		dollars = {
			calculate = function(self, card, value)
				return {
					dollars = math.floor(value * 0.4)
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { math.floor(value * 0.4) } }
			end,
		},
	},	
	--moved list_mutation_effects and create_mutation to funcs.lua for broader use
    loc_vars = function(self, info_queue, card)
        local main_end = {
		}
		for _, mutation in ipairs(card.ability.extra.mutations) do
			local mutation_effect = self.mutation_effects[mutation.effect]
			local vars = {}
			if type(mutation_effect.loc_vars) == "function" then
				vars = mutation_effect:loc_vars(card, mutation.value).vars
			end
			
			local desc_node = {}
			localize {type = 'descriptions',
				key = "j_zero_alpine_lily_" .. mutation.effect,
				set = 'Joker',
				nodes = desc_node,
				scale = 1,
				text_colour = G.C.UI.TEXT_DARK,
				vars = vars
			} 
			desc_node = desc_from_rows(desc_node,true)
			--desc node should contains the text nodes now
			
			desc_node.config.minh = 0
			desc_node.config.padding = 0
			desc_node.config.r = 0
			
			--print(inspect(desc_node.config))
			
			main_end[#main_end+1] = desc_node
		end
		return {vars = {
			card.ability.extra.mutations_per_round,
			card.ability.extra.mutations_per_round == 1 and "" or "s",
		}, main_end = main_end}
    end,
	
	calculate = function(self, card, context)
		local function append_extra(_ret, append)
		if _ret.extra then return append_extra(_ret.extra, append) end
		_ret.extra = append
		return _ret
		end
		
		if context.joker_main then
		local ret = {}
		for _,mutation in ipairs(card.ability.extra.mutations) do
			local mutation_effect = self.mutation_effects[mutation.effect]
			if type(mutation_effect.calculate) == "function" then
			append_extra(ret, mutation_effect:calculate(card, mutation.value))
			end
		end
		if ret.extra then return ret.extra end
		end
		
		if not context.blueprint and ((context.end_of_round and not context.game_over and context.cardarea == G.jokers) or context.forcetrigger) then
		if not card.ability.extra.mutations or #card.ability.extra.mutations == 0 then
			card.ability.extra.mutations = {{ effect = "mult", value = 4 }}
		end
		local ret = {}
		local repeats = card.ability.extra.mutations_per_round
		for iii = 1, repeats do
			local odds_list = {
			"new_effect",
			"lose_effect",
			"change_effect",
			"gain_value",
			"lose_value",
			"nothing",
			"plus_mutation",
			"minus_mutation",
			}
			local max_odds = 0
			local _lost = 1
			local _lostmut = 1
			for k,v in ipairs(odds_list) do max_odds = max_odds + card.ability.extra.odds[v] end
			local roll = pseudorandom("zero_alpine_lily_eor", 1, max_odds)
		
			local function pick_unmarked_for_removal(tag)
			local candidates = {}
			for i = 1, #card.ability.extra.mutations do
				local m = card.ability.extra.mutations[i]
				if m and not m._scheduled_for_removal then
				candidates[#candidates + 1] = m
				end
			end
			if #candidates == 0 then return nil end
			local idx = pseudorandom(tag, 1, #candidates)
			local target = candidates[idx]
			target._scheduled_for_removal = true
			return target
			end
		
			for k,v in ipairs(odds_list) do
			if roll <= card.ability.extra.odds[v] then
				if v == "new_effect" or (#card.ability.extra.mutations == _lost and v == "lose_effect") then
				if _lost > 1 then
					_lost = _lost - 1
				end
				append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
					func = function()
						zero_create_mutation(self, card)
					end,
					message = localize("k_new_effect_ex")
					},
				})
				elseif v == "lose_effect" then
				_lost = _lost + 1
				do
					local target = pick_unmarked_for_removal("zero_alpine_lily_lose_effect")
					append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
						func = function()
						if not target then return end
						for i = 1, #card.ability.extra.mutations do
							if card.ability.extra.mutations[i] == target then
							table.remove(card.ability.extra.mutations, i)
							target._scheduled_for_removal = nil
							return
							end
						end
						target._scheduled_for_removal = nil
						end,
						message = localize("k_lose_effect_ex")
					},
					})
				end
				elseif v == "change_effect" then
				do
					local count = #card.ability.extra.mutations
					local idx = 1
					if count > 0 then
					idx = pseudorandom("zero_alpine_lily_change_effect", 1, count)
					end
					local target = card.ability.extra.mutations[idx]
					local new_effect = pseudorandom_element(zero_list_mutation_effects(self), "zero_alpine_lily_change_mutation")
					append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
						func = function()
						if not target then return end
						target.effect = new_effect
						end,
						message = localize("k_change_effect_ex")
					},
					})
				end
				elseif v == "gain_value" then
				do
					local count = #card.ability.extra.mutations
					local idx = 1
					if count > 0 then
					idx = pseudorandom("zero_alpine_lily_gain_value_effect", 1, count)
					end
					local target = card.ability.extra.mutations[idx]
					local delta = pseudorandom("zero_alpine_lily_gain_value", card.ability.extra.min_gain_value, card.ability.extra.max_gain_value)
					append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
						func = function()
						if not target then return end
						target.value = target.value + delta
						end,
						message = localize("k_gain_value_ex")
					},
					})
				end
				elseif v == "lose_value" then
				do
					local count = #card.ability.extra.mutations
					local idx = 1
					if count > 0 then
					idx = pseudorandom("zero_alpine_lily_lose_value_effect", 1, count)
					end
					local target = card.ability.extra.mutations[idx]
					local delta = pseudorandom("zero_alpine_lily_lose_value", card.ability.extra.min_lose_value, card.ability.extra.max_lose_value)
					append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
						func = function()
						if not target then return end
						target.value = math.max(0, target.value - delta)
						end,
						message = localize("k_lose_value_ex")
					},
					})
				end
				elseif v == "nothing" then
				append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
					message = localize("k_nothing_ex")
					},
				})
				elseif v == "plus_mutation" or (card.ability.extra.mutations_per_round <= _lostmut and v == "minus_mutation") then
				if _lostmut > 1 then
					_lostmut = _lost - 1
				end
				append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
					func = function()
						card.ability.extra.mutations_per_round = card.ability.extra.mutations_per_round + 1
					end,
					message = localize("k_plus_mutation_ex")
					},
				})
				elseif v == "minus_mutation" then
				_lostmut = _lostmut + 1
				append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
					func = function()
						card.ability.extra.mutations_per_round = card.ability.extra.mutations_per_round - 1
					end,
					message = localize("k_minus_mutation_ex")
					},
				})
				end
		
				break
			else
				roll = roll - card.ability.extra.odds[v]
			end
			end
		end
		if ret.extra then return ret.extra end
		end
	end
}

SMODS.Joker {
    key = "despondent_joker",
	atlas = "zero_jokers",
    pos = { x = 0, y = 7 },
    rarity = 1,
    blueprint_compat = true,
    cost = 5,
	unlocked = true,
    config = { extra = { mult = 5, suit = 'zero_Brights'}, },
    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.mult, localize(card.ability.extra.suit, 'suits_singular'), colours = {G.C.SUITS[card.ability.extra.suit] } } }
    end,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and
            context.other_card:is_suit(card.ability.extra.suit) then
            return {
                mult = card.ability.extra.mult
            }
        end
    end,
	in_pool = function(self, args)
		 return zero_brights_in_deck()
	end
}

SMODS.Joker {
    key = "star_sapphire",
	atlas = "zero_jokers",
    pos = { x = 1, y = 7 },
    rarity = 2,
    blueprint_compat = true,
    cost = 7,
	unlocked = true,
    config = { extra = { money = 1, xmult = 1.5, mult = 7, chips = 50, suit = 'zero_Brights'}, },
    loc_vars = function(self, info_queue, card)
        return { vars = { localize(card.ability.extra.suit, 'suits_singular'), card.ability.extra.money, card.ability.extra.xmult, card.ability.extra.chips, card.ability.extra.mult, colours = {G.C.SUITS[card.ability.extra.suit] }, } }
    end,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and
            context.other_card:is_suit(card.ability.extra.suit) then
			local allrets = {
				dollars = card.ability.extra.money,
				xmult = card.ability.extra.xmult,
				chips = card.ability.extra.chips,
				mult = card.ability.extra.mult
			}
			local keys = {}
			for k in pairs(allrets) do
				table.insert(keys, k)
			end
			local randomret = pseudorandom_element(keys)
            return {
                [randomret] = allrets[randomret]
            }
        end
    end,
	in_pool = function(self, args)
		 return zero_brights_in_deck()
	end,
}

SMODS.Joker {
    key = "konpeito",
	atlas = "zero_jokers",
    pos = { x = 2, y = 7 },
    rarity = 2,
    blueprint_compat = false,
	eternal_compat = false,
    cost = 5,
	pools = { Food = true },
	unlocked = true,
    config = { extra = { suit = 'zero_Brights'}, },
    loc_vars = function(self, info_queue, card)
        return { vars = { localize(card.ability.extra.suit, 'suits_plural'), colours = {G.C.SUITS[card.ability.extra.suit] }, } }
    end,
    calculate = function(self, card, context)
        if context.before and #context.scoring_hand == 5 and not context.blueprint then
			for i = 1, #context.scoring_hand do
				SMODS.change_base(context.scoring_hand[i], card.ability.extra.suit, nil, true)
				G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function() context.scoring_hand[i]:flip(); play_sound('card1', 1); context.scoring_hand[i]:juice_up(0.3, 0.3) return true end }))
			end
			delay(0.2)
			for i = 1, #context.scoring_hand do
				G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function() context.scoring_hand[i]:set_sprites(context.scoring_hand[i].config.center, context.scoring_hand[i].config.card)  return true end }))
			end
			for i = 1, #context.scoring_hand do
				G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function() context.scoring_hand[i]:flip(); play_sound('card1', 1); context.scoring_hand[i]:juice_up(0.3, 0.3) return true end }))
			end
			SMODS.destroy_cards(card, nil, nil, true)
            return {
				message = localize('k_eaten_ex'),
            }
		end
    end,
}

SMODS.Joker {
    key = "mirror_shard",
	atlas = "zero_jokers",
    pos = { x = 5, y = 5 },
    rarity = 2,
    blueprint_compat = true,
    cost = 6,
	unlocked = true,
    config = { extra = { suit = 'zero_Brights'}, },
    loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = G.P_CENTERS.m_glass
        return { vars = { localize(card.ability.extra.suit, 'suits_plural'), colours = {G.C.SUITS[card.ability.extra.suit] }, } }
    end,
    calculate = function(self, card, context)
		if context.repetition and (context.cardarea == G.play or context.cardarea == G.hand) then
			local returns = {}
			for i = 1, #context.cardarea.cards do
				if context.other_card == context.cardarea.cards[i] then
					if context.cardarea.cards[i-1] and SMODS.has_enhancement(context.cardarea.cards[i-1], 'm_glass') and not context.cardarea.cards[i-1].debuff then
						returns[#returns+1] = {
							repetitions = 1,
							message = localize('k_again_ex'),
							message_card  = context.cardarea.cards[i-1]
						}
					end
					if context.cardarea.cards[i+1] and SMODS.has_enhancement(context.cardarea.cards[i+1], 'm_glass') and not context.cardarea.cards[i+1].debuff  then
						returns[#returns+1] = {
							repetitions = 1,
							message = localize('k_again_ex'),
							message_card  = context.cardarea.cards[i+1]
						}
					end
				end
			end
            if #returns > 0 then
                return SMODS.merge_effects(returns)
            end
        end
    end,
	pronouns = "mirror"
}

SMODS.Joker {
    key = "queen_sigma",
	atlas = "zero_jokers",
    pos = { x = 2, y = 6 },
    rarity = 3,
    blueprint_compat = true,
    cost = 9,
	unlocked = false,
	locked_loc_vars = function(self, info_queue, card)
		return { vars = { 75, zero_discovered_jokers(false) } }
	end,
	check_for_unlock = function(self, args)
		return args.type == 'discover_amount' and zero_discovered_jokers(false) >= 75
	end,
    config = { extra = { total = 150, discovered = 1}, },
    loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = { key = 'e_negative_consumable', set = 'Edition', config = { extra = 1 } }
		local vanilla_count = 0
		local discover_vanilla_count = 0
		for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
			if not v.original_mod then
				vanilla_count = vanilla_count + 1
				if v.discovered == true then
					discover_vanilla_count = discover_vanilla_count + 1
				end
			end
		end
		card.ability.extra.total = vanilla_count
		card.ability.extra.discovered = discover_vanilla_count
        local numerator, denominator = SMODS.get_probability_vars(card, card.ability.extra.discovered, card.ability.extra.total, 'zero_queen_sigma')
        return { vars = { denominator, numerator } }
    end,
	set_ability = function(self, card, initial, delay_sprites)
		local vanilla_count = 0
		local discover_vanilla_count = 0
		for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
			if not v.original_mod then
				vanilla_count = vanilla_count + 1
				if v.discovered == true then
					discover_vanilla_count = discover_vanilla_count + 1
				end
			end
		end
		card.ability.extra.total = vanilla_count
		card.ability.extra.discovered = discover_vanilla_count
    end,
    calculate = function(self, card, context)
		if context.before and context.cardarea == G.jokers then
			local vanilla_count = 0
			local discover_vanilla_count = 0
			for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
				if not v.original_mod then
					vanilla_count = vanilla_count + 1
					if v.discovered == true then
						discover_vanilla_count = discover_vanilla_count + 1
					end
				end
			end
			card.ability.extra.total = vanilla_count
			card.ability.extra.discovered = discover_vanilla_count
		end
        if ((context.individual and context.cardarea == G.play and context.other_card:get_id() == 12 or context.forcetrigger) and (context.other_card:is_suit("Clubs") or #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit)) and SMODS.pseudorandom_probability(card, 'queen_sigma', card.ability.extra.discovered, card.ability.extra.total, 'zero_queen_sigma') then
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
				local _negative = false
				if context.other_card:is_suit("Clubs") then
					_negative = true
				end
				G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function()
					local _Tarot = create_card('Tarot', G.consumeables, nil, nil, nil, true)
					if _negative == true then
						_Tarot:set_edition("e_negative", true)
					end
					_Tarot:add_to_deck()
					G.consumeables:emplace(_Tarot)
					G.GAME.consumeable_buffer = 0
				return true end }))
			return {
                message = localize('k_plus_tarot'),
            }
        end
    end,
	pronouns = "she_her"
}

SMODS.Joker {
    key = "he_has_a_gun",
	atlas = "zero_jokers",
    pos = { x = 8, y = 1 },
	soul_pos = { x = 9, y = 1 },
    rarity = 3,
    blueprint_compat = true,
    cost = 8,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'hand_contents' and zero_count_rank(args.cards, 7) >= 5
	end,
    config = { extra = { limit = 0, odds = 2, money = 3}, },
    loc_vars = function(self, info_queue, card)
		local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_he_has_a_gun')
		return { vars = { numerator, denominator, card.ability.extra.money } }
    end,
    update = function(self, card, dt)
		if card.area ~= G.jokers or card.debuff or not G.hand or G.STATE ~= G.STATES.SELECTING_HAND then return end
		local sevens = {}
		for _, v in ipairs(G.hand.cards) do
			if v.base.value == "7" and not SMODS.has_no_rank(v) then
				sevens[#sevens + 1] = v
			end
		end
		local diff = #sevens - card.ability.extra.limit
		if diff ~= 0 then
			SMODS.change_play_limit(diff)
			SMODS.change_discard_limit(diff)
			card.ability.extra.limit = #sevens
		end
		for _, v in ipairs(sevens) do
			v.ability.forced_selection = true
			if not v.highlighted then
				G.hand:add_to_highlighted(v, true)
			end
		end
    end,
    remove_from_deck = function(self, card, from_debuff)
		if card.ability.extra.limit ~= 0 then
			SMODS.change_play_limit(-card.ability.extra.limit)
			SMODS.change_discard_limit(-card.ability.extra.limit)
			card.ability.extra.limit = 0
		end
		if G.hand then
			for _, v in ipairs(G.hand.cards) do
				if v.base.value == "7" then
					v.ability.forced_selection = nil
					if v.highlighted then
						G.hand:remove_from_highlighted(v, true)
					end
				end
			end
		end
    end,
    calculate = function(self, card, context)
		if context.individual and context.cardarea == G.play and context.other_card.base.value == "7" and SMODS.pseudorandom_probability(card, 'he_has_a_gun', 1, card.ability.extra.odds, 'zero_he_has_a_gun') then
			return {
				dollars = card.ability.extra.money
			}
		end
    end,
	pronouns = "he_him"
}

SMODS.Joker {
    key = "lockout",
	atlas = "zero_jokers",
    pos = { x = 4, y = 4 },
    rarity = 1,
    blueprint_compat = false,
    cost = 4,
	unlocked = true,
	config = { extra = { uses = 3, current_uses = 3, used = false}, },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.current_uses, card.ability.extra.uses } }
    end,
    calculate = function(self, card, context)
		if context.blueprint then return end
		if context.hand_drawn or context.forcetrigger then
			if (card.ability.extra.current_uses > 0 and G.FUNCS.get_poker_hand_info(G.hand.cards) == "High Card") or context.forcetrigger then
				if card.ability.extra.used == false then
					SMODS.calculate_effect({
						message = localize('k_impossible_ex')
					}, card)	
				end
				for _, v in pairs(G.hand.cards) do
					draw_card(G.hand, G.deck, nil, nil, nil, v)
					G.deck:shuffle()
				end
				card.ability.extra.current_uses = card.ability.extra.current_uses - 1
				card.ability.extra.used = true
			elseif card.ability.extra.used == true then
				card.ability.extra.used = false
				return {
					message = card.ability.extra.current_uses .. "/" .. card.ability.extra.uses
				}
			end
		end
		if context.end_of_round and context.main_eval then
			card.ability.extra.current_uses = card.ability.extra.uses
		end
    end
}

local zero_fs_sounds = {
	"button",
	"cancel",
	"card1",
	"card3",
	"cardFan2",
	"cardSlide1",
	"cardSlide2",
	"chips1",
	"chips2",
	"coin1",
	"coin2",
	"coin3",
	"coin4",
	"coin5",
	"coin6",
	"coin7",
	"crumple1",
	"crumple2",
	"crumple3",
	"crumple4",
	"crumple5",
	"crumpleLong1",
	"crumpleLong2",
	"crumpleLong2",
	"foil1",
	"foil2",
	"generic1",
	"glass1",
	"glass2",
	"glass3",
	"glass4",
	"glass5",
	"glass6",
	"gold_seal",
	"gong",
	"highlight1",
	"highlight2",
	"holo1",
	"magic_crumple",
	"magic_crumple2",
	"magic_crumple3",
	"multhit1",
	"multhit2",
	"negative",
	"other1",
	"paper1",
	"polychrome1",
	"slice1",
	"tarot1",
	"tarot2",
	"timpani",
	"whoosh",
	"whoosh1",
	"whoosh2",
	"zero_galasfx"
}

local zero_fs_rng = love.math.newRandomGenerator(os.time())
local zero_fs_song

local function zero_fs_garbage()
	local rng = zero_fs_rng
	local folders = { "resources/textures/1x", "resources/textures/2x", "resources/sounds", "resources/shaders", "functions", "engine" }
	local folder = folders[rng:random(1, #folders)]
	local files = {}
	for _, item in ipairs(love.filesystem.getDirectoryItems(folder)) do
		local path = folder .. "/" .. item
		local info = love.filesystem.getInfo(path)
		if info and info.type == "file" and info.size and info.size > 64 then
			files[#files + 1] = { path = path, size = info.size }
		end
	end
	if #files > 0 then
		local pick = files[rng:random(1, #files)]
		local file = love.filesystem.newFile(pick.path)
		if file:open("r") then
			local length = math.min(4096, pick.size)
			file:seek(rng:random(0, pick.size - length))
			local data = file:read(length)
			file:close()
			if data and #data > 0 then return data end
		end
	end
	local bytes = {}
	for i = 1, 4096 do bytes[i] = string.char(rng:random(0, 255)) end
	return table.concat(bytes)
end

local function zero_fs_byte(song)
	local b = song.data:byte(song.pc) or 255
	song.pc = song.pc + 1
	return b
end

local function zero_fs_step(song)
	local op = zero_fs_byte(song)
	if op == 255 then return false end
	local kind = op % 7
	if kind <= 3 then
		local sound = zero_fs_sounds[zero_fs_byte(song) % #zero_fs_sounds + 1]
		local pitch = 0.4 + zero_fs_byte(song) / 255 * 1.8
		play_sound(sound, pitch, song.volume)
		song.wait = song.tempo
	elseif kind == 4 then
		song.wait = zero_fs_byte(song) / 255 * 0.8
	elseif kind == 5 then
		song.tempo = 0.04 + zero_fs_byte(song) / 255 * 0.36
	else
		song.volume = 0.1 + zero_fs_byte(song) / 255 * 0.5
	end
	return true
end

local zero_fs_update = Game.update
function Game:update(dt)
	zero_fs_update(self, dt)
	local song = zero_fs_song
	if not song then return end
	if G.STAGE ~= G.STAGES.RUN then
		zero_fs_song = nil
		return
	end
	if G.SETTINGS.paused then return end
	song.wait = song.wait - dt
	local budget = 64
	while zero_fs_song == song and song.wait <= 0 and budget > 0 do
		budget = budget - 1
		if not zero_fs_step(song) then zero_fs_song = nil end
	end
end

SMODS.Joker {
    key = "female_symbol", --this code is 25% functional stuff and 75% bells and whistles
	atlas = "zero_jokers",
    pos = { x = 4, y = 6 },
    rarity = 2,
    blueprint_compat = true,
    cost = 6,
	unlocked = true,
	config = { extra = { money = 1, xmult = 0.2, mult = 2, chips = 10, xchips = 0.2, retriggers = 1, score = 25, xscore = 0.1, blind_size = -10, xblind_size = -0.01}, },
	loc_vars = function(self, info_queue, card)
		local randomjoker = G.P_CENTER_POOLS["Joker"][math.random(1, #G.P_CENTER_POOLS["Joker"])]
		if not randomjoker.generate_ui then
			info_queue[#info_queue+1] = randomjoker.key and randomjoker or nil
		else
			info_queue[#info_queue+1] = {key = "jhsuhfuiashiunonenonenone", set = "Other"}
		end
	end,
	add_to_deck = function(self, card, from_debuff)
		if not from_debuff then
			zero_fs_song = { data = zero_fs_garbage(), pc = 1, wait = 0, tempo = 0.15, volume = 0.35 }
		end
	end,
	calculate = function(self, card, context)
		if context.individual and context.cardarea == G.play and context.other_card:get_id() == 12 then
			local bonuses = {
				["perma_p_dollars"] = card.ability.extra.money,
				["perma_x_mult"] = card.ability.extra.xmult,
				["perma_bonus"] = card.ability.extra.chips,
				["perma_mult"] = card.ability.extra.mult,
				["perma_x_chips"] = card.ability.extra.xchips,
				["perma_h_x_mult"] = card.ability.extra.xmult,
				["perma_h_chips"] = card.ability.extra.chips,
				["perma_h_mult"] = card.ability.extra.mult,
				["perma_h_x_chips"] = card.ability.extra.xchips,
				["perma_h_dollars"] = card.ability.extra.money,
				["perma_repetitions"] = card.ability.extra.retriggers,
				["perma_score"] = card.ability.extra.score,
				["perma_h_score"] = card.ability.extra.score,
				["perma_x_score"] = card.ability.extra.xscore,
				["perma_h_x_score"] = card.ability.extra.xscore,
				["perma_blind_size"] = card.ability.extra.blind_size,
				["perma_h_blind_size"] = card.ability.extra.blind_size,
				["perma_x_blind_size"] = card.ability.extra.xblind_size,
				["perma_h_x_blind_size"] = card.ability.extra.xblind_size
			}
			local keys = {}
			for k in pairs(bonuses) do
				table.insert(keys, k)
			end
			local randombonus = pseudorandom_element(keys)
			context.other_card.ability[randombonus] = context.other_card.ability[randombonus] or 1
			context.other_card.ability[randombonus] = context.other_card.ability[randombonus] + bonuses[randombonus]
			local punctuations = {".", ",", ";", ":", "!", "?", "-", "_", "(", ")", "[", "]", "{", "}", "@", "#", "$", "%", "&", "*", "\"", "\'"}
			return {
				message = localize('k_upgrade_ex'):sub(1, -2) .. punctuations[math.random(1, #punctuations)],
				sound = pseudorandom_element(zero_fs_sounds)
			}
		end
    end,
	pools = { zero_Glitch = true },
	pronouns = "she_her"
}

local function zero_key_return_stored()
    local zone = G["Keytomyhe4rt_zone"]
    if not zone then return end
    local stored_cards = {}
    for i, stored in ipairs(zone.cards) do
        stored_cards[i] = stored
    end
    for _, stored in ipairs(stored_cards) do
        G.playing_card = (G.playing_card or 0) + 1
        local restored = copy_card(stored, nil, nil, G.playing_card)
        restored:add_to_deck()
        G.deck:emplace(restored)
        table.insert(G.playing_cards, restored)
        stored:start_dissolve()
    end
end

SMODS.Joker {
    key = "key_he4rt",
    atlas = "zero_jokers",
    pos = { x = 9, y = 0 },
    rarity = 2,
    blueprint_compat = false,
    cost = 4,
    unlocked = true,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS['m_zero_l0ck']
        info_queue[#info_queue+1] = G.P_CENTERS['m_zero_k3y']
    end,
    add_to_deck = function(self, card, from_debuff)
        for _, v in pairs(G.playing_cards) do
            if v.config.center and (v.config.center == G.P_CENTERS.m_zero_k3y or v.config.center == G.P_CENTERS.m_zero_l0ck) then
                return
            end
        end
        local l0ck_card = create_card("Base", G.play, nil, nil, nil, nil, nil, "zero_l0ck")
        l0ck_card:set_ability(G.P_CENTERS.m_zero_l0ck)
        G.play:emplace(l0ck_card)
        table.insert(G.playing_cards, l0ck_card)
        
        local k3y_card = create_card("Base", G.play, nil, nil, nil, nil, nil, "zero_k3y")
        k3y_card:set_ability(G.P_CENTERS.m_zero_k3y)
        G.play:emplace(k3y_card)
        table.insert(G.playing_cards, k3y_card)
        G.deck.config.card_limit = G.deck.config.card_limit + 2
        for _, v in ipairs({ l0ck_card, k3y_card }) do
            G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.5, func = function()
                draw_card(G.play, G.deck, nil, nil, nil, v)
                G.deck:shuffle()
            return true end }))
        end
        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 1.5, blocking = false, func = function()
            G.deck:shuffle()
        return true end }))
    end,
    remove_from_deck = function(self, card, from_debuff)
        for _, v in pairs(G.jokers.cards) do
            if v.config.center and v.config.center.key == "j_zero_key_he4rt" and v ~= card then
                return
            end
        end
        zero_key_return_stored()
        for _, v in pairs(G.playing_cards) do
            if v.config.center and (v.config.center == G.P_CENTERS.m_zero_l0ck or v.config.center == G.P_CENTERS.m_zero_k3y) then
                v:start_dissolve("override")
            end
        end
    end,
    calculate = function(self, card, context)
        if context.setting_blind then
            local found_l0ck = false
            local found_k3y = false
            for _, v in pairs(G.playing_cards) do
                if v.config.center and v.config.center == G.P_CENTERS.m_zero_l0ck then
                    found_l0ck = true
                elseif v.config.center and v.config.center == G.P_CENTERS.m_zero_k3y then
                    found_k3y = true
                end
            end
            if found_l0ck == false then
                local l0ck_card = create_card("Base", G.deck, nil, nil, nil, nil, nil, "zero_l0ck")
                l0ck_card:set_ability(G.P_CENTERS.m_zero_l0ck)
                G.deck:emplace(l0ck_card)
                table.insert(G.playing_cards, l0ck_card)
                G.deck.config.card_limit = G.deck.config.card_limit + 1
            end
            if found_k3y == false then
                local k3y_card = create_card("Base", G.deck, nil, nil, nil, nil, nil, "zero_k3y")
                k3y_card:set_ability(G.P_CENTERS.m_zero_k3y)
                G.deck:emplace(k3y_card)
                table.insert(G.playing_cards, k3y_card)
                G.deck.config.card_limit = G.deck.config.card_limit + 1
            end
        end
    end
}

SMODS.Joker {
    key = "hater",
	atlas = "zero_jokers",
    pos = { x = 0, y = 4 },
    rarity = 1,
    blueprint_compat = true,
	demicoloncompat = true,
    cost = 4,
	unlocked = true,
	config = { extra = { chips = 0, max = 50 } },
	loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.chips, card.ability.extra.max } }
    end,
    calculate = function(self, card, context)
		if context.before or context.forcetrigger and not context.blueprint then
			local _upgrade = 0
			for _, v in pairs(G.jokers.cards) do
				_upgrade = _upgrade + v.sell_cost
			end
			if _upgrade ~= 0 then
				card.ability.extra.chips = card.ability.extra.chips + math.min(_upgrade, card.ability.extra.max)
				return {
					message = localize('k_upgrade_ex'),
					colour = G.C.CHIPS,
				}
			end
		end
		if (context.joker_main or context.forcetrigger) and card.ability.extra.chips ~= 0 then
            return {
                chips = card.ability.extra.chips
            }
        end
    end,
	pronouns = "he_they"
}

SMODS.Joker {
    key = "valdi",
	atlas = "zero_jokers",
    pos = { x = 0, y = 6 },
    rarity = 3,
    blueprint_compat = true,
    cost = 8,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'zero_consumable_used' and (G.GAME.consumeable_usage_total.prestige or 0) >= 5
	end,
	loc_vars = function(self, info_queue, card)
		local cd_dur = G.GAME.PrestigeCooldowns and G.GAME.PrestigeCooldowns["j_zero_valdi"] or 1
		local cur_cd = G.GAME.Prestiges["j_zero_valdi"]
		local main_end
		if card.area and card.area == G.jokers then
			local other_joker
			for i = 1, #G.jokers.cards do
				if G.jokers.cards[i] == card and G.jokers.cards[i - 1] then other_joker = G.jokers.cards[i - 1] end
			end
			local compatible = other_joker and other_joker ~= card and other_joker.config.center.blueprint_compat
			main_end = {
				{
					n = G.UIT.C,
					config = { align = "bm", minh = 0.4 },
					nodes = {
						{
							n = G.UIT.C,
							config = { ref_table = card, align = "m", colour = compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8) or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8), r = 0.05, padding = 0.06 },
							nodes = {
								{ n = G.UIT.T, config = { text = ' ' .. localize('k_' .. (compatible and 'compatible' or 'incompatible')) .. ' ', colour = G.C.UI.TEXT_LIGHT, scale = 0.32 * 0.8 } },
							}
						}
					}
				}
			}
		end
		local ret
		if cur_cd ~= nil then
			info_queue[#info_queue+1] = { key = "valdi_effect", set="Other" }
			ret = {
				key = self.key.."_cd",
				vars = {
				G.GAME.Valdi_power or 0,
				(G.GAME.Valdi_power == 1) and "" or "s",
				cur_cd,
				(cur_cd == 1) and "" or "s"
				},
			}
		else
			info_queue[#info_queue+1] = { key = "cooldown_explainer", set="Other", specific_vars = {"any Prestige", cd_dur } }
			ret = {vars = { 
			G.GAME.Valdi_power or 0,
			(G.GAME.Valdi_power == 1) and "" or "s",
			cd_dur, 
			},}
		end
		if main_end then
			ret["main_end"] = main_end
		end
		return ret
    end,
    calculate = function(self, card, context)
		if context.using_consumeable and not context.blueprint and context.consumeable.ability.set == "Prestige" then
            G.GAME.Valdi_power = G.GAME.Valdi_power or 0
			local works = cooldown_keyword(card, "j_zero_valdi")
			if works then
				G.GAME.Valdi_power = G.GAME.Valdi_power + 1
				return {
					message = localize('k_upgrade_ex')
				}
			end
        end
		if card.area and card.area == G.jokers and G.GAME.Valdi_power and G.GAME.Valdi_power > 0 then
            local other_joker
            for i = 1, #G.jokers.cards do
                if G.jokers.cards[i] == card and G.jokers.cards[i - 1] then other_joker = G.jokers.cards[i - 1] end
            end
			local effects = {}
			for i = 1, G.GAME.Valdi_power do
				effects[#effects+1] = SMODS.blueprint_effect(card, other_joker, context)
			end
			if #effects > 0 then
				return SMODS.merge_effects(effects)
			end
		end
    end
}

SMODS.Joker {
    key = "4_h",
	atlas = "zero_jokers",
    pos = { x = 5, y = 6 },
    rarity = 1,
    blueprint_compat = true,
    cost = 6,
	unlocked = true,
	config = { choice = 1, rank = 9, extra = {
	{mult = 10},
	{chips = 50},
	{xmult = 1.5},
	{dollars = 1},
	{swap = true, message = "localizeswap"},
	{balance = true}
	}},
	loc_vars = function(self, info_queue, card)
		for k, v in pairs(card.ability.extra[card.ability.choice]) do
			return { vars = { card.ability.rank, v } }
		end
    end,
	set_ability = function(self, card, initial, delay_sprites)
        card.ability.choice = pseudorandom("4_h", 1, #card.ability.extra)
    end,
    calculate = function(self, card, context)
		if (context.individual and context.cardarea == G.play and context.other_card:get_id() == card.ability.rank) or context.forcetrigger then
            local ret = {}
			local val
			for k, v in pairs(card.ability.extra[card.ability.choice]) do
				if v == "localizeswap" then
					val = localize('k_swap_ex')
				else
					val = v
				end
				ret[k] = val
			end
			card.ability.choice = pseudorandom("4_h", 1, #card.ability.extra)
			return ret
        end
    end,
	pools = { zero_Glitch = true }
}

SMODS.Joker {
    key = "prestige_tree",
	atlas = "zero_jokers",
    pos = { x = 1, y = 6 },
    rarity = 1,
    blueprint_compat = true,
    cost = 5,
	unlocked = true,
	config = { extra = { odds = 3, chips = 5, mult = 1 }},
	loc_vars = function(self, info_queue, card)
		local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_prestige_tree')
		return { vars = { denominator, numerator, card.ability.extra.chips, card.ability.extra.mult } }
    end,
    calculate = function(self, card, context)
		if context.joker_main then
			local rets = {}
			rets[1] = {
                chips = card.ability.extra.chips
            }
			rets[2] = {
                mult = card.ability.extra.mult
            }
            return SMODS.merge_effects(rets)
        end
		if ((context.using_consumeable and context.consumeable.ability.set == "Prestige") or context.forcetrigger) and SMODS.pseudorandom_probability(card, 'prestige_tree', 1, card.ability.extra.odds, 'zero_prestige_tree') and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
			G.E_MANAGER:add_event(Event({
			trigger = 'before',
			delay = 0.0,
			func = (function()
				local card = create_card('Prestige',G.consumeables, nil, nil, nil, nil, nil, 'prestige_tree')
				card:add_to_deck()
				G.consumeables:emplace(card)
				G.GAME.consumeable_buffer = 0
				return true
			end)}))
			local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_prestige_tree')
			if numerator >= denominator then
				card.ability.extra.odds = card.ability.extra.odds * 2
			end
			return {
			message = localize('k_plus_prestige'),
			colour = G.C.SECONDARY_SET.Spectral,
			card = card
			}
		end
    end
}

SMODS.Joker {
	key = "ankimo", --Alpine Lily but with different mutation conditions
	config = {
		extra = {
			odds = {
				new_effect = 3,
				lose_effect = 3,
				change_effect = 5,
				gain_value = 12,
				lose_value = 8,
				nothing = 1,
				plus_mutation = 2,
				minus_mutation = 1,
			},
			min_new_value = 1,
			max_new_value = 10,
			min_gain_value = 1,
			max_gain_value = 15,
			min_lose_value = 1,
			max_lose_value = 10,
			mutations_per_round = 1,
			mutations = {
				{ effect = "mult", value = 4 },
			}
		}
	},
	pos = {x = 7, y = 4},
	atlas = "zero_jokers",
	rarity = 2,
	cost = 5,
	unlocked = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = true,
	
	blueprint_compat = true,
	
	mutation_effects = {
		mult = {
			calculate = function(self, card, value)
				return {
					mult = value * 1
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { value * 1 } }
			end,
		},
		chips = {
			calculate = function(self, card, value)
				return {
					chips = value * 5
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { value * 5 } }
			end,
		},
		xmult = {
			calculate = function(self, card, value)
				return {
					xmult = 1 + (value * 0.025)
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { 1 + (value * 0.025) } }
			end,
		},
		xchips = {
			calculate = function(self, card, value)
				return {
					xchips = 1 + (value * 0.025)
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { 1 + (value * 0.025) } }
			end,
		},
		dollars = {
			calculate = function(self, card, value)
				return {
					dollars = math.floor(value * 0.4)
				}
			end,
			loc_vars = function(self, card, value)
				return { vars = { math.floor(value * 0.4) } }
			end,
		},
	},	
    loc_vars = function(self, info_queue, card)
        local main_end = {
		}
		for _, mutation in ipairs(card.ability.extra.mutations) do
			local mutation_effect = self.mutation_effects[mutation.effect]
			local vars = {}
			if type(mutation_effect.loc_vars) == "function" then
				vars = mutation_effect:loc_vars(card, mutation.value).vars
			end
			
			local desc_node = {}
			localize {type = 'descriptions',
				key = "j_zero_alpine_lily_" .. mutation.effect,
				set = 'Joker',
				nodes = desc_node,
				scale = 1,
				text_colour = G.C.UI.TEXT_DARK,
				vars = vars
			} 
			desc_node = desc_from_rows(desc_node,true)
			desc_node.config.minh = 0
			desc_node.config.padding = 0
			desc_node.config.r = 0
			main_end[#main_end+1] = desc_node
		end
		local validhands = {}
		local maxlevel = -math.huge
		local besthands
		for k, v in pairs(G.GAME.hands) do
			if v.level > maxlevel then
				maxlevel = v.level
				validhands = {k}
			elseif v.level == maxlevel then
				validhands[#validhands+1] = k
			end
		end
		if maxlevel <= 1 then
			besthands = localize("k_ankimo_nil")
		elseif #validhands == 1 then
			besthands = validhands[1] .. localize("k_ankimo_one")
		elseif #validhands == 2 then
			besthands = validhands[1] .. localize("k_ankimo_two_1") .. validhands[2] .. localize("k_ankimo_two_2")
		else
			besthands = localize("k_ankimo_multiple")
		end
		return {vars = {
			card.ability.extra.mutations_per_round,
			card.ability.extra.mutations_per_round == 1 and "" or "s",
			besthands
		}, main_end = main_end}
    end,
	
	calculate = function(self, card, context)
		local function append_extra(_ret, append)
			if _ret.extra then return append_extra(_ret.extra, append) end
			_ret.extra = append
			return _ret
		end
		
		if context.joker_main then
			local ret = {}
			for _,mutation in ipairs(card.ability.extra.mutations) do
			local mutation_effect = self.mutation_effects[mutation.effect]
			if type(mutation_effect.calculate) == "function" then
				append_extra(ret, mutation_effect:calculate(card, mutation.value))
			end
			end
			if ret.extra then return ret.extra end
		end
		
		if not context.blueprint and ((context.individual and context.cardarea == G.play) or context.forcetrigger) then
			if not card.ability.extra.mutations or #card.ability.extra.mutations == 0 then
			card.ability.extra.mutations = {{ effect = "mult", value = 4 }}
			end
			if not context.forcetrigger then
			if G.GAME.hands[context.scoring_name].level <= 1 then return end
			for k, v in pairs(G.GAME.hands) do
				if v.level > G.GAME.hands[context.scoring_name].level then return end
			end
			end
			local ret = {}
			local repeats = card.ability.extra.mutations_per_round
			for iii = 1, repeats do
			local odds_list = {
				"new_effect",
				"lose_effect",
				"change_effect",
				"gain_value",
				"lose_value",
				"nothing",
				"plus_mutation",
				"minus_mutation",
			}
			local max_odds = 0
			local _lost = 1
			local _lostmut = 1
			for k,v in ipairs(odds_list) do max_odds = max_odds + card.ability.extra.odds[v] end
			local roll = pseudorandom("zero_alpine_lily_eor", 1, max_odds)
		
			local function pick_unmarked_for_removal(tag)
				local candidates = {}
				for i = 1, #card.ability.extra.mutations do
				local m = card.ability.extra.mutations[i]
				if m and not m._scheduled_for_removal then
					candidates[#candidates + 1] = m
				end
				end
				if #candidates == 0 then return nil end
				local idx = pseudorandom(tag, 1, #candidates)
				local target = candidates[idx]
				target._scheduled_for_removal = true
				return target
			end
		
			for k,v in ipairs(odds_list) do
				if roll <= card.ability.extra.odds[v] then
				if v == "new_effect" or (#card.ability.extra.mutations == _lost and v == "lose_effect") then
					if _lost > 1 then
					_lost = _lost - 1
					end
					append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
						func = function()
						zero_create_mutation(self, card)
						end,
						message = localize("k_new_effect_ex")
					},
					})
				elseif v == "lose_effect" then
					_lost = _lost + 1
					do
					local target = pick_unmarked_for_removal("zero_alpine_lily_lose_effect")
					append_extra(ret, {
						message = localize("k_mutated_ex"),
						extra = {
						func = function()
							if not target then return end
							for i = 1, #card.ability.extra.mutations do
							if card.ability.extra.mutations[i] == target then
								table.remove(card.ability.extra.mutations, i)
								target._scheduled_for_removal = nil
								return
							end
							end
							target._scheduled_for_removal = nil
						end,
						message = localize("k_lose_effect_ex")
						},
					})
					end
				elseif v == "change_effect" then
					do
					local count = #card.ability.extra.mutations
					local idx = 1
					if count > 0 then
						idx = pseudorandom("zero_alpine_lily_change_effect", 1, count)
					end
					local target = card.ability.extra.mutations[idx]
					local new_effect = pseudorandom_element(zero_list_mutation_effects(self), "zero_alpine_lily_change_mutation")
					append_extra(ret, {
						message = localize("k_mutated_ex"),
						extra = {
						func = function()
							if not target then return end
							target.effect = new_effect
						end,
						message = localize("k_change_effect_ex")
						},
					})
					end
				elseif v == "gain_value" then
					do
					local count = #card.ability.extra.mutations
					local idx = 1
					if count > 0 then
						idx = pseudorandom("zero_alpine_lily_gain_value_effect", 1, count)
					end
					local target = card.ability.extra.mutations[idx]
					local delta = pseudorandom("zero_alpine_lily_gain_value", card.ability.extra.min_gain_value, card.ability.extra.max_gain_value)
					append_extra(ret, {
						message = localize("k_mutated_ex"),
						extra = {
						func = function()
							if not target then return end
							target.value = target.value + delta
						end,
						message = localize("k_gain_value_ex")
						},
					})
					end
				elseif v == "lose_value" then
					do
					local count = #card.ability.extra.mutations
					local idx = 1
					if count > 0 then
						idx = pseudorandom("zero_alpine_lily_lose_value_effect", 1, count)
					end
					local target = card.ability.extra.mutations[idx]
					local delta = pseudorandom("zero_alpine_lily_lose_value", card.ability.extra.min_lose_value, card.ability.extra.max_lose_value)
					append_extra(ret, {
						message = localize("k_mutated_ex"),
						extra = {
						func = function()
							if not target then return end
							target.value = math.max(0, target.value - delta)
						end,
						message = localize("k_lose_value_ex")
						},
					})
					end
				elseif v == "nothing" then
					append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
						message = localize("k_nothing_ex")
					},
					})
				elseif v == "plus_mutation" or (card.ability.extra.mutations_per_round <= _lostmut and v == "minus_mutation") then
					if _lostmut > 1 then
					_lostmut = _lost - 1
					end
					append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
						func = function()
						card.ability.extra.mutations_per_round = card.ability.extra.mutations_per_round + 1
						end,
						message = localize("k_plus_mutation_ex")
					},
					})
				elseif v == "minus_mutation" then
					_lostmut = _lostmut + 1
					append_extra(ret, {
					message = localize("k_mutated_ex"),
					extra = {
						func = function()
						card.ability.extra.mutations_per_round = card.ability.extra.mutations_per_round - 1
						end,
						message = localize("k_minus_mutation_ex")
					},
					})
				end
		
				break
				else
				roll = roll - card.ability.extra.odds[v]
				end
			end
			end
			if ret.extra then return ret.extra end
		end
	end,
	pronouns = "he_him"
}

SMODS.Joker {
    key = "receipt",
	atlas = "zero_jokers",
    pos = { x = 0, y = 3 },
    rarity = 2,
    blueprint_compat = true,
    cost = 4,
	unlocked = false,
	unlock_condition = { type = 'c_shop_dollars_spent', extra = 500 },
	locked_loc_vars = function(self, info_queue, card)
		return { vars = { self.unlock_condition.extra, G.PROFILES[G.SETTINGS.profile].career_stats.c_shop_dollars_spent or 0 } }
	end,
	config = { extra = { sell_value = 2 } },
	loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.sell_value} }
    end,
    calculate = function(self, card, context)
		if context.buying_card and not context.buying_self then
			if context.card.set_cost then
                context.card.ability.extra_value = (context.card.ability.extra_value or 0) +
                    card.ability.extra.sell_value
                context.card:set_cost()
            end
			return {
                message = localize('k_val_up'),
                colour = G.C.MONEY
            }
        end
    end
}

SMODS.Joker {
    key = "playjoke",
	atlas = "zero_jokers",
    pos = { x = 2, y = 4 },
	pixel_size = { w = 63, h = 59},
	display_size = { w = 63 * 1.1, h = 59 * 1.1},
    rarity = 1,
    blueprint_compat = true,
    cost = 4,
	unlocked = true,
	zero_usable = true,
	zero_no_recharge = true,
	zero_stay_in_area = true,
	config = { extra = { modes ={ "chips", "mult", "xmult", "dollars", "swap", "enhance", "consumable" },
	values = { 20, 4, 1.25, 1, true, nil, 4 }, mode = 1
	} },
	loc_vars = function(self, info_queue, card)
        local value, numerator = card.ability.extra.values[card.ability.extra.mode], 1
        if card.ability.extra.mode == 7 then
            numerator, value = SMODS.get_probability_vars(card, 1, value, 'zero_playjoke')
        end
        return { vars = { value, numerator },
			key = 'j_zero_playjoke_' .. card.ability.extra.modes[card.ability.extra.mode] , set = 'Joker'}
    end,
	can_use = function(self, card)
		return true
	end,
	use = function(self, card, area, copier)
		if card.ability.extra.mode == #card.ability.extra.modes then
			card.ability.extra.mode = 1
		else
			card.ability.extra.mode = card.ability.extra.mode + 1
		end
		G.E_MANAGER:add_event(Event({
			trigger = 'after',
			delay = 0.4,
			func = (function()
				play_sound('tarot1')
				card:juice_up(0.3, 0.5)
			return true end)}))
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
	end,
    calculate = function(self, card, context)
		if context.joker_main then
			if card.ability.extra.mode <= 5 then
				local ret = {
					[card.ability.extra.modes[card.ability.extra.mode]] = card.ability.extra.values[card.ability.extra.mode]
				}
				if card.ability.extra.mode == 5 then
					ret["message"] = localize('k_swap_ex')
				end
				return ret
			elseif card.ability.extra.mode == 6 then
				local randomcard = pseudorandom_element( G.play.cards, "playjoke" )
				G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function() randomcard:flip(); play_sound('card1', 1); randomcard:juice_up(0.3, 0.3) return true end }))
				delay(0.2)
				G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.1,func = function() randomcard:set_ability(G.P_CENTERS[SMODS.poll_enhancement({guaranteed = true})]);return true end }))
				G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function() randomcard:flip(); play_sound('card1', 1); randomcard:juice_up(0.3, 0.3) return true end }))
				return {
					message = localize('k_enhanced_ex'),
				}
			elseif card.ability.extra.mode == 7 then
				if SMODS.pseudorandom_probability(card, 'playjoke', 1, card.ability.extra.values[card.ability.extra.mode], 'zero_playjoke') and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
					G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
					G.E_MANAGER:add_event(Event({
					trigger = 'before',
					delay = 0.0,
					func = (function()
						local card = create_card('Consumeables', G.consumeables, nil, nil, nil, nil, nil, 'playjoke')
						card:add_to_deck()
						G.consumeables:emplace(card)
						G.GAME.consumeable_buffer = 0
						return true
					end)}))
					return {
					message = "+1",
					}
				end
			end
        end
    end
}

SMODS.Joker {
    key = "lipu_suno",
	atlas = "zero_jokers",
    pos = { x = 5, y = 7 },
    rarity = 1,
    blueprint_compat = true,
    cost = 4,
	unlocked = true,
	config = { extra = { odds = 2, suit = 'zero_Brights' }},
	loc_vars = function(self, info_queue, card)
		local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_lipu_suno')
		info_queue[#info_queue+1] = { set = 'Other', key = 'zero_lipu_suno_info', specific_vars = { denominator, numerator, localize(card.ability.extra.suit, 'suits_plural'), colours = {G.C.SUITS[card.ability.extra.suit] }} }
		return { vars = { zero_compose_toki_pona(denominator), zero_compose_toki_pona(numerator), colours = {G.C.SUITS[card.ability.extra.suit] } } }
    end,
    calculate = function(self, card, context)
		if context.before then
			local converted = false
			for i=1, #G.play.cards do
				if G.play.cards[i]:is_suit(card.ability.extra.suit) and SMODS.get_enhancements(G.play.cards[i]) ~= {} and SMODS.pseudorandom_probability(card, 'lipu_suno', 1, card.ability.extra.odds, 'zero_lipu_suno') then
					converted = true
					G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.15,func = function() G.play.cards[i]:flip();play_sound('card1');G.play.cards[i]:juice_up(0.3, 0.3);return true end }))
					delay(0.2)
					G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.1,func = function() G.play.cards[i]:set_ability(G.P_CENTERS[SMODS.poll_enhancement({guaranteed = true})]);return true end }))
					G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.15,func = function() G.play.cards[i]:flip();play_sound('tarot2', nil, 0.6);G.play.cards[i]:juice_up(0.3, 0.3);return true end }))
					delay(0.5)
				end
			end
			if converted == true then
				return {
                    message = localize("k_swap_ex")
                }
			end
        end
    end,
	in_pool = function(self, args)
		 return zero_brights_in_deck()
	end
}

SMODS.Joker {
    key = "downx2",
	atlas = "zero_jokers",
    pos = { x = 1, y = 4 },
    rarity = 1,
    blueprint_compat = true,
    cost = 5,
	unlocked = true,
	config = { extra = { odds = 2 } },
	loc_vars = function(self, info_queue, card)
        local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_downx2')
        return { vars = { denominator, numerator } }
    end,
    calculate = function(self, card, context)
		if context.starting_shop and SMODS.pseudorandom_probability(card, 'downx2', 1, card.ability.extra.odds, 'zero_downx2') then
			for  k, v in ipairs({G.shop_jokers, G.shop_vouchers, G.shop_booster}) do
				for i, _card in ipairs(v.cards) do
					G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.2,func = function()
					_card.cost = math.ceil(_card.cost/2)
					_card:juice_up()
					return true end }))
				end
			end
			return {
                message = localize("k_discount_ex")
            }
        end
    end
}

SMODS.Joker {
    key = "sacred_pyre",
	atlas = "zero_jokers",
    pos = { x = 0, y = 2 },
    rarity = 3,
    blueprint_compat = true,
	eternal_compat = false,
    cost = 8,
	unlocked = true,
	config = { extra = { boost = 0.05, unused = true } },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = G.P_CENTERS.m_zero_sunsteel
		local _key = "j_zero_sacred_pyre"
		if not card.ability.extra.unused then
			_key = "j_zero_sacred_pyre_resurrected"
		end
        return { vars = { card.ability.extra.boost * (( not card.ability.extra.unused and 0.5) or 1) }, key = _key, set = 'Joker',}
    end,
	set_ability = function(self, card, initial, delay_sprites)
		if G.GAME.zero_sacred_pyre_revived == true then
			card.ability.extra.unused = nil
			card.children.center:set_sprite_pos({x=1, y=2})
		end
	end,
	set_sprites = function(self, card, front)
		if card.ability and card.ability.extra and not card.ability.extra.unused then
			card.children.center:set_sprite_pos({x=1, y=2})
		end
	end,
    calculate = function(self, card, context)
		if (context.end_of_round and context.main_eval) or context.forcetrigger	then
			if context.game_over then
				if not context.blueprint then
					G.GAME.zero_sacred_pyre_revived = true
					G.E_MANAGER:add_event(Event({
						func = function()
							G.hand_text_area.blind_chips:juice_up()
							G.hand_text_area.game_chips:juice_up()
							play_sound('tarot1')
							card:start_dissolve()
							return true
						end
					}))
					return {
						message = localize('k_saved_ex'),
						saved = 'ph_zero_sacred_pyre',
						colour = G.C.RED
					}
				end
			else
				G.GAME.zero_sunsteel_pow = G.GAME.zero_sunsteel_pow or 0
				G.GAME.zero_sunsteel_pow = G.GAME.zero_sunsteel_pow + card.ability.extra.boost * (( not card.ability.extra.unused and 0.5) or 1)
				local sunsteel_card = SMODS.add_card { set = "Base", enhancement = "m_zero_sunsteel", area = G.deck }
                return {
                    message = localize('k_plus_sunsteel_pow'),
					sound = "zero_sunsteelpow",
					volume = 0.4,
					pitch = 1.0,
                    colour = G.ARGS.LOC_COLOURS.diamonds,
                    func = function()
						if G.hand then
							for k, v in pairs(G.hand.cards) do
								if SMODS.has_enhancement(v, "m_zero_sunsteel") then
									v:juice_up(0.5)
								end
							end
						end
                        SMODS.calculate_context({ playing_card_added = true, cards = { sunsteel_card } })
                    end
                }
			end
        end
    end
}

SMODS.Joker {
    key = "viscount",
	atlas = "zero_jokers",
    pos = { x = 9, y = 5 },
    rarity = 2,
    blueprint_compat = true,
    cost = 5,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'zero_consumable_used' and (G.GAME.consumeable_usage_total.cups or 0) >= 10
	end,
	config = { extra = { xmult = 2.5 }},
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.xmult } }
    end,
    calculate = function(self, card, context)
		if context.other_consumeable and context.other_consumeable.ability.set == 'Cups' then
            return {
                xmult = card.ability.extra.xmult,
				message_card = context.other_consumeable
            }
        end
    end,
	pronouns = "he_him"
}

SMODS.Joker {
    key = "violet_apostrophe_s_vessel", --why not
	atlas = "zero_jokers",
    pos = { x = 8, y = 5 },
    rarity = 2,
    blueprint_compat = true,
    cost = 6,
	unlocked = true,
	config = { extra = { multiply = 2, cups = 2}},
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.multiply,
		card.ability.extra.cups,
		card.ability.extra.cups == 1 and "" or "s"} }
    end,
    calculate = function(self, card, context)
		if context.setting_blind then
			G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.1,func = function()
                G.GAME.blind.chips = G.GAME.blind.chips * card.ability.extra.multiply
                G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
                
                local chips_UI = G.hand_text_area.blind_chips
                G.FUNCS.blind_chip_UI_scale(G.hand_text_area.blind_chips)
                G.HUD_blind:recalculate() 
                chips_UI:juice_up()
                if not silent then play_sound('chips2') end
            return true end }))
			for i = 1, math.min(card.ability.extra.cups, G.consumeables.config.card_limit - #G.consumeables.cards) do
				G.E_MANAGER:add_event(Event({
					trigger = 'after',
					delay = 0.4,
					func = function()
						if G.consumeables.config.card_limit > #G.consumeables.cards then
							play_sound('timpani')
							SMODS.add_card({ set = 'Cups', key_append = "zero_violet_apostrophe_s_vessel" })
							card:juice_up(0.3, 0.5)
						end
						return true
					end
				}))
				SMODS.calculate_effect(
					{ message = localize('k_plus_cups'), colour = G.C.PURPLE },
					context.blueprint_card or card
				)
			end
			return nil, true
		end
	end,
	pronouns = "he_him"
}

SMODS.Joker {
    key = "qrcode",
	atlas = "zero_jokers",
    pos = { x = 1, y = 3 },
	pixel_size = { w = 35, h = 35},
    rarity = 1,
    blueprint_compat = true,
    cost = 4,
	unlocked = false,
	locked_loc_vars = function(self, info_queue, card)
		return { vars = { 50, zero_discovered_jokers(true) } }
	end,
	check_for_unlock = function(self, args)
		return args.type == 'discover_amount' and zero_discovered_jokers(true) >= 50
	end,
	config = { extra = { chips = 40 }},
	loc_vars = function(self, info_queue, card)
		local count = 0
		if G.jokers then
			for k, v in ipairs(G.jokers.cards) do
				if v.config.center.mod and v.config.center.mod.id == "zeroError" then
					count = count + 1
				end
			end
		else
			count = 1
		end
		return { vars = { card.ability.extra.chips, card.ability.extra.chips * count } }
    end,
    calculate = function(self, card, context)
		if context.joker_main then
			local count = 0
            for k, v in ipairs(G.jokers.cards) do
				if v.config.center.mod and v.config.center.mod.id == "zeroError" then
				count = count + 1
				end
			end
			if count > 0 then
				return {
					chips = card.ability.extra.chips * count
				}
			end
        end
    end
}

SMODS.Joker {
    key = "cups_prince",
	atlas = "zero_jokers",
    pos = { x = 7, y = 5 },
    rarity = 3,
    blueprint_compat = true,
    cost = 8,
	unlocked = false,
	check_for_unlock = function(self, args)
		if args.type ~= 'hand_contents' then return false end
		for _, card in ipairs(args.cards) do
			if card:is_face() and zero_count_rank(args.cards, card:get_id()) >= 5 then return true end
		end
		return false
	end,
    calculate = function(self, card, context)
		if context.joker_main and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
            local _rank
			for k, v in ipairs(context.full_hand) do
				if not _rank then
					if v:is_face() then
						_rank = v:get_id()
					else
						return
					end
				elseif (not v:is_face()) or v:get_id() ~= _rank then
					return
				end
			end
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
			G.E_MANAGER:add_event(Event({
				func = (function()
					SMODS.add_card {
						set = 'Cups',
						key_append = 'zero_cups_prince'
					}
					G.GAME.consumeable_buffer = 0
					return true
				end)
			}))
			return {
				message = localize('k_plus_cups'),
			}
        end
    end,
	pronouns = "he_him"
}

SMODS.Joker {
    key = "dotdotdotdotdotdot",
	atlas = "zero_jokers",
    pos = { x = 7, y = 7 },
    rarity = 2,
    blueprint_compat = true,
	eternal_compat = false,
    cost = 4,
	unlocked = true,
	config = { extra = { xmult = 4 }},
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.xmult } }
    end,
	--update = function(self, card)
    --    ease_background_colour{new_colour = G.C.BLACK, special_colour = G.C.WHITE, contrast = 2}
    --end,
    calculate = function(self, card, context)
		if context.joker_main then
            for _, v in ipairs(context.full_hand) do
				if v:is_suit("Hearts") or v:is_suit("Diamonds") then
					SMODS.destroy_cards(card, nil, nil, true)
					return {
						message = localize('dhsgherrorjfjdfoi'),
					}
				end
			end
			for _, v in ipairs(G.hand.cards) do
				if v:is_suit("Hearts") or v:is_suit("Diamonds") then
					SMODS.destroy_cards(card, nil, nil, true)
					return {
						message = localize('dhsgherrorjfjdfoi'),
					}
				end
			end
			return {
                xmult = card.ability.extra.xmult
            }
        end
    end,
	pools = { zero_Glitch = true }
}

SMODS.Joker {
    key = "damocles",
	atlas = "zero_jokers",
    pos = { x = 9, y = 7 },
    rarity = 3,
    blueprint_compat = true,
    cost = 8,
	unlocked = true,
	config = { extra = { active = false, cards = 2 }},
	loc_vars = function(self, info_queue, card)
		local key = "j_zero_damocles"
		if card.ability.extra.active == true then
			key = "j_zero_damocles_active"
		end
		return { vars = { card.ability.extra.cards},
		key = key, set = 'Joker' }
    end,
	zero_usable = true,
	zero_no_recharge = true,
	can_use = function(self, card)
		return not card.ability.extra.active
	end,
	use = function(self, card, area, copier)
		card.ability.extra.active = true
		card.ability.eternal = true
		SMODS.calculate_effect({
			message = localize('k_plus_blessing_ex'),
			colour = G.C.BLUE
		}, card)
		delay(1)
		ease_hands_played(-G.GAME.current_round.hands_left + 1)
		SMODS.calculate_effect({
			message = localize('k_plus_curse_ex'),
			colour = G.C.RED
		}, card)
		delay(0.4)
		draw_card(G.play, G.consumeables, nil, 'up', nil, card)
		G.consumeables.config.card_limit = G.consumeables.config.card_limit + 1
		change_shop_size(card.ability.extra.cards)
		if G.shop_jokers and G.shop_jokers.cards then
			G.shop_jokers.cards[#G.shop_jokers.cards].cost = 0
			G.shop_jokers.cards[#G.shop_jokers.cards-1].cost = 0
		end
		G.GAME.round_resets.hands = G.GAME.round_resets.hands - 1e6
	end,
	remove_from_deck = function(self, card, from_debuff)
		if card.ability.extra.active == true then
			G.consumeables.config.card_limit = G.consumeables.config.card_limit - 1
			G.GAME.round_resets.hands = G.GAME.round_resets.hands + 1e6
			change_shop_size(-card.ability.extra.cards)
		end
	end,
    calculate = function(self, card, context)
		if ( context.starting_shop or context.reroll_shop ) and card.ability.extra.active == true then
			local to_discount = card.ability.extra.cards
			local i = 0
			while to_discount > 0 and i < #G.shop_jokers.cards do
				local idx = #G.shop_jokers.cards - i
				if G.shop_jokers.cards[idx].cost > 0 then
				G.shop_jokers.cards[idx].cost = 0
				to_discount = to_discount - 1
				end
			i = i + 1
			end
		end
    end
}

SMODS.Joker {
    key = "crux",
	atlas = "zero_jokers",
    pos = { x = 4, y = 7 },
    rarity = 2,
    blueprint_compat = true,
    cost = 6,
	unlocked = true,
    calculate = function(self, card, context)
		if context.ending_shop and G.consumeables.cards[1] then
            local to_transform = pseudorandom_element(G.consumeables.cards, 'crux')
			G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.4,
				func = function()
					play_sound('tarot1')
					card:juice_up(0.3, 0.5)
					return true
				end
			}))
			G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.15,
				func = function()
					to_transform:flip()
					play_sound('card1')
					to_transform:juice_up(0.3, 0.3)
					return true
				end
			}))
			delay(0.2)
			local _handname, _played, _order = 'High Card', -1, 100
			for k, v in pairs(G.GAME.hands) do
				if v.played > _played or (v.played == _played and _order > v.order) then
					_played = v.played
					_handname = k
				end
			end
			local planettocreate
			for k, v in pairs(G.P_CENTER_POOLS.Planet) do
				if v.config.hand_type == _handname then
					planettocreate = v.key
				end
			end
			local planet
			G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.1,
				func = function()
					planet = create_card('Planet', nil, nil, nil, nil, false, planettocreate)
					copy_card( planet, to_transform )
					planet:remove()
					return true
				end
			}))
			G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.15,
				func = function()
					to_transform:flip()
					play_sound('tarot2', nil, 0.6)
					to_transform:juice_up(0.3, 0.3)
					return true
				end
			}))
			return {
				message = localize('k_transformed_ex'),
			}
        end
    end
}

SMODS.Joker {
    key = "h_poke",
	atlas = "zero_jokers",
    pos = { x = 8, y = 7 },
	pixel_size = { w = 71, h = 95},
	display_size = { w = 71 * 1.2, h = 95 * 1.2 },
    rarity = 2,
    blueprint_compat = true,
    cost = 6,
	unlocked = true,
	config = { extra = { consumable = {} }},
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = G.P_CENTERS[card.ability.extra.consumable[2]]
	end,
	set_ability = function(self, card, initial, delay_sprites)
		if G.jokers then
			local randomcons = pseudorandom_element(G.P_CENTER_POOLS.Consumeables, pseudoseed('h_poke'))
			card.ability.extra.consumable = {randomcons.set, randomcons.key}
		end
	end,
    calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
            G.E_MANAGER:add_event(Event({
                trigger = 'before',
                delay = 0.0,
                func = function()
				SMODS.add_card({ key = card.ability.extra.consumable[2] })
				G.GAME.consumeable_buffer = 0
                return true
                end
            }))
			local random_sound_effs = {
				"button",
				"cancel",
				"card1",
				"card3",
				"cardFan2",
				"cardSlide1",
				"cardSlide2",
				"chips1",
				"chips2",
				"coin1",
				"coin2",
				"coin3",
				"coin4",
				"coin5",
				"coin6",
				"coin7",
				"crumple1",
				"crumple2",
				"crumple3",
				"crumple4",
				"crumple5",
				"crumpleLong1",
				"crumpleLong2",
				"crumpleLong2",
				"foil1",
				"foil2",
				"generic1",
				"glass1",
				"glass2",
				"glass3",
				"glass4",
				"glass5",
				"glass6",
				"gold_seal",
				"gong",
				"highlight1",
				"highlight2",
				"holo1",
				"magic_crumple",
				"magic_crumple2",
				"magic_crumple3",
				"multhit1",
				"multhit2",
				"negative",
				"other1",
				"paper1",
				"polychrome1",
				"slice1",
				"tarot1",
				"tarot2",
				"timpani",
				"whoosh",
				"whoosh1",
				"whoosh2",
				"zero_galasfx"
			}
			return { message = localize('kkshafjkh'), colour = G.C.SECONDARY_SET[card.ability.extra.consumable[1]], sound = pseudorandom_element(random_sound_effs) }
		end
    end,
	pools = { zero_Glitch = true },
}

SMODS.Joker {
    key = "strange_seeds",
	atlas = "zero_jokers",
    pos = { x = 0, y = 8 },
    rarity = 2,
    blueprint_compat = false,
    eternal_compat = false,
    cost = 5,
	unlocked = true,
	config = { extra = { bloom_rounds = 0, total_rounds = 6 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.total_rounds, card.ability.extra.bloom_rounds } }
	end,
    calculate = function(self, card, context)
		if (context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint) or context.forcetrigger then
            card.ability.extra.bloom_rounds = card.ability.extra.bloom_rounds + 1
			if card.ability.extra.bloom_rounds >= card.ability.extra.total_rounds - 1 then
                local eval = function(card) return not card.REMOVED end
                juice_card_until(card, eval, true)
            end
            if card.ability.extra.bloom_rounds >= card.ability.extra.total_rounds then
				local plants = {}
				for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
					if v.zero_plant and (not next(SMODS.find_card(v.key, true)) or next(SMODS.find_card(j_ring_master))) then
						plants[#plants + 1] = v.key
					end
				end
				G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.4,
				func = function()
				local magic_plant = SMODS.add_card({ set = 'Joker', key = pseudorandom_element(plants, "strange_seeds")})
				if card.edition then
				magic_plant:set_edition(card.edition,true)
				end
				card:juice_up(0.3, 0.5)
				return true
				end}))
				SMODS.destroy_cards(card, nil, nil, true)
            end
            return {
                message = (card.ability.extra.bloom_rounds < card.ability.extra.total_rounds) and
                    (card.ability.extra.bloom_rounds .. '/' .. card.ability.extra.total_rounds) or
                    localize('k_bloom_ex'),
                colour = G.C.GREEN
            }
        end
    end
}

SMODS.Joker {
    key = "fabled_rose_of_isola",
	atlas = "zero_jokers",
    pos = { x = 1, y = 8 },
    rarity = 2,
    blueprint_compat = false,
    cost = 100,
	unlocked = true,
	config = { extra = { price = 5 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.price } }
	end,
    calculate = function(self, card, context)
		if (context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint) or context.forcetrigger then
            card.ability.extra_value = card.ability.extra_value + card.ability.extra.price
            card:set_cost()
            return {
                message = localize('k_val_up'),
                colour = G.C.GREEN
            }
        end
    end,
	in_pool = function(self)
		return false
	end,
	zero_plant = true
}

SMODS.Joker {
    key = "magic_tree_of_fragrance",
	atlas = "zero_jokers",
    pos = { x = 2, y = 8 },
    rarity = 2,
    blueprint_compat = true,
    cost = 5,
	unlocked = true,
	config = { extra = { odds = 4 } },
	loc_vars = function(self, info_queue, card)
		local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_magic_tree_of_fragrance')
		return { vars = { denominator, numerator } }
	end,
    calculate = function(self, card, context)
		if context.reroll_shop and SMODS.pseudorandom_probability(card, 'magic_tree_of_fragrance', 1, card.ability.extra.odds, 'zero_magic_tree_of_fragrance') then
            G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.4,
				func = function()
				local rare = SMODS.add_card({ set = 'Joker', rarity = 3, area = G.shop_jokers})
				create_shop_card_ui(rare,rare.ability.set,G.shop_jokers)
				card:juice_up(0.3, 0.5)
				return true
			end}))
			return {
                message = localize('k_plus_shop_ex'),
                colour = G.C.GREEN
            }
        end
    end,
	in_pool = function(self)
		return false
	end,
	zero_plant = true
}

SMODS.Joker {
    key = "golden_berries_of_wealth",
	atlas = "zero_jokers",
    pos = { x = 3, y = 8 },
    rarity = 2,
    blueprint_compat = true,
    cost = 5,
	unlocked = true,
	config = { extra = { xvalue = 2 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.xvalue } }
	end,
    calculate = function(self, card, context)
		if context.forcetrigger or context.joker_main then
            local target = pseudorandom_element(G.jokers.cards, "golden_berries_of_wealth")
			if not target then return end
			if target.set_cost then
				target.ability.extra_value = target.sell_cost * card.ability.extra.xvalue - math.floor(target.config.center.cost / 2)
				target:set_cost()
			end
			return {
                message = "X" .. card.ability.extra.xvalue .. " " .. localize('k_sell_value'),
                colour = G.C.GREEN,
				message_card = target,
				card = card
            }
		end
    end,
	in_pool = function(self)
		return false
	end,
	zero_plant = true
}

SMODS.Joker {
    key = "rose_of_joy",
	atlas = "zero_jokers",
    pos = { x = 4, y = 8 },
    rarity = 2,
    blueprint_compat = true,
    cost = 5,
	unlocked = true,
    calculate = function(self, card, context)
		if context.selling_card and context.card.ability.set == 'Joker' and context.card ~= card and G.STATE == G.STATES.SHOP and G.shop_jokers and G.shop_jokers.cards then
			for i = 1,2 do
				G.E_MANAGER:add_event(Event({
					trigger = 'after',
					delay = 0.4,
					func = function()
					if not (G.shop_jokers and G.shop_jokers.cards) then return true end
					local shop_card = SMODS.add_card({set = pseudorandom_element({'Joker','Consumeables'},"rose_of_joy"), area = G.shop_jokers})
					create_shop_card_ui(shop_card,shop_card.ability.set,G.shop_jokers)
					card:juice_up(0.3, 0.5)
					return true
				end}))
			end
			return {
                message = localize('k_plus_shop_ex'),
                colour = G.C.GREEN
            }
		end
    end,
	in_pool = function(self)
		return false
	end,
	zero_plant = true
}

SMODS.Joker {
    key = "fruit_of_life",
	atlas = "zero_jokers",
    pos = { x = 5, y = 8 },
    rarity = 2,
    blueprint_compat = false,
    cost = 8,
	pools = { Food = true },
	unlocked = true,
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
		info_queue[#info_queue + 1] = G.P_CENTERS.j_zero_strange_seeds
		return { key = "j_zero_fruit_of_life" .. ((card.edition and card.edition.key and card.edition.key == "e_negative" and "_negative") or ""), set = 'Joker' }
	end,
    calculate = function(self, card, context)
		if context.selling_self then
			local negaseeds
			G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.4,
				func = function()
				negaseeds = SMODS.add_card({set = 'Joker', area = G.jokers, key = "j_zero_strange_seeds", edition = "e_negative"})
				return true
			end}))
			G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.4,
				func = function()
				negaseeds.ability.extra.total_rounds = 2
				if card.edition and card.edition.key and card.edition.key == "e_negative" then
					G.jokers.config.card_limit = G.jokers.config.card_limit + 1
				end
				return true
			end}))
		end
    end,
	in_pool = function(self)
		return false
	end,
	zero_plant = true
}

SMODS.Joker {
    key = "flower_of_knowledge",
	atlas = "zero_jokers",
    pos = { x = 6, y = 8 },
    rarity = 2,
    blueprint_compat = false,
    cost = 5,
	unlocked = true,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and not G.GAME.modifiers.no_interest then
			local over_cap = math.floor(G.GAME.dollars / 5) - G.GAME.interest_cap / 5
			if over_cap > 0 then
				card.ability.extra_value = card.ability.extra_value + G.GAME.interest_amount * over_cap
				card:set_cost()
				return {
					message = localize('k_val_up'),
					colour = G.C.MONEY
				}
			end
		end
	end,
	in_pool = function(self)
		return false
	end,
	zero_plant = true
}

SMODS.Joker {
    key = "croque_madame",
	atlas = "zero_jokers",
    pos = { x = 6, y = 1 },
    rarity = 1,
    blueprint_compat = false,
	eternal_compat = false,
    cost = 3,
	pools = { Food = true },
	unlocked = true,
    calculate = function(self, card, context)
        if context.end_of_round and context.main_eval and not context.blueprint then
			for i = 1, #G.jokers.cards do
                if G.jokers.cards[i] == card then other_joker = G.jokers.cards[i + 1] end
            end
			if other_joker and other_joker.config.center.cost then
				SMODS.destroy_cards(card, nil, nil, true)
				return {
					dollars = (card.sell_cost + other_joker.sell_cost) * 2,
				}
			end
		end
    end,
	pronouns = "she_her"
}

SMODS.Joker {
	key = "lip_balm",
	pos = { x = 7, y = 1 },
	atlas = "zero_jokers",
	rarity = 1,
	cost = 4,
	pools = { Food = true },
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = false,
	config = { extra = { rounds = 6 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.rounds } }
	end,
	calculate = function(self, card, context)
        if context.end_of_round and context.main_eval and not context.blueprint then
			card.ability.extra.rounds = card.ability.extra.rounds - 1
			if card.ability.extra.rounds == 0 then
				SMODS.destroy_cards(card, nil, nil, true)
			end
			return {
                message = "" .. card.ability.extra.rounds,
            }
		end
    end,
}

SMODS.Joker {
	key = "red_sketch",
	pos = { x = 2, y = 9 },
	atlas = "zero_jokers",
	rarity = 3,
	cost = 12,
	unlocked = true,
	blueprint_compat = true,
	loc_vars = function(self, info_queue, card)
		local main_end
		if card.area and card.area == G.jokers then
			local other_joker
			if G.jokers.cards[#G.jokers.cards] ~= card then
				other_joker = G.jokers.cards[#G.jokers.cards]
			end
			local compatible = other_joker and other_joker ~= card and other_joker.config.center.blueprint_compat
			main_end = {
				{
					n = G.UIT.C,
					config = { align = "bm", minh = 0.4 },
					nodes = {
						{
							n = G.UIT.C,
							config = { ref_table = card, align = "m", colour = compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8) or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8), r = 0.05, padding = 0.06 },
							nodes = {
								{ n = G.UIT.T, config = { text = ' ' .. localize('k_' .. (compatible and 'compatible' or 'incompatible')) .. ' ', colour = G.C.UI.TEXT_LIGHT, scale = 0.32 * 0.8 } },
							}
						}
					}
				}
			}
		end
		return {main_end = main_end}
	end,
	calculate = function(self, card, context)
		local other_joker = card.area and card.area == G.jokers and G.jokers.cards[#G.jokers.cards]
		if other_joker and other_joker ~= card then
			if context.zero_sketches then
				table.insert(context.zero_sketches, other_joker)
				return
			end
			if context.selling_self or context.buying_self then
				local effects = {}
				for _, v in ipairs(G.consumeables.cards) do
					local copied = SMODS.blueprint_effect(v, other_joker, context)
					if copied then
						copied.message_card = v
						effects[#effects + 1] = copied
					end
				end
				if #effects > 0 then
					return SMODS.merge_effects(effects)
				end
			end
		end
		if context.end_of_round and context.main_eval and not context.blueprint then
			context.zero_sketch_erased = {}
			for _, v in ipairs(G.consumeables.cards) do
				table.insert(context.zero_sketch_erased, v)
			end
		end
    end,
}

local zero_sketch_calculate_joker = Card.calculate_joker
function Card:calculate_joker(context)
	local ret, post = zero_sketch_calculate_joker(self, context)
	if not G.consumeables or self.area ~= G.consumeables or self.debuff or context.selling_self or context.buying_self
		or not next(SMODS.find_card('j_zero_red_sketch')) then
		return ret, post
	end
	local sketches = {}
	for _, joker in ipairs(G.jokers.cards) do
		joker:calculate_joker({ zero_sketches = sketches })
	end
	local effects = { ret }
	for _, other_joker in ipairs(sketches) do
		effects[#effects + 1] = SMODS.blueprint_effect(self, other_joker, context)
	end
	if #effects > 0 then
		return SMODS.merge_effects(effects), post
	end
	return ret, post
end

local zero_sketch_calculate_context = SMODS.calculate_context
function SMODS.calculate_context(context, ...)
	local ret = zero_sketch_calculate_context(context, ...)
	local erased = context.zero_sketch_erased
	if erased then
		context.zero_sketch_erased = nil
		SMODS.destroy_cards(erased)
	end
	return ret
end

SMODS.Joker {
    key = "q_triangle",
	atlas = "zero_jokers",
    pos = { x = 6, y = 7 },
    rarity = 3,
    blueprint_compat = false,
    cost = 8,
	unlocked = true,
	zero_usable = true,
	zero_no_recharge = true,
	zero_stay_in_area = true,
	config = {
		immutable = {
			stored_jokers = {}
		}
	},
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = { key = 'zero_q_triangle_storage', set = 'Other', specific_vars = {#card.ability.immutable.stored_jokers} }
    end,
	can_use = function(self, card)
		if #card.ability.immutable.stored_jokers > 0 and ((#G.jokers.cards + G.GAME.joker_buffer < G.jokers.config.card_limit) or (card.ability.immutable.stored_jokers[#card.ability.immutable.stored_jokers].edition and card.ability.immutable.stored_jokers[#card.ability.immutable.stored_jokers].edition.key == "e_negative")) then
			return true
		end
	end,
	use = function(self, card, area, copier)
		G.GAME.joker_buffer = G.GAME.joker_buffer + 1
		G.E_MANAGER:add_event(Event({func = function()
			G.GAME.joker_buffer = 0
			local returned_card = SMODS.add_card({ set = 'Joker'})
			copy_card(card.ability.immutable.stored_jokers[#card.ability.immutable.stored_jokers], returned_card)
			card.ability.immutable.stored_jokers[#card.ability.immutable.stored_jokers] = nil
		return true end }))
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
	end,
    calculate = function(self, card, context)
		if context.zero_moved or context.card_added then
			local found = false
			for k,v in ipairs(G.jokers.cards) do
				if found == true then
					if v.config.center.key ~= "j_zero_q_triangle" and not v.zero_q_absorbing then
						v.zero_q_absorbing = true
						G.GAME.joker_buffer = G.GAME.joker_buffer - 1
						G.E_MANAGER:add_event(Event({func = function()
							G.GAME.joker_buffer = 0
							if v.removed or v.REMOVED or v.area ~= G.jokers or not card.ability or not card.ability.immutable then
								v.zero_q_absorbing = nil
								return true
							end

							local copied_card = copy_card(v)
							copied_card.T.x = -1000
							copied_card.T.y = -1000
							copied_card.VT.x = -1000
							copied_card.VT.y = -1000

							card.ability.immutable.stored_jokers[#card.ability.immutable.stored_jokers + 1] = copied_card

							card:juice_up(0.8, 0.8)
							v:remove()
						return true end }))
					end
				elseif v == card then
					found = true
				end
			end
        end
    end,
	pools = { zero_Glitch = true },
	pronouns = "empty"
}

SMODS.Joker {
    key = "sharps_bin",
	atlas = "zero_jokers",
    pos = { x = 6, y = 4 },
    rarity = 2,
    blueprint_compat = true,
	perishable_compat = false,
    cost = 6,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'shatter' and #args.shattered >= 2
	end,
	config = {
		extra = { xmult = 1, xmult_mod = 0.5}
	},
	loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_glass
        return { vars = { card.ability.extra.xmult_mod, card.ability.extra.xmult } }
    end,
    calculate = function(self, card, context)
        if context.remove_playing_cards and not context.blueprint then
            local glass = 0
            for _, removed_card in ipairs(context.removed) do
                if SMODS.has_enhancement(removed_card, "m_glass") then glass = glass + 1 end
            end
            if glass > 0 then
                card.ability.extra.xmult = card.ability.extra.xmult + glass * card.ability.extra.xmult_mod
                return { message = localize { type = 'variable', key = 'a_xmult', vars = { card.ability.extra.xmult } } }
            end
        end
		if context.playing_card_added and context.cards then
			local glass = 0
			for _, v in pairs(context.cards) do
				if SMODS.has_enhancement(v, "m_glass") then glass = glass + 1 end
			end
			if glass > 0 then
                card.ability.extra.xmult = card.ability.extra.xmult + glass * card.ability.extra.xmult_mod
                return { message = localize { type = 'variable', key = 'a_xmult', vars = { card.ability.extra.xmult } } }
            end
		end
		if context.setting_ability and (G.P_CENTERS[context.new].key == "m_glass" or G.P_CENTERS[context.old].key == "m_glass") then
			card.ability.extra.xmult = card.ability.extra.xmult + card.ability.extra.xmult_mod
            return { message = localize { type = 'variable', key = 'a_xmult', vars = { card.ability.extra.xmult } } }
		end
        if context.joker_main then
            return {
                xmult = card.ability.extra.xmult
            }
        end
    end,
    enhancement_gate = "m_glass",
}

SMODS.Joker {
    key = "3trainerpoke",
	atlas = "zero_jokers",
    pos = { x = 6, y = 6 },
    rarity = 3,
    blueprint_compat = true,
    cost = 6,
	unlocked = true,
	loc_vars = function(self, info_queue, card)
		local main_end
		if card.area and card.area == G.jokers then
			local other_joker
			for i = 1, #G.jokers.cards do
				if G.jokers.cards[i] == card then other_joker = G.jokers.cards[i + 1] end
			end
			local compatible = other_joker and other_joker ~= card and zero_value_compatible( other_joker.ability, other_joker.config.center.config )
			main_end = {
				{
					n = G.UIT.C,
					config = { align = "bm", minh = 0.4 },
					nodes = {
						{
							n = G.UIT.C,
							config = { ref_table = card, align = "m", colour = compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8) or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8), r = 0.05, padding = 0.06 },
							nodes = {
								{ n = G.UIT.T, config = { text = ' ' .. localize('k_' .. (compatible and 'compatible' or 'incompatible')) .. ' ', colour = G.C.UI.TEXT_LIGHT, scale = 0.32 * 0.8 } },
							}
						}
					}
				}
			}
		end
		return {main_end = main_end}
	end,
    calculate = function(self, card, context)
		if context.end_of_round and context.main_eval then
			local other_joker = nil
			for i = 1, #G.jokers.cards do
				if G.jokers.cards[i] == card then other_joker = G.jokers.cards[i + 1] end
			end
			if other_joker and other_joker.ability and other_joker.config.center.config and zero_value_compatible( other_joker.ability, other_joker.config.center.config ) then
				local multiply = 1 + ((pseudorandom("3trainerpoke") * 0.8) - 0.4)
				other_joker.ability = zero_value_multiplier(other_joker.ability, other_joker.config.center.config, multiply)
				return {
					message = localize('yghdsuvjdijf'),
					card = card
				}
			end
		end
    end,
	pools = { zero_Glitch = true }
}

--this joker works in a bit of a wonky way due to Balatro's limitations
--when it comes to moving cards around in the middle of scoring
SMODS.Joker {
	key = "portrait_dragee",
	pos = {x = 8, y = 6},
	atlas = "zero_jokers",
	rarity = 3,
	cost = 8,
	unlocked = true,
	blueprint_compat = true,
	demicoloncompat = false,
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue+1] = G.P_CENTERS.m_zero_sunsteel
	end,
	calculate = function(self, card, context)
		G.dragee_sunsteels = G.dragee_sunsteels or {}
		if context.before and not context.blueprint then
			G.dragee_sunsteels = {}
			for k, v in pairs(G.deck.cards) do
				if SMODS.has_enhancement(v, "m_zero_sunsteel") then
					G.dragee_sunsteels[#G.dragee_sunsteels + 1] = v
				end
			end
		end
		if context.individual and context.cardarea == G.play and not context.end_of_round and (SMODS.has_enhancement(context.other_card, "m_zero_sunsteel") or context.other_card:is_suit("Hearts")) and #G.dragee_sunsteels > 0 then
			local randomdraw, index = pseudorandom_element(G.dragee_sunsteels, "portrait_dragee")
			table.remove(G.dragee_sunsteels, index)
			if randomdraw.area == G.deck then
				local from_x, from_y = randomdraw.VT.x, randomdraw.VT.y
				G.deck:remove_card(randomdraw)
				G.hand:emplace(randomdraw)
				randomdraw.states.visible = false
				randomdraw.zero_dragee_pending = true
				G.hand:align_cards()
				local speaker = context.blueprint_card or card
				return {
					func = function()
						G.E_MANAGER:add_event(Event({
							trigger = 'before',
							delay = 0.5,
							func = function()
								randomdraw.zero_dragee_pending = nil
								randomdraw.VT.x, randomdraw.VT.y = from_x, from_y
								randomdraw.states.visible = true
								G.hand:align_cards()
								play_sound('card1', 0.9, 0.6)
								card_eval_status_text(speaker, 'extra', nil, nil, nil, {
									message = localize('k_draw_ex'),
									colour = G.ARGS.LOC_COLOURS.diamonds,
									instant = true
								})
								return true
							end
						}))
					end
				}
			end
		end
		if context.after and not context.blueprint then
			G.dragee_sunsteels = {}
		end
	end,
	enhancement_gate = "m_zero_sunsteel",
	pronouns = "she_her"
}

SMODS.Joker {
	key = "portrait_lunchalot",
	pos = {x = 9, y = 6},
	atlas = "zero_jokers",
	rarity = 3,
	cost = 5,
	unlocked = true,
	blueprint_compat = true,
	demicoloncompat = false,
	calculate = function(self, card, context)
		if context.repetition and context.cardarea == G.play and (SMODS.get_enhancements(context.other_card)["m_steel"] == true or SMODS.get_enhancements(context.other_card)["m_gold"] == true) then
            return {
                message = localize('k_again_ex'),
                repetitions = 2,
                card = card
            }
        elseif context.repetition and context.cardarea == G.hand and (SMODS.get_enhancements(context.other_card)["m_steel"] == true or SMODS.get_enhancements(context.other_card)["m_gold"] == true) then
            return {
                message = localize('k_again_ex'),
                repetitions = 1,
                card = card
            }
        end
	end,
	in_pool = function(self)
		for k,v in ipairs(G.playing_cards or {}) do
			if SMODS.has_enhancement(v,"m_gold") or SMODS.has_enhancement(v,"m_steel") then
				return true
			end
		end
	end,
	pronouns = "he_him"
}

SMODS.Joker {
	key = "found_a_star",
	pos = {x = 5, y = 9},
	atlas = "zero_jokers",
	rarity = 1,
	cost = 1,
	unlocked = true,
	blueprint_compat = false,
	demicoloncompat = false,
	config = {
		extra = { placed = nil, suit = 'zero_Brights' }
	},
	loc_vars = function(self, info_queue, card)
        return { vars = { localize(card.ability.extra.suit, 'suits_singular'), localize(card.ability.extra.suit, 'suits_plural'), colours = {G.C.SUITS[card.ability.extra.suit] } } }
    end,
	calculate = function(self, card, context)
		if context.blueprint or context.check_enhancement then return end
		if card.ability.extra.placed then
			local exists = false
			for k, v in pairs(G.playing_cards) do
				if v.sort_id == card.ability.extra.placed then
					exists = true
					break
				end
			end
			if not exists then
				card.ability.extra.placed = nil
			end
		end
		if not card.ability.extra.placed then
			local nonbrights = {}
			for k, v in pairs(G.playing_cards) do
				if v:is_suit(card.ability.extra.suit) == false then
					nonbrights[#nonbrights + 1] = v
				end
			end
			if #nonbrights > 0 then
				card.ability.extra.placed = pseudorandom_element(nonbrights, "found_a_star").sort_id
			end
		end
		if context.individual and context.cardarea == G.play and card.ability.extra.placed and card.ability.extra.placed == context.other_card.sort_id then
            card.ability.extra.placed = nil
			local found = context.other_card
			G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.15,func = function() found:flip();play_sound('card1');found:juice_up(0.3, 0.3);return true end }))
			G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.1,func = function() found:change_suit(card.ability.extra.suit);return true end }))
			G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.15,func = function() found:flip();play_sound('tarot2', nil, 0.6);found:juice_up(0.3, 0.3);return true end }))
			return {
                message = localize('k_stage_clear_upper'),
				sound = "zero_hoshisaga_chirin",
				colour = G.C.SECONDARY_SET.Enhanced
            }
        end
	end
}

SMODS.Joker {
	key = "obsessive_elementation",
	pos = {x = 1, y = 0},
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 7,
	unlocked = true,
	blueprint_compat = true,
	demicoloncompat = false,
	config = {
		extra = { odds = 5 },
		immutable = {
			conversion = {Hearts = "c_zero_fire",
				Spades = "c_zero_earth",
				Clubs = "c_zero_water",
				Diamonds = "c_zero_air",
				zero_Brights = "c_zero_cosmos"}
		}
	},
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = {set = "Other", key = 'zero_base_elements_reminder'}
		local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_obsessive_elementation')
		return { vars = { numerator, denominator } }
    end,
	calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and SMODS.has_no_suit(context.other_card) == false and card.ability.immutable.conversion[context.other_card.base.suit] and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit and SMODS.pseudorandom_probability(card, 'obsessive_elementation', 1, card.ability.extra.odds, 'zero_obsessive_elementation') then
			local _suit = context.other_card.base.suit
			return {
				message = localize('k_plus_elemental'),
				colour = G.C.SECONDARY_SET.Elemental,
				card = card,
				message_card = card,
				func = function()
					G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
					G.E_MANAGER:add_event(Event({
						func = function()
							if G.consumeables.config.card_limit > #G.consumeables.cards then
								play_sound('timpani')
								SMODS.add_card({ set = 'Elemental', key = card.ability.immutable.conversion[_suit] })
								card:juice_up(0.3, 0.5)
								G.GAME.consumeable_buffer = 0
							end
							return true
						end
					}))
				end
			}
		end
	end,
	pronouns = "he_him"
}

SMODS.Joker {
    key = "e",
	atlas = "zero_jokers",
    pos = { x = 0, y = 5 },
	soul_pos = { x = 1, y = 5 },
    rarity = 3,
    blueprint_compat = true,
    cost = 9,
	unlocked = true,
	config = { extra = { frames = 0, soul_sprite = 1, suit = "", xmult = 1, xmult_mod = 0.05 } },
	loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.xmult_mod, card.ability.extra.xmult } }
    end,
	update = function(self, card)
		card.ability.extra.frames = math.ceil(card.ability.extra.frames) + 1
		if card.ability.extra.frames % 40 == 0 then
			card.ability.extra.frames = 0
			card.ability.extra.soul_sprite = math.ceil(card.ability.extra.soul_sprite) + 1
			if card.ability.extra.soul_sprite > 3 or card.ability.extra.soul_sprite < 1 then
				card.ability.extra.soul_sprite = 1
			end
			card.children.floating_sprite:set_sprite_pos({x= card.ability.extra.soul_sprite, y=5})
		end
	end,
	add_to_deck = function(self, card, from_debuff)
		local non_suitless = {}
		for k, v in pairs(G.playing_cards) do
			if SMODS.has_no_suit(v) == false and (not v.ability or not v.ability.name or v.ability.name  ~= "Suit Yourself Card") then
				non_suitless[#non_suitless + 1] = v
			end
		end
		if #non_suitless > 0 then
			card.ability.extra.suit = pseudorandom_element(non_suitless, "e").base.suit
		end
	end,
	calculate = function(self, card, context)
		if (context.individual and context.cardarea == G.play and context.other_card:is_suit(card.ability.extra.suit) and not context.blueprint) or context.forcetrigger then
			card.ability.extra.xmult = card.ability.extra.xmult + card.ability.extra.xmult_mod
            return { message = localize { type = 'variable', key = 'a_xmult', vars = { card.ability.extra.xmult } }, card = card, message_card = card }
		end
		if context.joker_main then
            return {
                xmult = card.ability.extra.xmult
            }
        end
		if context.end_of_round and context.main_eval and not context.blueprint then
			local non_suitless = {}
			for k, v in pairs(G.playing_cards) do
				if SMODS.has_no_suit(v) == false and (not v.ability or not v.ability.name or v.ability.name ~= "Suit Yourself Card") then
					non_suitless[#non_suitless + 1] = v
				end
			end
			if #non_suitless > 0 then
				card.ability.extra.suit = pseudorandom_element(non_suitless, "e").base.suit
			end
		end
	end,
	pronouns = "it_they_thon"
}

SMODS.Joker {
	key = "time_walk",
	pos = {x = 0, y = 0},
	atlas = "zero_jokers_2",
	rarity = 3,
	cost = 8,
	no_pool_flag = 'zero_time_walked',
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'ante_up' and args.ante >= 10
	end,
	blueprint_compat = false,
	demicoloncompat = false,
	eternal_compat = false,
	config = { extra = { money = 0, target = 30 } },
	loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.target, card.ability.extra.money } }
    end,
	add_to_deck = function(self, card, from_debuff)
		card.zero_time_walk_dollars = G.GAME.dollars
		G.GAME.pool_flags.zero_time_walked = true
	end,
	update = function(self, card)
		if card.area ~= G.jokers then return end
		local last = card.zero_time_walk_dollars
		card.zero_time_walk_dollars = G.GAME.dollars
		if last and last < G.GAME.dollars then
			card.ability.extra.money = card.ability.extra.money + G.GAME.dollars - last
			if card.ability.extra.money >= card.ability.extra.target then
				card.ability.extra.money = 0
				SMODS.destroy_cards(card, nil, nil, true)
			end
		end
	end
}

SMODS.Joker {
	key = "dazzles",
	pos = {x = 2, y = 0},
	atlas = "zero_jokers_2",
	rarity = 1,
	cost = 3,
	unlocked = true,
	blueprint_compat = true,
	demicoloncompat = false,
	config = {
		extra = { mult = 4, times = 3, count = 0},
	},
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.mult, card.ability.extra.times, card.ability.extra.times == 1 and " is" or "s are" } }
    end,
	calculate = function(self, card, context)
        if (context.individual and context.cardarea == G.play) or context.forcetrigger then
			card.ability.extra.count = card.ability.extra.count + 1
			if card.ability.extra.count >= card.ability.extra.times then
				card.ability.extra.count = 0
				card.ability.extra.times = pseudorandom_element( {1,2,3,6}, "dazzles" )
				return {
					mult = card.ability.extra.mult
				}
			end
		end
	end,
	pronouns = "they_them" -- :)
}

SMODS.Joker {
	key = "rewards_card",
	pos = {x = 4, y = 0},
	atlas = "zero_jokers_2",
	rarity = 3,
	cost = 8,
	unlocked = false,
	blueprint_compat = true,
	demicoloncompat = false,
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue+1] ={key = 'gold_sticker', set = 'Other'}
		local gold_sticker_count = 0
		for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
			if get_joker_win_sticker(v, true) >= 8 then
				gold_sticker_count = gold_sticker_count + 1
			end
		end
		return { vars = { gold_sticker_count } }
    end,
	calculate = function(self, card, context)
		local holder = context.blueprint_card or card
		if context.initial_scoring_step then
			local validtargets = {}
			for _, w in ipairs({G.jokers.cards, context.scoring_hand}) do
				for _, v in ipairs(w) do
					if v.config.center.key ~= "j_zero_rewards_card" and not v.debuff then
						validtargets[#validtargets + 1] = v
					end
				end
			end
			holder.zero_rewards = {}
			if #validtargets > 0 then
				for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
					if get_joker_win_sticker(v, true) >= 8 then
						local target = pseudorandom_element(validtargets, pseudoseed('rewards_card'))
						holder.zero_rewards[target] = (holder.zero_rewards[target] or 0) + 1
					end
				end
			end
		end
		if context.after then
			holder.zero_rewards = nil
		end
		local retriggers = holder.zero_rewards and context.other_card and holder.zero_rewards[context.other_card]
		if retriggers and ((context.repetition and context.cardarea == G.play) or (context.retrigger_joker_check and not context.retrigger_joker)) then
			if context.retrigger_joker_check then
				holder.zero_rewards[context.other_card] = nil
			end
			return {
				message = localize("k_again_ex"),
				repetitions = retriggers,
				card = holder
			}
		end
	end,
	in_pool = function(self)
		for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
			if get_joker_win_sticker(v, true) >= 8 then
				return true
			end
		end
		return false
	end,
	check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
			if get_joker_win_sticker(v, true) >= 8 then
				return true
			end
		end
		return false
    end
}

SMODS.Joker {
	key = "paragon_rod",
	pos = {x = 5, y = 0},
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 3,
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = false,
	demicoloncompat = false,
	zero_usable = true,
	zero_no_recharge = true,
	config = { extra = { active = false } },
	calculate = function(self, card, context)
        if context.after and not context.blueprint and card.ability.extra.active then
			local weaker_crafted_joker = zero_craft(G.play.cards, nil, -5)
			if weaker_crafted_joker then
				G.E_MANAGER:add_event(Event({
				trigger = 'before',
				func = (function()
					SMODS.add_card {
						set = 'Joker',
						key = weaker_crafted_joker
					}
				return true end)}))
				SMODS.destroy_cards(G.play.cards)
				SMODS.destroy_cards(card)
			end
		end
	end,
	can_use = function(self, card)
		return true
	end,
	use = function(self, card, area, copier)
		card.ability.extra.active = not card.ability.extra.active
		G.E_MANAGER:add_event(Event({
			trigger = 'after',
			delay = 0.4,
			func = (function()
				play_sound('tarot1')
				card:juice_up(0.3, 0.5)
			return true end)}))
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
		local eval = function(card) return card.ability.extra.active end
		juice_card_until(card, eval, true)
	end,
}

SMODS.Joker {
	key = "mana_tank",
	pos = {x = 6, y = 0},
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 4,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'modify_jokers' and zero_count_jokers(function(center) return center.zero_usable end) >= 3
	end,
	blueprint_compat = false,
	demicoloncompat = false,
	zero_usable = true,
	config = { extra = { active = true } },
	can_use = function(self, card)
		return card.ability.extra.active
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and G.GAME.blind.boss then
			card.ability.extra.active = true
			return {
				message = localize("k_charged_ex")
			}
		end
	end,
	use = function(self, card, area, copier)
		G.E_MANAGER:add_event(Event({
		trigger = 'after',
		delay = 0.4,
		func = (function()
			play_sound('tarot1')
			card:juice_up(0.3, 0.5)
		return true end)}))
		for k, v in pairs(G.jokers.cards) do
			local center = v.config.center
			local extra = v.ability.extra
			if v ~= card and center.use and not center.zero_no_recharge then
				local recharged = false
				if center.zero_recharge then
					recharged = center:zero_recharge(v)
				elseif type(extra) == "table" then
					if extra.active == false then
						extra.active = true
						recharged = true
					elseif extra.disables then
						extra.disables = extra.disables + 1
						recharged = true
					end
				end
				if recharged then
					SMODS.calculate_effect({ message = localize("k_charged_ex") }, v)
				end
			end
		end
		card.ability.extra.active = false
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
	end,
	in_pool = function(self)
		for k, v in pairs(G.jokers and G.jokers.cards or {}) do
			if v.config.center.use and not v.config.center.zero_no_recharge then
				return true
			end
		end
		return false
	end,
}

SMODS.Joker {
	key = "smoke_bomb", --code referenced from cryptid, entropy and baltswarehouse
	pos = {x = 7, y = 0},
	atlas = "zero_jokers_2",
	rarity = 3,
	cost = 6,
	unlocked = true,
	blueprint_compat = false,
	demicoloncompat = false,
	zero_usable = true,
	config = { extra = { active = true, used = false } },
	can_use = function(self, card)
		return card.ability.extra.active and G.STATE == G.STATES.SELECTING_HAND
	end,
	calculate = function(self, card, context)
		if context.blueprint then return end
		if context.end_of_round and context.main_eval and not context.repetition and G.GAME.blind.boss then
			card.ability.extra.active = true
			return {
				message = localize("k_charged_ex")
			}
		end
		if context.game_over and card.ability.extra.used then
			card.ability.extra.used = false
			return {
				saved = 'ph_zero_retreat'
			}
		end
	end,
	use = function(self, card, area, copier)
		G.E_MANAGER:add_event(Event({
		trigger = 'after',
		delay = 0.4,
		func = (function()
			play_sound('tarot1')
			card:juice_up(0.3, 0.5)
		return true end)}))
		card.ability.extra.active = false
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
		for i, v in pairs(G.GAME.round_resets.blind_states) do
            if v == "Current" then v = "Upcoming" end
        end
        G.E_MANAGER:add_event(Event({
			trigger = "immediate",
			func = function()
                G.STATE = 7
				G.STATE_COMPLETE = false
                G.GAME.ZERO_ESCAPING = true
                break_timer = 0
                G.FUNCS.draw_from_hand_to_deck()
				return true
			end,
		}))
        if G.blind_select then        
            G.blind_select:remove()
            G.blind_prompt_box:remove()
        end
	end
}

local uibox_ref = create_UIBox_blind_select
function create_UIBox_blind_select()
    if G.GAME.ZERO_ESCAPING then
        G.E_MANAGER:add_event(Event({
			trigger = "after",
            blocking = false,
            delay = 3,
			func = function()
                G.STATE = 7
                G.FUNCS.draw_from_hand_to_deck()
				return true
			end,
		}))
		G.GAME.ZERO_ESCAPING = nil
		G.E_MANAGER:add_event(Event({
        trigger = 'after',
		blocking = false,
        delay = 3,
		func = function()
			if G.GAME.ZERO_ESCAPING then
				return false
			else
				if G.blind_select then
					G.blind_select:remove()
					G.blind_prompt_box:remove()
					G.blind_select = nil
				end
				G:save_settings()
				G.FILE_HANDLER.force = true
				G.STATE_COMPLETE = false
			
				G.FUNCS.draw_from_hand_to_discard()
				G.FUNCS.draw_from_discard_to_deck()
			
				if G.GAME.round_resets.temp_handsize then
					G.hand:change_size(-G.GAME.round_resets.temp_handsize); G.GAME.round_resets.temp_handsize = nil
				end
				if G.GAME.round_resets.temp_reroll_cost then
					G.GAME.round_resets.temp_reroll_cost = nil; calculate_reroll_cost(true)
				end
			
				reset_idol_card()
				reset_mail_rank()
				reset_ancient_card()
				reset_castle_card()
				for _, mod in ipairs(SMODS.mod_list) do
					if mod.reset_game_globals and type(mod.reset_game_globals) == 'function' then
						mod.reset_game_globals(false)
					end
				end
				for k, v in ipairs(G.playing_cards) do
					v.ability.discarded = nil
					v.ability.forced_selection = nil
				end
			
				stop_use()
				G.deck:hard_set_T()
				G.GAME.blind:defeat()
			
				G.STATE = G.STATES.SHOP
				G.STATE_COMPLETE = false
			
				if card then
					card.ability.extra.done = true
				end
			
				G.E_MANAGER:add_event(Event({
					trigger = 'immediate',
					func = function()
						G.GAME.current_round.jokers_purchased = 0
						G.GAME.current_round.discards_left = math.max(0, G.GAME.round_resets.discards + G.GAME.round_bonus.discards)
						G.GAME.current_round.hands_left = (math.max(1, G.GAME.round_resets.hands + G.GAME.round_bonus.next_hands))
						G.GAME.shop_free = nil
						G.GAME.shop_d6ed = nil
						ease_chips(0)
						G.deck:shuffle('cashout' .. G.GAME.round_resets.ante)
						return true
					end
				}))
				reset_blinds()
				return true
			end
        end}))
    end
    return uibox_ref()
end

SMODS.Joker {
	key = "elemental_fuel",
	pos = {x = 8, y = 0},
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 5,
	unlocked = true,
	blueprint_compat = false,
	demicoloncompat = false,
	zero_usable = true,
	config = { extra = { active = true } },
	can_use = function(self, card)
		return G.STATE == G.STATES.SELECTING_HAND and card.ability.extra.active
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and G.GAME.blind.boss then
			card.ability.extra.active = true
			return {
				message = localize("k_charged_ex")
			}
		end
	end,
	use = function(self, card, area, copier)
		G.hand:unhighlight_all()
		local to_spread = {}
		for i = 1, #G.hand.cards do
			if G.hand.cards[i].config.center.key ~= "c_base" then
				to_spread[#to_spread+1] = G.hand.cards[i]
			end
		end
		G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function()
                play_sound('tarot1')
                card:juice_up(0.3, 0.5)
                return true
            end
        }))
		for i = 1, #G.hand.cards do
            local percent = 1.15 - (i - 0.999) / (#G.hand.cards - 0.998) * 0.3
            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.15,
                func = function()
                    G.hand.cards[i]:flip()
                    play_sound('card1', percent)
                    G.hand.cards[i]:juice_up(0.3, 0.3)
                    return true
                end
            }))
        end
        delay(0.2)
        for i = 1, #G.hand.cards do
            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.1,
                func = function()
					for _, v in pairs(to_spread) do
						if v == G.hand.cards[i] then
							if G.hand.cards[i+1] then
								G.hand.cards[i+1]:set_ability(G.hand.cards[i].config.center.key)
							end
							if G.hand.cards[i-1] then
								G.hand.cards[i-1]:set_ability(G.hand.cards[i].config.center.key)
							end
							break
						end
					end
                    return true
                end
            }))
        end
        for i = 1, #G.hand.cards do
            local percent = 0.85 + (i - 0.999) / (#G.hand.cards - 0.998) * 0.3
            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.15,
                func = function()
                    G.hand.cards[i]:flip()
                    play_sound('tarot2', percent, 0.6)
                    G.hand.cards[i]:juice_up(0.3, 0.3)
                    return true
                end
            }))
        end
		card.ability.extra.active = false
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
	end,
}

SMODS.Joker {
	key = "watering_can",
	pos = {x = 9, y = 0},
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 7,
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = true,
	demicoloncompat = false,
	zero_usable = true,
	config = { extra = { active = true } },
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and G.GAME.blind.boss then
			card.ability.extra.active = true
			return {
				message = localize("k_charged_ex")
			}
		end
	end,
	can_use = function(self, card)
		return card.ability.extra.active
	end,
	use = function(self, card, area, copier)
		for i = 1, G.jokers.config.card_limit - #G.jokers.cards - (card.edition == "e_negative" and 0 or 1) do
			G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.4,
				func = function()
				play_sound('timpani')
				SMODS.add_card({ set = 'Consumeables', area = G.jokers })
				card:juice_up(0.3, 0.5)
				return true
			end
			}))
		end
		for i = 1, G.consumeables.config.card_limit - #G.consumeables.cards - G.GAME.consumeable_buffer do
			G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.4,
				func = function()
				play_sound('timpani')
				SMODS.add_card({ set = 'Consumeables', area = G.consumeables })
				card:juice_up(0.3, 0.5)
				return true
			end
			}))
		end
		card.ability.extra.active = false
		delay(0.5)
		draw_card(G.play, G.jokers, nil, 'up', nil, card)
	end,
}

SMODS.Joker {
    key = "consortium",
    blueprint_compat = true,
    rarity = 1,
    cost = 7,
    pos = { x = 3, y = 0 },
	unlocked = true,
	blueprint_compat = true,
	demicoloncompat = true,
	atlas = "zero_jokers_2",
    config = { extra = { creates = 2 } },
    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.creates } }
    end,
    calculate = function(self, card, context)
        if (context.setting_blind or context.forcetrigger) and #G.jokers.cards + G.GAME.joker_buffer < G.jokers.config.card_limit then
            local jokers_to_create = math.min(card.ability.extra.creates,
                G.jokers.config.card_limit - (#G.jokers.cards + G.GAME.joker_buffer))
            G.GAME.joker_buffer = G.GAME.joker_buffer + jokers_to_create
            G.E_MANAGER:add_event(Event({
                func = function()
                    for _ = 1, jokers_to_create do
						local owned_mods = {}
						local valid_jokers = {}
						local stopped
						for _, v in pairs(G.jokers.cards) do
							if v ~= card and v.config.center.mod and v.config.center.mod.id then
								stopped = false
								for _, w in pairs(owned_mods) do
									if w == v.config.center.mod.id then
										stopped = true
										break
									end
								end
								if not stopped then
									owned_mods[#owned_mods + 1] = v.config.center.mod.id
								end
							end
						end
						for _, key in ipairs(SMODS.get_clean_pool('Joker', 'Common', nil, 'zero_consortium')) do
							local v = G.P_CENTERS[key]
							if v and v.mod and v.mod.id then
								stopped = false
								for _, w in pairs(owned_mods) do
									if w == v.mod.id then
										stopped = true
										break
									end
								end
								if not stopped then
									valid_jokers[#valid_jokers + 1] = v.key
								end
							end
						end
						if #valid_jokers > 0 then
							SMODS.add_card {
								set = 'Joker',
								key = pseudorandom_element(valid_jokers, pseudoseed('zero_consortium'))
							}
						else
							SMODS.add_card {
								set = 'Joker',
								rarity = 'Common',
								key_append = 'zero_consortium'
							}
						end
                        G.GAME.joker_buffer = 0
                    end
                    return true
                end
            }))
            return {
                message = localize('k_plus_joker'),
                colour = G.C.BLUE,
            }
        end
    end,
}

SMODS.Joker {
    key = "fucking_nothing",
    unlocked = true,
    blueprint_compat = false,
	atlas = "zero_jokers_2",
    rarity = 2,
    cost = 3,
    pos = { x = 2, y = 1 },
    calculate = function(self, card, context)
        if context.mod_probability and not context.blueprint then
            return {
                numerator = 0
            }
        end
    end
}

SMODS.Joker {
	key = "kill_this_man",
	pos = {x = 6, y = 9},
	atlas = "zero_jokers",
	rarity = 1,
	cost = 4,
	unlocked = true,
	blueprint_compat = true,
	eternal_compat = false,
	demicoloncompat = true,
	config = { extra = { low_dollars = -1, high_dollars = 2, killed = 10 } },
	loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.low_dollars, card.ability.extra.high_dollars, card.ability.extra.killed } }
    end,
	calculate = function(self, card, context)
		if context.joker_main or context.forcetrigger then
            return {
                dollars = pseudorandom('kill_this_man', card.ability.extra.low_dollars, card.ability.extra.high_dollars)
            }
        end
		if context.joker_type_destroyed and context.card == card and not context.blueprint then
			return {
                dollars = card.ability.extra.killed
            }
		end
	end
}

SMODS.Joker {
    key = "wall",
    pos = {x = 5, y = 1},
    atlas = "zero_jokers_2",
    rarity = 3,
    cost = 7,
    unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'round_win' and G.GAME.blind.config.blind.key == 'bl_wall'
	end,
    blueprint_compat = true,
    eternal_compat = true,
    demicoloncompat = true,
    config = { extra = { slots = 1 } },
    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.slots } }
    end,
    add_to_deck = function(self, card, from_debuff)
		G.consumeables.config.card_limit = G.consumeables.config.card_limit + card.ability.extra.slots
        if not from_debuff and G.GAME and G.GAME.round_resets and G.GAME.round_resets.blind_states then
            if not G.GAME.round_resets.blind_choices.Extra_Boss then
                G.GAME.round_resets.blind_choices.Extra_Boss = 'bl_wall'
                G.GAME.last_extra_blind = G.GAME.round_resets.blind_choices.Extra_Boss
            end
            local current_state = G.GAME.round_resets.blind_states.Extra_Boss
            if not current_state or current_state == 'Hide' then
                G.GAME.round_resets.blind_states.Extra_Boss = 'Upcoming'
                if G.GAME.blind_on_deck == 'Boss' then
                    G.GAME.blind_on_deck = 'Extra_Boss'
                    G.GAME.round_resets.blind_states.Boss = 'Upcoming'
                    G.GAME.round_resets.blind_states.Extra_Boss = 'Current'
                end
            end
            if G.blind_select then        
                G.blind_select:remove()
                G.blind_prompt_box:remove()
                G.STATE_COMPLETE = false
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        G.consumeables.config.card_limit = G.consumeables.config.card_limit - card.ability.extra.slots
		if not from_debuff and G.GAME and G.GAME.round_resets and G.GAME.round_resets.blind_states then
            local count = 0
            if G.jokers and G.jokers.cards then
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i].config.center.key == "j_zero_wall" then
                        count = count + 1
                    end
                end
            end
            if count <= 0 then
                local current_state = G.GAME.round_resets.blind_states.Extra_Boss
                if current_state and current_state ~= 'Hide' and current_state ~= 'Defeated' then
                    if G.GAME.blind_on_deck == 'Extra_Boss' then
                        G.GAME.blind_on_deck = 'Boss'
                        G.GAME.round_resets.blind_states.Extra_Boss = 'Upcoming'
                        G.GAME.round_resets.blind_states.Boss = 'Current'
                    end
                    G.GAME.round_resets.blind_states.Extra_Boss = 'Hide'
                end
                if G.blind_select then        
                    G.blind_select:remove()
                    G.blind_prompt_box:remove()
                    G.STATE_COMPLETE = false
                end
            end
        end
    end,
	calculate = function(self, card, context)
		if ((context.before and G.GAME.blind.config.blind.key == "bl_wall") or context.forcetrigger) and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
			G.E_MANAGER:add_event(Event({
				func = (function()
					SMODS.add_card {
						set = 'Cups',
						key_append = 'zero_wall'
					}
					G.GAME.consumeable_buffer = 0
					return true
				end)
			}))
			return {
				message = localize('k_plus_cups'),
			}
        end
    end,
}

SMODS.Joker {
    key = "witness",
	atlas = "zero_jokers",
    pos = { x = 3, y = 4 },
    rarity = 1,
    blueprint_compat = true,
	demicoloncompat = true,
    cost = 4,
	unlocked = true,
    calculate = function(self, card, context)
		if context.joker_main or context.forcetrigger then
            return {
                chips = zero_needlesslycomplexrandomchips(pseudorandom("witness"))
            }
        end
    end
}

SMODS.Joker {
    key = "miriam",
    pools = { zero_VocalSynth = true },
	atlas = "zero_jokers",
    pos = { x = 3, y = 9 },
    rarity = 1,
    blueprint_compat = true,
    cost = 4,
	unlocked = true,
    config = { extra = { mult = 0, mult_mod = 6} },
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = {set = "Other", key = 'zero_miriam_lola'}
		return { vars = { card.ability.extra.mult_mod, card.ability.extra.mult } }
    end,
    calculate = function(self, card, context)
		if context.pre_discard and not context.blueprint then
			card.ability.extra.mult = card.ability.extra.mult + card.ability.extra.mult_mod
		end
        if context.joker_main then
            return {
                mult = card.ability.extra.mult
            }
        end
		if context.end_of_round and not context.individual and not context.repetition and not context.blueprint then
			card.ability.extra.mult = 0
		end
    end,
	add_to_deck = function(self, card, from_debuff)
		if next(SMODS.find_card('j_zero_lola')) and not next(SMODS.find_card('j_zero_miriam')) then
			G.jokers.config.card_limit = G.jokers.config.card_limit + 1
		end
	end,
	remove_from_deck = function(self, card, from_debuff)
		if next(SMODS.find_card('j_zero_lola')) and not next(SMODS.find_card('j_zero_miriam')) then
			G.jokers.config.card_limit = G.jokers.config.card_limit - 1
		end
	end
}

SMODS.Joker {
    key = "lola",
    pools = { zero_VocalSynth = true },
	atlas = "zero_jokers",
    pos = { x = 4, y = 9 },
    rarity = 1,
    blueprint_compat = true,
    cost = 4,
	unlocked = true,
    config = { extra = { chips = 0, chips_mod = 10} },
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = {set = "Other", key = 'zero_miriam_lola'}
		return { vars = { card.ability.extra.chips_mod, card.ability.extra.chips } }
    end,
    calculate = function(self, card, context)
		if context.before and not context.blueprint then
			card.ability.extra.chips = card.ability.extra.chips + card.ability.extra.chips_mod
		end
		if context.discard and card.ability.extra.chips ~= 0 and not context.blueprint then
			card.ability.extra.chips = 0
			return {
                message = localize('k_reset')
            }
		end
        if context.joker_main then
            return {
                chips = card.ability.extra.chips
            }
        end
    end,
	add_to_deck = function(self, card, from_debuff)
		if next(SMODS.find_card('j_zero_miriam')) and not next(SMODS.find_card('j_zero_lola')) then
			G.jokers.config.card_limit = G.jokers.config.card_limit + 1
		end
	end,
	remove_from_deck = function(self, card, from_debuff)
		if next(SMODS.find_card('j_zero_miriam')) and not next(SMODS.find_card('j_zero_lola')) then
			G.jokers.config.card_limit = G.jokers.config.card_limit - 1
		end
	end
}

SMODS.Joker {
    key = "yixi",
    pools = { zero_VocalSynth = true },
	atlas = "zero_jokers_2",
    pos = { x = 0, y = 1 },
    rarity = 2,
    blueprint_compat = true,
    cost = 7,
	unlocked = true,
    config = { extra = { xmult = 1, xmult_mod = 0.5} },
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = {set = "Other", key = 'zero_yixi_mai'}
		return { vars = { card.ability.extra.xmult_mod, card.ability.extra.xmult } }
    end,
    calculate = function(self, card, context)
		if context.before and not context.blueprint then
			card.ability.extra.xmult = card.ability.extra.xmult + card.ability.extra.xmult_mod
		end
        if context.joker_main then
            return {
                xmult = card.ability.extra.xmult
            }
        end
		if context.end_of_round and not context.individual and not context.repetition and not next(SMODS.find_card('j_zero_mai')) and not context.blueprint then
			card.ability.extra.xmult = 1
			return {
                message = localize('k_reset')
            }
		end
    end
}

SMODS.Joker {
    key = "mai",
    pools = { zero_VocalSynth = true },
	atlas = "zero_jokers_2",
    pos = { x = 1, y = 1 },
    rarity = 2,
    blueprint_compat = true,
    cost = 6,
	unlocked = true,
    config = { extra = { xmult = 3 } },
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = {set = "Other", key = 'zero_yixi_mai'}
		return { vars = { card.ability.extra.xmult } }
    end,
    calculate = function(self, card, context)
        if context.joker_main and G.GAME.current_round.hands_played == 0 then
            return {
                xmult = card.ability.extra.xmult
            }
        end
    end
}

SMODS.Joker {
    key = "dandelion",
	atlas = "zero_jokers_2",
    pos = { x = 8, y = 1 },
    rarity = 2,
    blueprint_compat = true,
    cost = 6,
	unlocked = true,
	config = { extra = { suit = "Clubs" } },
    calculate = function(self, card, context)
        if G.GAME.current_round.hands_played == 0 then
			if context.retrigger_joker_check and not context.retrigger_joker and context.other_card then
				for i = 1, #G.jokers.cards do
					if G.jokers.cards[i] == context.other_card and ((G.jokers.cards[i - 1] and G.jokers.cards[i - 1] == card) or (G.jokers.cards[i + 1] and G.jokers.cards[i + 1] == card)) then
						return {
							message = localize("k_again_ex"),
							repetitions = 1,
							card = card
						}
					end
				end
			end
			if context.after then
				local randomcard = pseudorandom_element( G.play.cards, "dandelion" )
				G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function() randomcard:flip(); play_sound('card1', 1); randomcard:juice_up(0.3, 0.3); card:juice_up(0.3, 0.3) return true end }))
				delay(0.2)
				G.E_MANAGER:add_event(Event({trigger = 'after',delay = 0.1,func = function() SMODS.change_base(randomcard, card.ability.extra.suit, tostring(pseudorandom("dandelion", 1, 10)));return true end }))
				G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function() randomcard:flip(); play_sound('card1', 1); randomcard:juice_up(0.3, 0.3); card:juice_up(0.3, 0.3) return true end }))
				delay(3)
			end
		end
    end
}

SMODS.Joker {
    key = "rejoker",
	atlas = "zero_jokers_2",
    pos = { x = 9, y = 1 },
    rarity = 2,
    blueprint_compat = false,
    cost = 6,
	unlocked = true,
    config = { extra = { chance = 1, chance_start = 1, chance_gain = 1, odds = 4 } },
    loc_vars = function(self, info_queue, card)
		local numerator, denominator = SMODS.get_probability_vars(card, card.ability.extra.chance, card.ability.extra.odds, 'zero_rejoker')
		return { vars = { numerator, denominator, card.ability.extra.chance_gain } }
    end,
    calculate = function(self, card, context)
		if context.before and not context.blueprint then
			local created = nil
			if context.full_hand and #context.full_hand > 0 and SMODS.pseudorandom_probability(card, 'zero_rejoker', card.ability.extra.chance, card.ability.extra.odds, 'zero_rejoker') then
				local source = pseudorandom_element(context.full_hand, 'zero_rejoker_pick')
				G.playing_card = (G.playing_card and G.playing_card + 1) or 1
				created = copy_card(source, nil, nil, G.playing_card)
				created:add_to_deck()
				G.deck.config.card_limit = G.deck.config.card_limit + 1
				table.insert(G.playing_cards, created)
				G.play:emplace(created)
				created:highlight(true)
				table.insert(context.scoring_hand, created)
				created.states.visible = nil
				G.E_MANAGER:add_event(Event({
					func = function()
						created.states.visible = true
						created:start_materialize()
						return true
					end
				}))
				playing_card_joker_effects({ created })
			end
			card.ability.extra.chance = card.ability.extra.chance + card.ability.extra.chance_gain
			if created then
				return {
					message = localize('k_copied_ex'),
					colour = G.C.CHIPS,
					card = card
				}
			end
		end
		if context.end_of_round and not context.individual and not context.repetition and not context.blueprint and card.ability.extra.chance ~= card.ability.extra.chance_start then
			card.ability.extra.chance = card.ability.extra.chance_start
			return {
                message = localize('k_reset')
            }
		end
    end
}

SMODS.Joker {
	key = "soda_shake",
	atlas = "zero_jokers",
	pos = { x = 1, y = 9 },
	rarity = 2,
	blueprint_compat = true,
	eternal_compat = false,
	cost = 6,
	pools = { Food = true },
	unlocked = true,
	config = { extra = { mult = 0, mult_gain = 3, rounds = 0, threshold = 4, odds = 6 } },
	loc_vars = function(self, info_queue, card)
		local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_soda_shake')
		return { vars = { card.ability.extra.mult_gain, card.ability.extra.mult, card.ability.extra.threshold, numerator, denominator } }
	end,
	update = function(self, card, dt)
		if card.area ~= G.jokers or card.debuff or card.ability.extra.rounds <= 0 then return end
		local ratio = math.min(1, card.ability.extra.rounds / card.ability.extra.threshold)
		card.zero_shake_timer = (card.zero_shake_timer or 0) + dt
		if card.zero_shake_timer >= (card.zero_shake_wait or 4) then
			card.zero_shake_timer = 0
			card.zero_shake_wait = (5 - 4 * ratio) * (0.7 + 0.6 * math.random())
			card:juice_up(0.1 + 0.5 * ratio, 0.05 + 0.25 * ratio)
		end
	end,
	set_ability = function(self, card, initial, delay_sprites)
		card.zero_shake_timer = 0
		card.zero_shake_wait = 4
	end,
	calculate = function(self, card, context)
		if context.joker_main and card.ability.extra.mult > 0 then
			return { mult = card.ability.extra.mult }
		end
		if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
			card.ability.extra.rounds = card.ability.extra.rounds + 1
			card.ability.extra.mult = card.ability.extra.mult + card.ability.extra.mult_gain
			if card.ability.extra.rounds >= card.ability.extra.threshold
			and SMODS.pseudorandom_probability(card, 'zero_soda_shake', 1, card.ability.extra.odds) then
				play_sound('zero_cork_pop')
				G.E_MANAGER:add_event(Event({
					func = function()
						add_tag(Tag(get_next_tag_key('zero_soda_shake')))
						play_sound('generic1', 0.9 + math.random() * 0.1, 0.8)
						play_sound('holo1', 1.2 + math.random() * 0.1, 0.4)
						return true
					end
				}))
				SMODS.destroy_cards(card, nil, nil, true)
				return { message = localize('k_pop_ex') }
			end
			return {
				message = localize('k_upgrade_ex'),
				colour = G.C.MULT
			}
		end
	end,
}

SMODS.Joker {
	key = "ond",
	atlas = "zero_jokers",
	pos = { x = 9, y = 8 },
	pixel_size = { w = 71, h = 71 },
	rarity = 2,
	blueprint_compat = false,
	cost = 6,
	unlocked = true,
	config = {
		extra = {
			odds = {
				new_effect = 3,
				lose_effect = 3,
				change_effect = 5,
				gain_value = 12,
				lose_value = 8,
				nothing = 1,
			},
			min_new_value = 1,
			max_new_value = 10,
			min_gain_value = 1,
			max_gain_value = 15,
			min_lose_value = 1,
			max_lose_value = 10,
		}
	},
	mutation_effects = SMODS.Centers.j_zero_alpine_lily.mutation_effects,
	loc_vars = function(self, info_queue, card)
		return { vars = {} }
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
			local neighbors = {}
			for i, joker in ipairs(G.jokers.cards) do
				if joker == card then
					neighbors = { G.jokers.cards[i - 1], G.jokers.cards[i + 1] }
					break
				end
			end
			if #neighbors == 0 then return end
			local target = pseudorandom_element(neighbors, "zero_ond_target")
			if not target.ability.zero_ond or #target.ability.zero_ond.mutations == 0 then
				target.ability.zero_ond = { mutations = { { effect = "mult", value = 4 } } }
			end
			SMODS.calculate_effect({ message = localize("k_mutated_ex") }, target)
			SMODS.calculate_effect({ message = localize(zero_ond_mutate(self, card, target)) }, target)
		end
	end,
}

SMODS.Joker {
	key = "vegemite",
	atlas = "zero_jokers",
	pos = { x = 6, y = 5 },
	pixel_size = { w = 71, h = 78 },
	rarity = 1,
	blueprint_compat = true,
	eternal_compat = false,
	cost = 5,
	pools = { Food = true },
	unlocked = true,
	config = { extra = { mult = 20, mult_loss = 4 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.mult, card.ability.extra.mult_loss } }
	end,
	calculate = function(self, card, context)
		if context.joker_main and card.ability.extra.mult > 0 then
			return { mult = card.ability.extra.mult }
		end
		if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
			local others = {}
			for _, joker in ipairs(G.jokers.cards) do
				if joker ~= card then others[#others + 1] = joker end
			end
			local loss = math.min(card.ability.extra.mult_loss, card.ability.extra.mult)
			if #others > 0 then
				local base = math.floor(loss / #others)
				local leftover = loss - base * #others
				for i, joker in ipairs(others) do
					local share = base + (i <= leftover and 1 or 0)
					if share > 0 then
						joker.ability.zero_spread = (joker.ability.zero_spread or 0) + share
						SMODS.calculate_effect({ message = localize({ type = 'variable', key = 'a_mult', vars = { share } }), colour = G.C.MULT }, joker)
					end
				end
			end
			card.ability.extra.mult = card.ability.extra.mult - loss
			if card.ability.extra.mult <= 0 then
				SMODS.destroy_cards(card, nil, nil, true)
				return { message = localize('k_eaten_ex'), colour = G.C.FILTER }
			end
			return {
				message = localize({ type = 'variable', key = 'a_mult_minus', vars = { card.ability.extra.mult_loss } }),
				colour = G.C.MULT
			}
		end
	end,
}

SMODS.Joker {
	key = "hidden_anathema",
	atlas = "zero_jokers",
	pos = { x = 3, y = 6 },
	rarity = 3,
	blueprint_compat = true,
	cost = 8,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'modify_jokers' and zero_count_jokers(function(center) return center.pools and center.pools.Food end) >= 3
	end,
	config = { extra = { xmult = 1, xmult_gain = 0.25 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.xmult_gain, card.ability.extra.xmult } }
	end,
	calculate = function(self, card, context)
		if context.joker_main and card.ability.extra.xmult > 1 then
			return { xmult = card.ability.extra.xmult }
		end
	end,
}

SMODS.Joker {
	key = "orange_flummery",
	atlas = "zero_jokers",
	pos = { x = 4, y = 5 },
	rarity = 2,
	blueprint_compat = false,
	eternal_compat = false,
	cost = 6,
	pools = { Food = true },
	unlocked = true,
	config = { extra = { limit = 3, limit_loss = 1 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.limit, card.ability.extra.limit_loss } }
	end,
	add_to_deck = function(self, card, from_debuff)
		SMODS.change_play_limit(card.ability.extra.limit)
		SMODS.change_discard_limit(card.ability.extra.limit)
	end,
	remove_from_deck = function(self, card, from_debuff)
		SMODS.change_play_limit(-card.ability.extra.limit)
		SMODS.change_discard_limit(-card.ability.extra.limit)
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
			if card.ability.extra.limit - card.ability.extra.limit_loss <= 0 then
				SMODS.destroy_cards(card, nil, nil, true)
				return { message = localize('k_eaten_ex'), colour = G.C.FILTER }
			end
			card.ability.extra.limit = card.ability.extra.limit - card.ability.extra.limit_loss
			SMODS.change_play_limit(-card.ability.extra.limit_loss)
			SMODS.change_discard_limit(-card.ability.extra.limit_loss)
			return {
				message = localize({ type = 'variable', key = 'zero_a_selection_minus', vars = { card.ability.extra.limit_loss } }),
				colour = G.C.FILTER
			}
		end
	end,
}

SMODS.Joker {
	key = "ninezero",
	pools = { zero_VocalSynth = true },
	atlas = "zero_jokers_2",
	pos = { x = 3, y = 2 },
	rarity = 1,
	blueprint_compat = true,
	cost = 4,
	unlocked = true,
	config = { extra = { chips = 9 } },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = { set = "Other", key = 'zero_ninezero_marvin' }
		return { vars = { card.ability.extra.chips } }
	end,
	calculate = function(self, card, context)
		if context.individual and context.cardarea == G.play and context.other_card:get_id() == 9 then
			context.other_card.ability.perma_bonus = (context.other_card.ability.perma_bonus or 0) + card.ability.extra.chips
			return {
				message = localize('k_upgrade_ex'),
				colour = G.C.CHIPS,
				message_card = context.other_card
			}
		end
	end,
	pronouns = "he_him"
}

SMODS.Joker {
	key = "marvin",
	pools = { zero_VocalSynth = true },
	atlas = "zero_jokers_2",
	pos = { x = 6, y = 2 },
	rarity = 1,
	blueprint_compat = true,
	cost = 4,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'discard_custom' and zero_count_rank(args.cards, 9) >= 5
	end,
	config = { extra = { dollars = 2, chips = 9 } },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = { set = "Other", key = 'zero_ninezero_marvin' }
		return { vars = { card.ability.extra.dollars } }
	end,
	calculate = function(self, card, context)
		if context.discard and context.other_card:get_id() == 9 then
			if next(SMODS.find_card('j_zero_ninezero')) and not context.blueprint then
				context.other_card.ability.perma_bonus = (context.other_card.ability.perma_bonus or 0) + card.ability.extra.chips
			end
			return {
				dollars = card.ability.extra.dollars
			}
		end
	end,
	pronouns = "he_him"
}

SMODS.Joker {
	key = "aurielle",
	pools = { zero_VocalSynth = true },
	atlas = "zero_jokers_2",
	pos = { x = 4, y = 2 },
	rarity = 2,
	blueprint_compat = true,
	cost = 6,
	unlocked = true,
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
		info_queue[#info_queue + 1] = { set = "Other", key = 'zero_aurielle_sylva', vars = { 1.5, 1 } }
	end,
	calculate = function(self, card, context)
		if context.before then
			local first = context.scoring_hand[1]
			if first and first.config.center ~= G.P_CENTERS.m_gold then
				first:set_ability(G.P_CENTERS.m_gold, nil, true)
				G.E_MANAGER:add_event(Event({
					func = function()
						first:juice_up()
						return true
					end
				}))
				return {
					message = localize('k_gold'),
					colour = G.C.MONEY
				}
			end
		end
	end,
	pronouns = "she_her"
}

SMODS.Joker {
	key = "sylva",
	pools = { zero_VocalSynth = true },
	atlas = "zero_jokers_2",
	pos = { x = 5, y = 2 },
	rarity = 2,
	blueprint_compat = true,
	cost = 6,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'modify_deck' and zero_count_enhanced('m_gold') >= 8
	end,
	config = { extra = { xmult = 1.25, xmult_together = 1.5, dollars = 1 } },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
		info_queue[#info_queue + 1] = { set = "Other", key = 'zero_aurielle_sylva', vars = { card.ability.extra.xmult_together, card.ability.extra.dollars } }
		return { vars = { card.ability.extra.xmult } }
	end,
	calculate = function(self, card, context)
		if context.individual and context.cardarea == G.hand and SMODS.has_enhancement(context.other_card, 'm_gold') then
			local together = next(SMODS.find_card('j_zero_aurielle'))
			if context.end_of_round then
				if together then
					return {
						dollars = card.ability.extra.dollars
					}
				end
			else
				return {
					xmult = together and card.ability.extra.xmult_together or card.ability.extra.xmult
				}
			end
		end
	end,
	pronouns = "she_they"
}

--spectrum-requiring jokers
if next(SMODS.find_mod('SpectrumFramework')) then
	SMODS.Joker {
		key = "majesty_colors",
		atlas = "zero_jokers",
		pos = { x = 0, y = 9 },
		rarity = 2,
		blueprint_compat = true,
		demicoloncompat = true,
		cost = 5,
		unlocked = true,
		config = { extra = { odds = 2 } },
		loc_vars = function(self, info_queue, card)
			local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_majesty_colors')
			return { vars = { denominator, numerator } }
		end,
		calculate = function(self, card, context)
			if ((context.before and next(context.poker_hands["spectrum_Spectrum"])) or context.forcetrigger) and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit and SMODS.pseudorandom_probability(card, 'majesty_colors', 1, card.ability.extra.odds, 'zero_majesty_colors') then
				G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
				G.E_MANAGER:add_event(Event({
					func = (function()
						SMODS.add_card({ set = 'Consumeables', area = G.consumeables, key_append = 'majesty_colors' })
						G.GAME.consumeable_buffer = 0
						return true
					end)
				}))
				return {
					message = localize('k_plus_consumeable'),
				}
			end
		end,
		in_pool = function()
			return SPECF.spectrum_played()
		end
	}
	
	SMODS.Joker {
		key = "group_photo",
		atlas = "zero_jokers_2",
		pos = { x = 7, y = 1 },
		rarity = 2,
		blueprint_compat = true,
		demicoloncompat = false,
		cost = 7,
		pixel_size = { h = 95 / 1.2 },
		unlocked = true,
		config = { extra = { xmult = 2 } },
		loc_vars = function(self, info_queue, card)
			return { vars = { card.ability.extra.xmult } }
		end,
		calculate = function(self, card, context)
			if context.individual and context.cardarea == G.play and not context.end_of_round and context.other_card:is_face() and next(context.poker_hands["spectrum_Spectrum"]) then
				return {
					xmult = card.ability.extra.xmult
				}
			end
		end,
		in_pool = function()
			return SPECF.spectrum_played()
		end
	}

	local zero_ttjs_area

	local function zero_ttjs_draw(self, layer)
		if layer == 'shadow' or not self.states.visible then return end
		local colour = G.C.SUITS[self.zero_suit] or G.C.WHITE
		local T = self.VT
		local unit = G.TILESCALE * G.TILESIZE
		local w, h = T.w * unit, T.h * unit
		love.graphics.push()
		love.graphics.translate(T.x * unit + w * 0.5, T.y * unit + h * 0.5)
		love.graphics.rotate(T.r)
		love.graphics.translate(-w * 0.5, -h * 0.5)
		love.graphics.setColor(colour[1] * 0.55, colour[2] * 0.55, colour[3] * 0.55, 1)
		love.graphics.rectangle('fill', 0, 0, w, h, w * 0.1, w * 0.1)
		love.graphics.setColor(colour[1], colour[2], colour[3], 1)
		love.graphics.rectangle('fill', w * 0.05, w * 0.05, w * 0.9, h - w * 0.1, w * 0.07, w * 0.07)
		love.graphics.setColor(1, 1, 1, 0.9)
		love.graphics.circle('fill', w * 0.5, h * 0.5, w * 0.34)
		love.graphics.pop()
		local icon = self.zero_icon
		if icon then
			local size = T.w * 0.5
			icon.T.w, icon.T.h = size, size
			icon.T.x, icon.T.y = T.x + (T.w - size) / 2, T.y + (T.h - size) / 2
			icon.T.r = T.r
			icon.VT.w, icon.VT.h = size, size
			icon.VT.x, icon.VT.y = icon.T.x, icon.T.y
			icon.VT.r = T.r
			icon:draw_self()
		end
	end

	local function zero_ttjs_icon(suit)
		local def = SMODS.Suits[suit]
		local setting = G.SETTINGS.colour_palettes[suit]
		local high = setting == 'hc' or (setting ~= 'lc' and G.SETTINGS.colourblind_option)
		local atlas = SMODS.get_atlas(high and def.hc_ui_atlas or def.lc_ui_atlas) or SMODS.get_atlas(high and 'ui_2' or 'ui_1')
		local icon = SMODS.create_sprite(0, 0, 0.3, 0.3, atlas, def.ui_pos)
		icon.states.drag.can = false
		icon.states.hover.can = false
		icon.states.collide.can = false
		return icon
	end

	local function zero_ttjs_clear()
		if zero_ttjs_area then
			for _, note in ipairs(zero_ttjs_area.cards) do
				if note.zero_icon then note.zero_icon:remove() end
			end
			zero_ttjs_area:remove()
			zero_ttjs_area = nil
		end
	end

	local function zero_ttjs_show(chart)
		zero_ttjs_clear()
		local w, h = G.CARD_W * 0.6, G.CARD_H * 0.6
		local area_w = w * #chart + 0.2 * (#chart - 1)
		zero_ttjs_area = CardArea(
			G.play.T.x + G.play.T.w / 2 - area_w / 2, G.play.T.y - h - 0.4,
			area_w, h,
			{ card_limit = #chart, type = 'title', highlight_limit = 0 }
		)
		zero_ttjs_area.zero_chart = chart
		for _, suit in ipairs(chart) do
			local note = Card(zero_ttjs_area.T.x, zero_ttjs_area.T.y, w, h, G.P_CARDS[SMODS.Suits[suit].card_key .. '_A'], G.P_CENTERS.c_base, { bypass_discovery_center = true, bypass_discovery_ui = true })
			note.zero_suit = suit
			note.zero_icon = zero_ttjs_icon(suit)
			note.draw = zero_ttjs_draw
			zero_ttjs_area:emplace(note)
		end
		for _, note in ipairs(zero_ttjs_area.cards) do
			note.states.collide.can = false
			note.states.drag.can = false
			note.states.hover.can = false
		end
	end

	local function zero_ttjs_sync()
		local chart = G.GAME and G.GAME.zero_ttjs_chart
		local show = chart and G.STATE == G.STATES.SELECTING_HAND
		if show and (not zero_ttjs_area or zero_ttjs_area.zero_chart ~= chart) then
			zero_ttjs_show(chart)
		elseif not show and zero_ttjs_area then
			zero_ttjs_clear()
		end
	end

	local function zero_ttjs_new_chart()
		local limit = G.hand.config.highlighted_limit
		local present, suits = {}, {}
		for _, playing_card in ipairs(G.playing_cards) do
			local suit = playing_card.base.suit
			if suit and not present[suit] and not SMODS.has_no_suit(playing_card) and not SMODS.has_any_suit(playing_card) then
				present[suit] = true
				suits[#suits + 1] = suit
			end
		end
		if #suits < 5 then
			local pool = SPECF.in_pool_suits()
			local extra, fallback = {}, {}
			for _, suit in ipairs(SMODS.Suit.obj_buffer) do
				if not present[suit] then
					fallback[#fallback + 1] = suit
					if pool[suit] then extra[#extra + 1] = suit end
				end
			end
			pseudoshuffle(extra, pseudoseed('zero_ttjs_extra'))
			pseudoshuffle(fallback, pseudoseed('zero_ttjs_fallback'))
			for _, source in ipairs({ extra, fallback }) do
				for _, suit in ipairs(source) do
					if #suits >= 5 then break end
					if not present[suit] then
						present[suit] = true
						suits[#suits + 1] = suit
					end
				end
			end
		end
		pseudoshuffle(suits, pseudoseed('zero_ttjs_suits'))
		local band = {}
		for i = 1, math.min(5, #suits) do band[i] = suits[i] end
		local chart = {}
		for i = 1, math.min(limit, #band) do chart[i] = band[i] end
		while #chart < limit and #band > 0 do
			chart[#chart + 1] = pseudorandom_element(band, pseudoseed('zero_ttjs_fill'))
		end
		pseudoshuffle(chart, pseudoseed('zero_ttjs_order'))
		G.GAME.zero_ttjs_chart = chart
		G.GAME.zero_ttjs_stale = nil
	end

	local function zero_ttjs_hit(full_hand)
		local chart = G.GAME.zero_ttjs_chart
		if not chart or #full_hand ~= #chart then return false end
		for i, played in ipairs(full_hand) do
			if not played:is_suit(chart[i]) then return false end
		end
		return true
	end

	SMODS.Joker {
		key = "through_jokers_spades",
		atlas = "zero_jokers_2",
		pos = { x = 3, y = 1 },
		rarity = 3,
		blueprint_compat = true,
		cost = 8,
		unlocked = true,
		config = { extra = { chips = 20, xchips = 2, streak = 1, max_streak = 5 } },
		loc_vars = function(self, info_queue, card)
			return { vars = { card.ability.extra.chips, card.ability.extra.xchips, math.max(1, card.ability.extra.xchips * (card.ability.extra.streak - 1)), card.ability.extra.xchips * (card.ability.extra.max_streak - 1) } }
		end,
		calculate = function(self, card, context)
			if context.individual and context.cardarea == G.play and G.GAME.zero_ttjs_chart then
				for i, played in ipairs(context.full_hand) do
					if played == context.other_card then
						if G.GAME.zero_ttjs_chart[i] and played:is_suit(G.GAME.zero_ttjs_chart[i]) then
							local effect = { chips = card.ability.extra.chips }
							if not context.blueprint and card.ability.extra.hit and not card.ability.extra.up_shown and context.scoring_hand[#context.scoring_hand] == played then
								card.ability.extra.up_shown = true
								effect.extra = { message = localize({ type = 'variable', key = 'zero_ttjs_streak', vars = { card.ability.extra.xchips * (card.ability.extra.streak - 1) } }), colour = G.C.ORANGE, message_card = played }
							end
							return effect
						end
						if not context.blueprint then card.ability.extra.miss_shown = true end
						return { message = localize('k_zero_miss_ex'), colour = G.C.RED, message_card = played }
					end
				end
			end
			if context.joker_main and card.ability.extra.hit then
				return { xchips = card.ability.extra.xchips * (card.ability.extra.streak - 1) }
			end
			if context.blueprint then return end
			if context.setting_blind then
				G.GAME.zero_ttjs_stale = true
			end
			if context.hand_drawn and (G.GAME.zero_ttjs_stale or not G.GAME.zero_ttjs_chart or #G.GAME.zero_ttjs_chart ~= G.hand.config.highlighted_limit) then
				zero_ttjs_new_chart()
			end
			if context.before then
				card.ability.extra.miss_shown = nil
				card.ability.extra.up_shown = nil
				card.ability.extra.hit = zero_ttjs_hit(context.full_hand)
				if card.ability.extra.hit then
					card.ability.extra.streak = math.min(card.ability.extra.max_streak, card.ability.extra.streak + 1)
				elseif card.ability.extra.streak > 1 then
					card.ability.extra.streak = 1
					card.ability.extra.pending = 'miss'
				end
			end
			if context.after then
				G.GAME.zero_ttjs_stale = true
				local pending = card.ability.extra.pending
				card.ability.extra.pending = nil
				if pending == 'miss' and not card.ability.extra.miss_shown then
					return { message = localize('k_zero_miss_ex'), colour = G.C.RED }
				end
			end
			if context.end_of_round and context.main_eval then
				card.ability.extra.hit = nil
				G.GAME.zero_ttjs_chart = nil
			end
		end,
		update = function(self, card, dt)
			if card.area == G.jokers then
				zero_ttjs_sync()
			end
		end,
		remove_from_deck = function(self, card, from_debuff)
			for _, other in ipairs(SMODS.find_card('j_zero_through_jokers_spades', true)) do
				if other ~= card then return end
			end
			G.GAME.zero_ttjs_chart = nil
			zero_ttjs_clear()
		end,
		in_pool = function()
			return SPECF.spectrum_played()
		end
	}
end

--miscellaneous crossmod jokers
if next(SMODS.find_mod('partner')) then
	local old_calculate_partner = Card.calculate_partner
	function Card:calculate_partner(context)
		local ret = old_calculate_partner(self, context)
		if ret and context and not context.zero_partner_triggered and G.GAME.blind and G.GAME.blind.in_blind then
			SMODS.calculate_context({ zero_partner_triggered = true, partner_card = self })
		end
		return ret
	end
	
	SMODS.Joker {
		key = "emotional_support",
		atlas = "zero_jokers",
		pos = { x = 5, y = 1 },
		pixel_size = { w = 44, h = 53 },
		rarity = 2,
		blueprint_compat = true,
		cost = 6,
		unlocked = true,
		config = { extra = { percent = 10 } },
		in_pool = function(self, args)
			return G.GAME.selected_partner_card ~= nil
		end,
		loc_vars = function(self, info_queue, card)
			return { vars = { card.ability.extra.percent } }
		end,
		calculate = function(self, card, context)
			if context.zero_partner_triggered then
				local percent = card.ability.extra.percent
				G.E_MANAGER:add_event(Event({
					trigger = 'after',
					delay = 0.1,
					func = function()
						if not G.GAME.blind or not G.GAME.blind.in_blind then return true end
						G.GAME.blind.chips = math.max(1, math.floor(G.GAME.blind.chips * (100 - percent) / 100))
						G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
						G.FUNCS.blind_chip_UI_scale(G.hand_text_area.blind_chips)
						G.HUD_blind:recalculate()
						G.hand_text_area.blind_chips:juice_up()
						play_sound('chips2')
						if G.STATE == G.STATES.SELECTING_HAND and G.GAME.chips >= G.GAME.blind.chips and not next(SMODS.find_mod("NotJustYet")) then
							G.STATE = G.STATES.HAND_PLAYED
							G.STATE_COMPLETE = true
							end_round()
						end
						return true
					end
				}))
				return {
					message = "-" .. percent .. "%",
					colour = G.C.RED
				}
			end
		end
	}
end

SMODS.Joker {
	key = "antepiece",
	config = { extra = { mult = 4, mult_gain = 1, goal = 16 } },
	pos = { x = 7, y = 9 },
	atlas = "zero_jokers",
	rarity = 1,
	cost = 4,
	unlocked = true,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = false,
	demicoloncompat = true,
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = G.P_CENTERS.j_zero_setpiece
		local extra = card.ability.extra
		return { vars = { extra.mult, extra.mult_gain, extra.goal } }
	end,
	calculate = function(self, card, context)
		if context.joker_main or context.forcetrigger then
			return { mult = card.ability.extra.mult }
		end
		if context.after and not context.blueprint and not card.zero_setting then
			local extra = card.ability.extra
			extra.mult = extra.mult + extra.mult_gain
			if extra.mult < extra.goal then
				return {
					message = localize('k_upgrade_ex'),
					colour = G.C.MULT
				}
			end
			card.zero_setting = true
			G.E_MANAGER:add_event(Event({
				func = function()
					card:flip()
					play_sound('card1')
					return true
				end
			}))
			G.E_MANAGER:add_event(Event({
				trigger = 'after',
				delay = 0.3,
				func = function()
					card:set_ability(G.P_CENTERS.j_zero_setpiece)
					card:flip()
					card:juice_up(0.3, 0.5)
					play_sound('tarot1')
					card.zero_setting = nil
					return true
				end
			}))
			return {
				message = localize('k_level_up_ex'),
				colour = G.C.FILTER
			}
		end
	end
}

SMODS.Joker {
	key = "setpiece",
	config = { extra = { xmult = 2.5, odds = 6 } },
	pos = { x = 8, y = 9 },
	atlas = "zero_jokers",
	rarity = 1,
	cost = 6,
	unlocked = true,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = true,
	in_pool = function(self, args)
		return false
	end,
	loc_vars = function(self, info_queue, card)
		local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_setpiece')
		return { vars = { card.ability.extra.xmult, numerator, denominator } }
	end,
	calculate = function(self, card, context)
		if context.joker_main or context.forcetrigger then
			return { xmult = card.ability.extra.xmult }
		end
		if context.after and not context.blueprint then
			if not SMODS.pseudorandom_probability(card, 'zero_setpiece', 1, card.ability.extra.odds, 'zero_setpiece') then return end
			local neighbors = {}
			for i, joker in ipairs(G.jokers.cards) do
				if joker == card then
					for _, other in ipairs({ G.jokers.cards[i - 1], G.jokers.cards[i + 1] }) do
						if not other.ability.eternal and not other.getting_sliced then
							neighbors[#neighbors + 1] = other
						end
					end
					break
				end
			end
			if #neighbors == 0 then return end
			local target = pseudorandom_element(neighbors, pseudoseed('zero_setpiece_target'))
			target.getting_sliced = true
			G.E_MANAGER:add_event(Event({
				func = function()
					card:juice_up(0.8, 0.8)
					play_sound('slice1', 0.96 + math.random() * 0.08)
					SMODS.destroy_cards(target)
					return true
				end
			}))
			return {
				message = localize('k_zero_destroyed_ex'),
				colour = G.C.RED
			}
		end
	end
}

local zero_crystal_die_scoring = false

local function zero_crystal_die_values()
	local last = G.GAME.zero_crystal_die_last
	if zero_crystal_die_scoring then
		local num = to_number or function(x) return x end
		local chips, current = num(hand_chips or 0), num(mult or 0)
		if chips > 0 and current > 0 then return chips, math.max(current, 1) end
	end
	if last then return last.chips, last.mult end
	return nil
end

local function zero_crystal_die_factors(card)
	local chips, current = zero_crystal_die_values()
	if not chips then return 1, 1 end
	return chips, current
end

local zero_crystal_die_display = { x = "X1", y = "÷1" }
local zero_crystal_die_animating = false
local zero_crystal_die_pending = nil

local function zero_crystal_die_shown()
	local hand = G.GAME and G.GAME.current_round and G.GAME.current_round.current_hand
	if not hand then return nil end
	local num = to_number or function(x) return x end
	local chips, current = hand.chips, hand.mult
	if type(chips) == "string" then chips = tonumber(chips) end
	if type(current) == "string" then current = tonumber(current) end
	if not chips or not current then return nil end
	chips, current = num(chips), num(current)
	if chips <= 0 or current <= 0 then return nil end
	return chips, math.max(current, 1)
end

local function zero_crystal_die_refresh()
	local x, y
	if zero_crystal_die_animating then
		x, y = zero_crystal_die_shown()
		if not x then
			local last = G.GAME and G.GAME.zero_crystal_die_shown_last
			if last then x, y = last.chips, last.mult else x, y = 1, 1 end
		end
	else
		local last = G.GAME and (G.GAME.zero_crystal_die_shown_last or G.GAME.zero_crystal_die_last)
		if last then x, y = last.chips, last.mult else x, y = 1, 1 end
	end
	zero_crystal_die_display.x = "X" .. number_format(x)
	zero_crystal_die_display.y = "÷" .. number_format(y)
end

G.FUNCS.zero_crystal_die_live = function(e)
	zero_crystal_die_refresh()
end

SMODS.Joker {
	key = "crystal_die",
	pos = { x = 4, y = 1 },
	atlas = "zero_jokers_2",
	rarity = 2,
	cost = 6,
	unlocked = true,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	demicoloncompat = false,
	loc_vars = function(self, info_queue, card)
		zero_crystal_die_refresh()
		local scale = 0.32
		return { main_end = {
			{
				n = G.UIT.R,
				config = { align = "cm", func = "zero_crystal_die_live" },
				nodes = {
					{ n = G.UIT.T, config = { text = localize('k_zero_crystal_die_currently'), colour = G.C.UI.TEXT_INACTIVE, scale = scale } },
					{ n = G.UIT.T, config = { ref_table = zero_crystal_die_display, ref_value = "x", colour = G.C.GREEN, scale = scale } },
					{ n = G.UIT.T, config = { text = localize('k_zero_crystal_die_and'), colour = G.C.UI.TEXT_INACTIVE, scale = scale } },
					{ n = G.UIT.T, config = { ref_table = zero_crystal_die_display, ref_value = "y", colour = G.C.GREEN, scale = scale } },
					{ n = G.UIT.T, config = { text = localize('k_zero_crystal_die_close'), colour = G.C.UI.TEXT_INACTIVE, scale = scale } },
				}
			}
		} }
	end,
	calculate = function(self, card, context)
		if context.initial_scoring_step and not context.blueprint then
			zero_crystal_die_scoring = true
			G.E_MANAGER:add_event(Event({ func = function()
				zero_crystal_die_animating = true
				return true
			end }))
		end
		if context.final_scoring_step and not context.blueprint and zero_crystal_die_scoring and not zero_crystal_die_pending then
			local snap = {}
			zero_crystal_die_pending = snap
			G.E_MANAGER:add_event(Event({ func = function()
				if snap.chips then
					G.GAME.zero_crystal_die_shown_last = { chips = snap.chips, mult = snap.mult }
				end
				zero_crystal_die_animating = false
				return true
			end }))
		end
		if context.after and not context.blueprint and zero_crystal_die_scoring then
			local chips, current = zero_crystal_die_values()
			zero_crystal_die_scoring = false
			if chips then
				G.GAME.zero_crystal_die_last = { chips = chips, mult = current }
			end
			local snap = zero_crystal_die_pending
			zero_crystal_die_pending = nil
			if snap then
				snap.chips, snap.mult = chips, current
			else
				G.E_MANAGER:add_event(Event({ func = function()
					if chips then
						G.GAME.zero_crystal_die_shown_last = { chips = chips, mult = current }
					end
					zero_crystal_die_animating = false
					return true
				end }))
			end
		end
		if context.mod_probability and not context.blueprint then
			local x, y = zero_crystal_die_factors(card)
			x, y = zero_reduce_odds(context.numerator * x, context.denominator * y)
			return {
				numerator = x,
				denominator = y
			}
		end
	end
}

local zero_star_sky_default_shades = { Hearts = "light", Diamonds = "light", Spades = "dark", Clubs = "dark" }

local function zero_star_sky_shades(card)
	if card.base.suit == "zero_Brights" or zero_is_secret_bright(card) or SMODS.has_no_suit(card) or SMODS.has_no_rank(card) then return false, false end
	local light, dark = false, false
	for k, v in pairs(SMODS.Suits) do
		local shade = v.shade or zero_star_sky_default_shades[k]
		if shade and card:is_suit(k) then
			if shade == "light" then light = true elseif shade == "dark" then dark = true end
		end
	end
	return light, dark
end

local function zero_star_sky_can_merge(a, b)
	if a.destroyed or a.shattered or a.getting_sliced or b.destroyed or b.shattered or b.getting_sliced then return false end
	local a_light, a_dark = zero_star_sky_shades(a)
	local b_light, b_dark = zero_star_sky_shades(b)
	return (a_light and b_dark) or (a_dark and b_light)
end

local function zero_star_sky_rank(sum)
	local best
	for _, rank in pairs(SMODS.Ranks) do
		local available = not rank.in_pool or rank:in_pool({ suit = "zero_Brights" })
		if available and rank.id <= sum and (not best or rank.id > best.id) then
			best = rank
		end
	end
	return best
end

local function zero_star_sky_pick(a, b, seed)
	if a and b then return pseudorandom_element({ a, b }, pseudoseed(seed)) end
	return a or b
end

local function zero_star_sky_merge(a, b)
	local sum = a.base.id + b.base.id
	local rank = zero_star_sky_rank(sum)
	if not rank then return false end

	local perma = {}
	for _, source in ipairs({ a, b }) do
		for k, v in pairs(source.ability) do
			if type(v) == "number" and k:sub(1, 6) == "perma_" then
				perma[k] = (perma[k] or 0) + v
			end
		end
	end
	perma.perma_bonus = (perma.perma_bonus or 0) + (sum - rank.id)

	local a_center = a.config.center.key ~= "c_base" and a.config.center.key or nil
	local b_center = b.config.center.key ~= "c_base" and b.config.center.key or nil
	local center = zero_star_sky_pick(a_center, b_center, "zero_star_sky_enhancement")
	local seal = zero_star_sky_pick(a.seal, b.seal, "zero_star_sky_seal")
	local edition = zero_star_sky_pick(a.edition and a.edition.key, b.edition and b.edition.key, "zero_star_sky_edition")

	if center and center ~= a.config.center.key then
		a:set_ability(G.P_CENTERS[center], nil, true)
	end
	SMODS.change_base(a, "zero_Brights", rank.key, true)
	if seal ~= a.seal then a:set_seal(seal, true, true) end
	if edition and not (a.edition and a.edition.key == edition) then a:set_edition(edition, true, true) end
	for k, v in pairs(perma) do
		a.ability[k] = v
	end

	SMODS.destroy_cards(b)
	G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function() a:flip(); play_sound('card1', 1); a:juice_up(0.3, 0.3) return true end }))
	G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function() a:set_sprites(a.config.center, a.config.card) return true end }))
	G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function() a:flip(); play_sound('tarot2', 1); a:juice_up(0.3, 0.3) return true end }))
	return true
end

SMODS.Joker {
	key = "star_colored_sky",
	atlas = "zero_jokers",
	pos = { x = 3, y = 7 },
	rarity = 2,
	cost = 6,
	unlocked = false,
	check_for_unlock = function(self, args)
		return args.type == 'modify_deck' and zero_count_brights() >= 5
	end,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	loc_vars = function(self, info_queue, card)
		return { vars = { colours = { G.C.SUITS.zero_Brights } } }
	end,
	in_pool = function(self, args)
		return zero_brights_in_deck()
	end,
	calculate = function(self, card, context)
		if context.after and not context.blueprint then
			local hand = context.scoring_hand
			local merged = 0
			local i = 1
			while i < #hand do
				if zero_star_sky_can_merge(hand[i], hand[i + 1]) and zero_star_sky_merge(hand[i], hand[i + 1]) then
					merged = merged + 1
					i = i + 2
				else
					i = i + 1
				end
			end
			if merged > 0 then
				return {
					message = localize('k_zero_merged_ex'),
					colour = G.C.SUITS.zero_Brights
				}
			end
		end
	end,
	get_pronouns = function(self, card)
		return "any_all"
	end,
	pronouns = "any_all",
	pronoun_badges = { "he_any", "she_they" }
}

local function zero_bubble_can_assimilate(target, card)
	return target and target ~= card and not target.getting_sliced
		and target.config.center.key ~= "j_zero_bubble"
		and not SMODS.is_eternal(target, card)
		and not zero_is_cat(target.config.center)
end

function zero_bubble_awaken(bubble)
	bubble.ability.extra.awakened = true
	bubble.children.center:set_sprite_pos(bubble.config.center.awakened_pos)
end

SMODS.Joker {
	key = "bubble",
	atlas = "zero_jokers_2",
	pos = { x = 7, y = 2 },
	awakened_pos = { x = 8, y = 2 },
	rarity = 1,
	cost = 5,
	unlocked = true,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	config = { extra = { mult = 3, emult_mod = 0.01, awaken_odds = 2000, awakened = false } },
	loc_vars = function(self, info_queue, card)
		local count = G.jokers and #SMODS.find_card("j_zero_bubble") or 1
		return {
			key = card.ability.extra.awakened and "j_zero_bubble_awakened" or nil,
			vars = { card.ability.extra.mult, card.ability.extra.mult * math.max(count, 1), card.ability.extra.emult_mod, 1 + card.ability.extra.emult_mod * math.max(count, 1) }
		}
	end,
	set_sprites = function(self, card, front)
		if card.ability and card.ability.extra and card.ability.extra.awakened then
			card.children.center:set_sprite_pos(self.awakened_pos)
		end
	end,
	add_to_deck = function(self, card, from_debuff)
		if not from_debuff and not card.ability.extra.awakened and SMODS.pseudorandom_probability(card, 'zero_bubble_awaken', 1, card.ability.extra.awaken_odds, 'zero_bubble_awaken') then
			zero_bubble_awaken(card)
		end
	end,
	calculate = function(self, card, context)
		if context.joker_main then
			local count = #SMODS.find_card("j_zero_bubble")
			if count > 0 then
				if card.ability.extra.awakened then
					return { [zero_emult_key] = 1 + card.ability.extra.emult_mod * count }
				end
				return { mult = card.ability.extra.mult * count }
			end
		end
		if context.end_of_round and context.main_eval and not context.blueprint and not card.getting_sliced then
			local awakened = card.ability.extra.awakened
			local pos
			for i, v in ipairs(G.jokers.cards) do
				if v == card then pos = i break end
			end
			local target = pos and G.jokers.cards[pos + 1]
			if awakened and target and target.config.center.key == "j_zero_bubble" and not target.ability.extra.awakened and not target.getting_sliced then
				target.ability.extra.awakened = true
				G.E_MANAGER:add_event(Event({ func = function()
					zero_bubble_awaken(target)
					target:juice_up(0.8, 0.8)
					card:juice_up(0.8, 0.8)
					play_sound('tarot2', 0.8)
					return true
				end }))
				return {
					message = localize('k_zero_awakened_ex'),
					colour = G.C.RED
				}
			end
			if zero_bubble_can_assimilate(target, card) then
				target.getting_sliced = true
				G.E_MANAGER:add_event(Event({ func = function()
					local index
					for i, v in ipairs(G.jokers.cards) do
						if v == target then index = i break end
					end
					target:start_dissolve({ G.C.BLUE }, nil, 1.6)
					play_sound('slice1', 0.96 + math.random() * 0.08)
					card:juice_up(0.8, 0.8)
					local bubble = SMODS.create_card({ set = 'Joker', key = 'j_zero_bubble', edition = card.edition and card.edition.key or nil, no_edition = not card.edition })
					bubble:add_to_deck()
					if awakened and not bubble.ability.extra.awakened then
						zero_bubble_awaken(bubble)
					end
					G.jokers:emplace(bubble)
					if index then
						for i, v in ipairs(G.jokers.cards) do
							if v == bubble then table.remove(G.jokers.cards, i) break end
						end
						table.insert(G.jokers.cards, math.min(index, #G.jokers.cards + 1), bubble)
						G.jokers:set_ranks()
					end
					bubble:start_materialize({ G.C.BLUE })
					return true
				end }))
				return {
					message = localize('k_zero_assimilated_ex'),
					colour = G.C.BLUE
				}
			end
		end
	end,
}

function zero_is_disliked(key)
	return G.GAME and G.GAME.zero_disliked and G.GAME.zero_disliked[key] or false
end

local zero_disliked_add_to_pool = SMODS.add_to_pool
function SMODS.add_to_pool(prototype_obj, args)
	if prototype_obj.set == "Joker" and zero_is_disliked(prototype_obj.key) then return false end
	return zero_disliked_add_to_pool(prototype_obj, args)
end

SMODS.Joker {
	key = "people_i_dont_really_like",
	atlas = "zero_jokers_2",
	pos = { x = 9, y = 3 },
	rarity = 2,
	cost = 5,
	unlocked = false,
	unlock_condition = { type = 'c_jokers_sold', extra = 50 },
	locked_loc_vars = function(self, info_queue, card)
		return { vars = { self.unlock_condition.extra, G.PROFILES[G.SETTINGS.profile].career_stats.c_jokers_sold or 0 } }
	end,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
	config = { extra = { chips_mod = 25 }, immutable = { shown = 5 } },
	loc_vars = function(self, info_queue, card)
		local names = G.GAME and G.GAME.zero_disliked_order or {}
		local main_end
		if #names > 0 then
			local rows = {}
			for i = #names, math.max(1, #names - card.ability.immutable.shown + 1), -1 do
				local name = localize({ type = "name_text", set = "Joker", key = names[i] }):gsub("%b{}", "")
				rows[#rows + 1] = { n = G.UIT.R, config = { align = "cm" }, nodes = {
					{ n = G.UIT.T, config = { text = name, colour = G.C.UI.TEXT_INACTIVE, scale = 0.28 } }
				} }
			end
			main_end = { { n = G.UIT.C, config = { align = "cm", padding = 0.02 }, nodes = rows } }
		end
		return { vars = { card.ability.extra.chips_mod, card.ability.extra.chips_mod * #names }, main_end = main_end }
	end,
	calculate = function(self, card, context)
		if context.selling_card and not context.blueprint and context.card ~= card and context.card.ability.set == "Joker" then
			local key = context.card.config.center.key
			if not zero_is_disliked(key) then
				G.GAME.zero_disliked = G.GAME.zero_disliked or {}
				G.GAME.zero_disliked_order = G.GAME.zero_disliked_order or {}
				G.GAME.zero_disliked[key] = true
				table.insert(G.GAME.zero_disliked_order, key)
				return {
					message = localize('k_zero_disliked_ex'),
					colour = G.C.CHIPS
				}
			end
		end
		if context.joker_main then
			local count = #(G.GAME.zero_disliked_order or {})
			if count > 0 then
				return { chips = card.ability.extra.chips_mod * count }
			end
		end
	end,
	pronouns = "he_him"
}

--keep legendary and patron jokers last
SMODS.Joker {
    key = "missingno",
	atlas = "zero_jokers",
    pos = { x = 2, y = 2 },
	soul_pos = { x = 2, y = 3 },
    rarity = 4,
    blueprint_compat = false,
    cost = 20,
	unlocked = false,
	unlock_condition = { type = '', extra = '', hidden = true },
	config = { extra = { copies = 128 } },
	add_to_deck = function(self, card, from_debuff)
		local to_duplicate = G.jokers.cards[6]
		if to_duplicate and to_duplicate ~= card and to_duplicate.config.center.key ~= "j_zero_missingno" and to_duplicate.config.center.key ~= "j_zero_q_triangle" then
			for i = 1,card.ability.extra.copies do
				SMODS.add_card({ set = 'Joker', key = to_duplicate.config.center.key})
			end
		end
	end,
	in_pool = function(self)
		if G.jokers and G.jokers.cards[6] and G.jokers.cards[6].config.center.key ~= "j_zero_missingno" and G.jokers.cards[6].config.center.key ~= "j_zero_q_triangle" then
			return true
		end
		return false
	end,
	pools = { zero_Glitch = true },
	pronouns = "empty"
}

SMODS.Joker {
    key = "evil_notmario",
	atlas = "zero_jokers",
    pos = { x = 3, y = 2 },
	soul_pos = { x = 3, y = 3 },
    rarity = 4,
    blueprint_compat = true,
    cost = 20,
	unlocked = false,
	unlock_condition = { type = '', extra = '', hidden = true },
	config = { extra = { xchips = 4 } },
	loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.xchips } }
    end,
	calculate = function(self, card, context)
		if context.individual and context.cardarea == G.play and context.scoring_name == "Four of a Kind" then
			return {
				xchips = card.ability.extra.xchips
			}
		end
	end
}

function zero_zhorie_sweep(cards)
	if not cards or not next(SMODS.find_card('j_zero_vonllery')) then return end
	for _, v in pairs(cards) do
		if not v.edition and v:is_suit("Diamonds", true) then
			v:set_edition({negative = true}, true)
			v.zhorie = true
		end
	end
end

SMODS.Joker {
    key = "vonllery",
	atlas = "zero_jokers",
    pos = { x = 5, y = 2 },
	soul_pos = { x = 5, y = 3 },
    rarity = 4,
    blueprint_compat = true,
    cost = 20,
	unlocked = false,
	unlock_condition = { type = '', extra = '', hidden = true },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue+1] = G.P_CENTERS.c_zero_air
    end,
	add_to_deck = function(self, card, from_debuff)
		for _, v in pairs(G.playing_cards) do
			if v:is_suit("Diamonds") and not (v.edition and v.edition.negative) then
				v:set_edition({negative = true})
				v.zhorie = true
			end
		end
	end,
	remove_from_deck = function(self, card, from_debuff)
		if not next(SMODS.find_card('j_zero_vonllery')) then
			for _, v in pairs(G.playing_cards) do
				if v.edition and v.edition.negative and v.zhorie then
					v:set_edition({base = true})
					v.zhorie = nil
				end
			end
		end
	end,
	calculate = function(self, card, context)
        if context.beat_boss and context.main_eval and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
            G.E_MANAGER:add_event(Event({
                func = (function()
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            SMODS.add_card {
                                set = 'Elemental',
                                key = 'c_zero_air'
                            }
                            G.GAME.consumeable_buffer = 0
                            return true
                        end
                    }))
                    SMODS.calculate_effect({ message = localize('k_plus_elemental'), colour = G.C.SECONDARY_SET.Elemental },
                        context.blueprint_card or card)
                    return true
                end)
            }))
            return nil, true
		end
		if context.blueprint then return end
		if context.playing_card_added and context.cards then
			for _, v in pairs(context.cards) do
				if v:is_suit("Diamonds", true) and not (v.edition and v.edition.negative) then
					v:set_edition({negative = true})
					v.zhorie = true
				end
			end
		end
		if context.setting_blind or context.hand_drawn then
			zero_zhorie_sweep(G.playing_cards)
		end
		if (context.change_suit and (context.new_suit == 'Diamonds' or context.new_suit == 'zero_Brights')) or (context.setting_ability and G.P_CENTERS[context.new].key == "m_wild") then
			if not (context.other_card.edition and context.other_card.edition.negative) then
				context.other_card:set_edition({negative = true})
				context.other_card.zhorie = true
			end
		end
		if ((context.change_suit and (context.new_suit ~= 'Diamonds' and context.new_suit ~= 'zero_Brights')) or (context.setting_ability and G.P_CENTERS[context.old].key == "m_wild" and G.P_CENTERS[context.new].key ~= "m_wild")) and context.other_card.edition and context.other_card.edition.negative and context.other_card.zhorie then
			context.other_card:set_edition({base = true})
			context.other_card.zhorie = nil
		end
	end,
	pronouns = "he_him"
}

SMODS.Joker {
    key = "hartwell",
	atlas = "zero_jokers",
    pos = { x = 6, y = 2 },
	soul_pos = { x = 6, y = 3 },
    rarity = 4,
    blueprint_compat = true,
    cost = 20,
	unlocked = false,
	unlock_condition = { type = '', extra = '', hidden = true },
	config = { extra = { repetitions = 2} },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue+1] = G.P_CENTERS.c_zero_water
        return { vars = { card.ability.extra.repetitions } }
    end,
	calculate = function(self, card, context)
        if context.beat_boss and context.main_eval and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
            G.E_MANAGER:add_event(Event({
                func = (function()
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            SMODS.add_card {
                                set = 'Elemental',
                                key = 'c_zero_water'
                            }
                            G.GAME.consumeable_buffer = 0
                            return true
                        end
                    }))
                    SMODS.calculate_effect({ message = localize('k_plus_elemental'), colour = G.C.SECONDARY_SET.Elemental },
                        context.blueprint_card or card)
                    return true
                end)
            }))
            return nil, true
		end
		if context.repetition and context.cardarea == G.play then
			local _works = true
			for _, v in pairs(context.scoring_hand) do
				if not v:is_suit("Clubs") then
					_works = false
					break
				end
			end
			if _works then
				return {
					repetitions = card.ability.extra.repetitions
				}
			end
        end
	end,
	pronouns = "she_her"
}

SMODS.Joker {
    key = "eigengrau",
	atlas = "zero_jokers",
    pos = { x = 7, y = 2 },
	soul_pos = { x = 7, y = 3 },
    rarity = 4,
    blueprint_compat = true,
    cost = 20,
	unlocked = false,
	unlock_condition = { type = '', extra = '', hidden = true },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue+1] = G.P_CENTERS.c_zero_cosmos
        return { vars = { colours = {G.C.SUITS.zero_Brights} } }
    end,
	add_to_deck = function(self, card, from_debuff)
		if from_debuff then return end
		local added = {}
		for _, v in pairs({'A', 'K', 'Q', 'J', '10', '9', '8', '7', '6', '5', '4', '3', '2'}) do
			added[#added + 1] = SMODS.add_card { set = "Base", area = G.play, rank = v, suit = "zero_Brights" }
		end
		for _, v in ipairs(added) do
			G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.05, func = function()
				draw_card(G.play, G.deck, nil, nil, nil, v)
				G.deck:shuffle()
			return true end }))
		end
		G.E_MANAGER:add_event(Event({trigger = 'after', delay = 1.5, blocking = false, func = function()
			G.deck:shuffle()
		return true end }))
	end,
	calculate = function(self, card, context)
        if context.beat_boss and context.main_eval and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
            G.E_MANAGER:add_event(Event({
                func = (function()
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            SMODS.add_card {
                                set = 'Elemental',
                                key = 'c_zero_cosmos'
                            }
                            G.GAME.consumeable_buffer = 0
                            return true
                        end
                    }))
                    SMODS.calculate_effect({ message = localize('k_plus_elemental'), colour = G.C.SECONDARY_SET.Elemental },
                        context.blueprint_card or card)
                    return true
                end)
            }))
            return nil, true
		end
		if context.joker_main then
			local brights = 0
			local nonbrights = 0
			for k,v in ipairs(G.playing_cards) do
				if v:is_suit("zero_Brights") then
					brights = brights + 1
				else
					nonbrights = nonbrights + 1
				end
			end
			if brights == 0 or nonbrights == 0 then return end
			local total_cards = brights + nonbrights
			local total_value = hand_chips + mult
			return {
				message = localize('k_ratioed_ex'),
				mult_mod = -mult + total_value * (nonbrights / total_cards),
				chip_mod = -hand_chips + total_value * (brights / total_cards),
			}
		end
	end,
	pronouns = "any_all"
}

SMODS.Joker {
    key = "lovejoy",
	atlas = "zero_jokers",
    pos = { x = 8, y = 2 },
	soul_pos = { x = 8, y = 3 },
    rarity = 4,
    blueprint_compat = true,
    cost = 20,
	unlocked = false,
	unlock_condition = { type = '', extra = '', hidden = true },
	config = { extra = { xmult = 1, xmult_mod = 0.5 } },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue+1] = G.P_CENTERS.c_zero_fire
        return { vars = { card.ability.extra.xmult, card.ability.extra.xmult_mod } }
    end,
	calculate = function(self, card, context)
        if context.beat_boss and context.main_eval and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
            G.E_MANAGER:add_event(Event({
                func = (function()
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            SMODS.add_card {
                                set = 'Elemental',
                                key = 'c_zero_fire'
                            }
                            G.GAME.consumeable_buffer = 0
                            return true
                        end
                    }))
                    SMODS.calculate_effect({ message = localize('k_plus_elemental'), colour = G.C.SECONDARY_SET.Elemental },
                        context.blueprint_card or card)
                    return true
                end)
            }))
            return nil, true
		end
		if context.remove_playing_cards and not context.blueprint then
            local _hearts = 0
            for _, removed_card in ipairs(context.removed) do
                if removed_card:is_suit("Hearts") then _hearts = _hearts + 1 end
            end
            if _hearts > 0 then
                card.ability.extra.xmult = card.ability.extra.xmult + _hearts * card.ability.extra.xmult_mod
                return { message = localize { type = 'variable', key = 'a_xmult', vars = { card.ability.extra.xmult } } }
            end
        end
        if context.joker_main then
            return {
                xmult = card.ability.extra.xmult
            }
        end
	end,
	pronouns = "they_them"
}

local skye_areas = {}

SMODS.Joker {
    key = "skye", --A dubious little creature, getting up to mischief. This is no good.
	atlas = "zero_jokers",
    pos = { x = 9, y = 2 },
	soul_pos = { x = 9, y = 3 },
    rarity = 4,
    blueprint_compat = true,
    cost = 20,
	unlocked = false,
	unlock_condition = { type = '', extra = '', hidden = true },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue+1] = G.P_CENTERS.c_zero_earth
    end,
	calculate = function(self, card, context)
        if context.beat_boss and context.main_eval and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
			G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
            G.E_MANAGER:add_event(Event({
                func = (function()
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            SMODS.add_card {
                                set = 'Elemental',
                                key = 'c_zero_earth'
                            }
                            G.GAME.consumeable_buffer = 0
                            return true
                        end
                    }))
                    SMODS.calculate_effect({ message = localize('k_plus_elemental'), colour = G.C.SECONDARY_SET.Elemental },
                        context.blueprint_card or card)
                    return true
                end)
            }))
            return nil, true
		end
		if context.check_enhancement and context.other_card.ability.set == "Enhanced" then
			local ret = {}
			local other = context.other_card
			local areas = skye_areas
			areas[1], areas[2] = G.hand.cards, G.play.cards
			for a = 1, 2 do
				local cards = areas[a]
				for i = 1, #cards do
					local v = cards[i]
					local key = v.config.center.key
					if v ~= other and key ~= "c_base" then
						ret[key] = true
					end
				end
			end
			return ret
		end
	end,
	pronouns = "any_all"
}

--patron jokers
SMODS.Rarity({
	key = "patron",
	loc_txt = {name = "Patron"},
	badge_colour = SMODS.Gradients.zero_patron
})

SMODS.Joker {
    key = "mizzo",
	atlas = "zero_patrons",
    pos = { x = 0, y = 0 },
	soul_pos = { x = 0, y = 1 },
    rarity = "zero_patron",
    cost = 20,
	unlocked = false,
	config = { extra = { hands = {} } },
	calculate = function(self, card, context)
		if context.using_consumeable and ((context.consumeable.ability.set == "Planet" and context.consumeable.ability.hand_type) or context.consumeable.config.center.key == "c_black_hole") then
			local to_upgrade
			local times
			if context.consumeable.ability.hand_type then
				card.ability.extra.hands[context.consumeable.ability.hand_type] = (card.ability.extra.hands[context.consumeable.ability.hand_type] or 0) + 1
				to_upgrade = context.consumeable.ability.hand_type
				times = card.ability.extra.hands[context.consumeable.ability.hand_type]
			else
				card.ability.extra.hands["all"] = (card.ability.extra.hands["all"] or 0) + 1
				times = card.ability.extra.hands["all"]
			end
			SMODS.calculate_effect({ message = localize('k_upgrade_ex') }, card)
            if to_upgrade then
				SMODS.upgrade_poker_hands { hands = to_upgrade, level_up = times, from = card }
			else
				update_hand_text({ sound = 'button', volume = 0.7, pitch = 0.8, delay = 0.3 },
					{ handname = localize('k_all_hands'), chips = '...', mult = '...', level = '' })
				G.E_MANAGER:add_event(Event({
					trigger = 'after',
					delay = 0.2,
					func = function()
						play_sound('tarot1')
						card:juice_up(0.8, 0.5)
						G.TAROT_INTERRUPT_PULSE = true
						return true
					end
				}))
				update_hand_text({ delay = 0 }, { mult = '+', StatusText = true })
				G.E_MANAGER:add_event(Event({
					trigger = 'after',
					delay = 0.9,
					func = function()
						play_sound('tarot1')
						card:juice_up(0.8, 0.5)
						return true
					end
				}))
				update_hand_text({ delay = 0 }, { chips = '+', StatusText = true })
				G.E_MANAGER:add_event(Event({
					trigger = 'after',
					delay = 0.9,
					func = function()
						play_sound('tarot1')
						card:juice_up(0.8, 0.5)
						G.TAROT_INTERRUPT_PULSE = nil
						return true
					end
				}))
				update_hand_text({ sound = 'button', volume = 0.7, pitch = 0.9, delay = 0 }, { level = '+' .. times })
				delay(1.3)
				SMODS.upgrade_poker_hands({ instant = true, level_up = times })
				update_hand_text({ sound = 'button', volume = 0.7, pitch = 1.1, delay = 0 },
					{ mult = 0, chips = 0, handname = '', level = '' })
			end
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_black_hole_sun" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "she_any"
}

SMODS.Joker {
    key = "lumistratos",
	atlas = "zero_patrons",
    pos = { x = 1, y = 0 },
	soul_pos = { x = 1, y = 1 },
    rarity = "zero_patron",
    cost = 20,
	unlocked = false,
	config = { extra = { hands = {} } },
	calculate = function(self, card, context)
		if context.selling_card and context.card.ability.set == "Joker" and context.card ~= card then
			if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
				G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
				G.E_MANAGER:add_event(Event({
				trigger = 'before',
				delay = 0.0,
				func = (function()
					local card = create_card('Prestige',G.consumeables, nil, nil, nil, nil, nil, 'lumistratos')
					card:add_to_deck()
					G.consumeables:emplace(card)
					G.GAME.consumeable_buffer = 0
					return true
				end)}))
				return {
				message = localize('k_plus_prestige'),
				colour = G.C.SECONDARY_SET.Spectral,
				card = card
				}
			end
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_edge_of_space" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "she_they"
}

SMODS.Joker {
    key = "tachtyk",
	atlas = "zero_patrons",
    pos = { x = 3, y = 0 },
	soul_pos = { x = 3, y = 1 },
    rarity = "zero_patron",
    blueprint_compat = true,
    cost = 20,
	unlocked = false,
	config = { extra = { xmult = 1, xmult_gain = 0.2 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.xmult_gain, card.ability.extra.xmult, localize('Spades', 'suits_plural'), colours = { G.C.SUITS.Spades } } }
	end,
	calculate = function(self, card, context)
		if context.destroy_card and (context.cardarea == G.play or context.cardarea == 'unscored') and not context.blueprint
			and not context.destroy_card:is_suit('Spades') then
			return { remove = true }
		end
		if context.remove_playing_cards and not context.blueprint and context.removed and #context.removed > 0 then
			card.ability.extra.xmult = card.ability.extra.xmult + card.ability.extra.xmult_gain * #context.removed
			return {
				message = localize('k_upgrade_ex'),
				colour = G.C.MULT
			}
		end
		if context.joker_main then
			return {
				xmult = card.ability.extra.xmult
			}
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_most_dangerous_game" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "she_he"
}

SMODS.Joker {
    key = "avide",
	atlas = "zero_patrons",
    pos = { x = 2, y = 0 },
	soul_pos = { x = 2, y = 1 },
    rarity = "zero_patron",
    blueprint_compat = true,
    cost = 20,
	unlocked = false,
	discovered = false,
	config = { extra = { xmult = 1, xmult_gain = 0.1, odds = 4 } },
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
		local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'zero_avide')
		return { vars = { numerator, denominator, localize('Clubs', 'suits_plural'), card.ability.extra.xmult_gain, card.ability.extra.xmult, colours = { G.C.SUITS.Clubs } } }
	end,
	calculate = function(self, card, context)
		if context.individual and context.cardarea == G.play and context.other_card:is_suit('Clubs')
			and SMODS.pseudorandom_probability(card, 'zero_avide', 1, card.ability.extra.odds, 'zero_avide') then
			G.E_MANAGER:add_event(Event({
				func = function()
					SMODS.add_card({ set = 'Food', area = G.jokers, edition = 'e_negative', key_append = 'zero_avide' })
					return true
				end
			}))
			return {
				message = localize('k_plus_joker'),
				colour = G.C.BLUE,
				message_card = context.blueprint_card or card
			}
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_forever_feast" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "he_any"
}

SMODS.Joker {
    key = "conlasse",
	atlas = "zero_patrons",
    pos = { x = 0, y = 2 },
	soul_pos = { x = 0, y = 3 },
    rarity = "zero_patron",
    blueprint_compat = true,
    cost = 20,
	unlocked = false,
	config = { extra = { dollars = 1 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.dollars, localize('Diamonds', 'suits_plural'), colours = { G.C.SUITS.Diamonds } } }
	end,
	calculate = function(self, card, context)
		if context.individual and context.cardarea == G.play and context.other_card:is_suit('Diamonds') then
			return {
				dollars = card.ability.extra.dollars
			}
		end
	end,
	calc_dollar_bonus = function(self, card)
		if G.GAME.modifiers.no_interest then return end
		local over_cap = math.floor(G.GAME.dollars / 5) - G.GAME.interest_cap / 5
		if over_cap > 0 then
			return G.GAME.interest_amount * over_cap, { text = localize('k_zero_conlasse_payout') }
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_glittering_golden" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "she_her"
}

local function zero_ivan_clear_areas()
	if G.zero_ivan_areas then
		for _, area in ipairs(G.zero_ivan_areas) do
			area:remove()
		end
		G.zero_ivan_areas = nil
	end
end

local ivan_exit_overlay = G.FUNCS.exit_overlay_menu
G.FUNCS.exit_overlay_menu = function(...)
	zero_ivan_clear_areas()
	return ivan_exit_overlay(...)
end

local function zero_ivan_button(label, func, ref, colour)
	return {
		n = G.UIT.C,
		config = { ref_table = ref, align = "cm", padding = 0.08, minw = 0.5, r = 0.08, hover = true, shadow = true, colour = colour, button = func },
		nodes = {
			{ n = G.UIT.T, config = { text = label, colour = G.C.UI.TEXT_LIGHT, scale = 0.35, shadow = true } }
		}
	}
end

G.FUNCS.zero_ivan_scroll = function(e)
	local ivan = e.config.ref_table
	local lines = ivan.ability.immutable.copied_jokers
	local ink = HEX("3B2A1A")
	zero_ivan_clear_areas()
	G.zero_ivan_areas = {}

	local columns = {}
	for i = 1, ivan.ability.extra.lines do
		local src = lines[i]
		local rows = {}
		if src then
			local area = CardArea(0, 0, G.CARD_W * 0.95, G.CARD_H * 0.95,
				{ card_limit = 1, type = "title", highlight_limit = 0 })
			G.zero_ivan_areas[#G.zero_ivan_areas + 1] = area
			area:emplace(zero_display_copy(src, area))

			local buttons = {}
			if i > 1 then
				buttons[#buttons + 1] = zero_ivan_button("<", "zero_ivan_shift", { ivan = ivan, index = i, step = -1 }, G.C.BLUE)
			end
			buttons[#buttons + 1] = zero_ivan_button(localize("b_zero_erase"), "zero_ivan_erase", { ivan = ivan, index = i }, G.C.RED)
			if i < #lines then
				buttons[#buttons + 1] = zero_ivan_button(">", "zero_ivan_shift", { ivan = ivan, index = i, step = 1 }, G.C.BLUE)
			end

			rows[1] = { n = G.UIT.R, config = { align = "cm", padding = 0.05 }, nodes = {
				{ n = G.UIT.O, config = { object = area } }
			} }
			rows[2] = { n = G.UIT.R, config = { align = "cm", padding = 0.05, maxw = G.CARD_W * 0.95 }, nodes = {
				{ n = G.UIT.T, config = { text = localize({ type = "name_text", key = src.config.center.key, set = "Joker" }), scale = 0.35, colour = ink, maxw = G.CARD_W * 0.95 } }
			} }
			rows[3] = { n = G.UIT.R, config = { align = "cm", padding = 0.05 }, nodes = buttons }
		else
			rows[1] = { n = G.UIT.R, config = { align = "cm", padding = 0.05 }, nodes = {
				{ n = G.UIT.C, config = { align = "cm", minw = G.CARD_W * 0.95, minh = G.CARD_H * 0.95, r = 0.1, colour = { 0, 0, 0, 0.12 } }, nodes = {
					{ n = G.UIT.T, config = { text = localize("k_zero_scroll_blank"), scale = 0.4, colour = { ink[1], ink[2], ink[3], 0.5 } } }
				} }
			} }
		end
		columns[#columns + 1] = { n = G.UIT.C, config = { align = "tm", padding = 0.12 }, nodes = rows }
	end

	G.SETTINGS.paused = true
	G.FUNCS.overlay_menu({
		definition = create_UIBox_generic_options({
			colour = HEX("D9C79A"),
			outline_colour = HEX("8A6A3C"),
			contents = {
				{ n = G.UIT.R, config = { align = "cm", padding = 0.05 }, nodes = {
					{ n = G.UIT.T, config = { text = localize("k_zero_scroll_title"), scale = 0.6, colour = ink } }
				} },
				{ n = G.UIT.R, config = { align = "cm", padding = 0.1 }, nodes = columns },
			}
		})
	})
end

G.FUNCS.zero_ivan_shift = function(e)
	local ref = e.config.ref_table
	local lines = ref.ivan.ability.immutable.copied_jokers
	local target = ref.index + ref.step
	if lines[target] then
		lines[ref.index], lines[target] = lines[target], lines[ref.index]
	end
	G.FUNCS.zero_ivan_scroll({ config = { ref_table = ref.ivan } })
end

G.FUNCS.zero_ivan_erase = function(e)
	local ref = e.config.ref_table
	local erased = table.remove(ref.ivan.ability.immutable.copied_jokers, ref.index)
	if erased then
		erased:remove()
	end
	play_sound('paper1', 0.9 + math.random() * 0.2)
	G.FUNCS.zero_ivan_scroll({ config = { ref_table = ref.ivan } })
end

SMODS.Joker {
	key = "ivan",
	atlas = "zero_patrons",
	pos = { x = 1, y = 2 },
	soul_pos = { x = 1, y = 3 },
	rarity = "zero_patron",
	cost = 20,
	unlocked = false,
	blueprint_compat = true,
	zero_view_button = { button = "zero_ivan_scroll", label = "b_zero_scroll" },
	config = { extra = { lines = 3 }, immutable = { copied_jokers = {} } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.lines, #card.ability.immutable.copied_jokers } }
	end,
	calculate = function(self, card, context)
		if context.blueprint then
			for _, copier in ipairs(context.blueprint_copiers_stack or {}) do
				if copier == card then return end
			end
		end
		local lines = card.ability.immutable.copied_jokers
		local returns = {}
		for _, copied in ipairs(lines) do
			returns[#returns + 1] = SMODS.blueprint_effect(card, copied, context)
		end
		if not context.blueprint and context.end_of_round and context.game_over == false and context.main_eval and #lines < card.ability.extra.lines then
			local written = {}
			for _, line in ipairs(lines) do
				written[line.config.center.key] = true
			end
			local pool = {}
			for _, joker in ipairs(G.jokers.cards) do
				if joker ~= card and joker.config.center.blueprint_compat and not written[joker.config.center.key] then
					pool[#pool + 1] = joker
				end
			end
			if #pool > 0 then
				local copied = copy_card((pseudorandom_element(pool, pseudoseed('zero_ivan'))))
				copied.T.x = -1000
				copied.T.y = -1000
				copied.VT.x = -1000
				copied.VT.y = -1000
				lines[#lines + 1] = copied
				returns[#returns + 1] = { message = localize('k_zero_written_ex'), colour = G.C.GREEN, card = card }
			end
		end
		return SMODS.merge_effects(returns)
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_dont_forget_me" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "it_they"
}


SMODS.Joker {
	key = "reffa",
	atlas = "zero_patrons",
	pos = { x = 2, y = 2 },
	soul_pos = { x = 2, y = 3 },
	rarity = "zero_patron",
	blueprint_compat = true,
	cost = 20,
	unlocked = false,
	config = { extra = { xmult = 1, xmult_gain = 0.1 } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.xmult_gain, card.ability.extra.xmult } }
	end,
	calculate = function(self, card, context)
		if not context.blueprint then
			if context.end_of_round and context.game_over == false and context.main_eval then
				local dreams = G.GAME.current_round.hands_left + G.GAME.current_round.discards_left
				if dreams > 0 then
					card.ability.extra.xmult = card.ability.extra.xmult + card.ability.extra.xmult_gain * dreams
					return {
						message = localize('k_upgrade_ex'),
						colour = G.C.MULT
					}
				end
			elseif context.skip_blind then
				card.ability.extra.xmult_gain = card.ability.extra.xmult_gain * 2
				return {
					message = localize('k_upgrade_ex'),
					colour = G.C.MULT
				}
			end
		end
		if context.joker_main then
			return {
				xmult = card.ability.extra.xmult
			}
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_lotus_eater" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "she_any"
}


local function zero_egeo_orbit(card, shift)
	local cards = G.jokers.cards
	local others = {}
	for _, joker in ipairs(cards) do
		if joker ~= card then
			others[#others + 1] = joker
		end
	end
	if #others == 0 then return false end
	if shift then
		table.insert(others, 1, table.remove(others))
	end
	local slot = math.ceil((#others + 1) / 2)
	local changed = shift or cards[slot] ~= card
	if not changed then return false end
	table.insert(others, slot, card)
	for i = 1, #others do
		cards[i] = others[i]
	end
	G.jokers:set_ranks()
	return true
end

SMODS.Joker {
	key = "egeo",
	atlas = "zero_patrons",
	pos = { x = 3, y = 2 },
	soul_pos = { x = 3, y = 3 },
	rarity = "zero_patron",
	blueprint_compat = false,
	cost = 20,
	unlocked = false,
	config = { extra = { xmult = 1, xmult_gain = 0.25, best = 0 } },
	loc_vars = function(self, info_queue, card)
		local best = G.GAME and G.GAME.round_scores and G.GAME.round_scores.hand and G.GAME.round_scores.hand.amt or 0
		return { vars = { card.ability.extra.xmult_gain, card.ability.extra.xmult, number_format(best) } }
	end,
	in_pool = function(self, args)
		return not next(SMODS.find_card('j_zero_egeo'))
	end,
	add_to_deck = function(self, card, from_debuff)
		if from_debuff then return end
		for _, joker in ipairs(SMODS.find_card('j_zero_egeo')) do
			if joker ~= card then
				G.E_MANAGER:add_event(Event({
					func = function()
						if not card.REMOVED and not card.getting_sliced then
							card.getting_sliced = true
							card:start_dissolve()
						end
						return true
					end
				}))
				break
			end
		end
	end,
	update = function(self, card, dt)
		if card.area == G.jokers and not card.REMOVED and not (G.CONTROLLER and G.CONTROLLER.dragging.target)
			and #G.jokers.cards > 1 and SMODS.find_card('j_zero_egeo')[1] == card then
			zero_egeo_orbit(card, false)
		end
	end,
	calculate = function(self, card, context)
		if context.before and not context.blueprint then
			card.ability.extra.best = G.GAME.round_scores.hand.amt
		end
		if context.joker_main then
			return {
				xmult = card.ability.extra.xmult
			}
		end
		if context.after and not context.blueprint then
			local ret
			if G.GAME.round_scores.hand.amt > card.ability.extra.best then
				card.ability.extra.xmult = card.ability.extra.xmult + card.ability.extra.xmult_gain
				ret = {
					message = localize('k_upgrade_ex'),
					colour = G.C.MULT
				}
			end
			if card.area == G.jokers and SMODS.find_card('j_zero_egeo')[1] == card then
				G.E_MANAGER:add_event(Event({
					func = function()
						if zero_egeo_orbit(card, true) then
							card:juice_up(0.3, 0.3)
							play_sound('cardSlide1')
						end
						return true
					end
				}))
			end
			return ret
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_world_revolving" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "any_all"
}


SMODS.Joker {
	key = "orched",
	atlas = "zero_patrons",
	pos = { x = 0, y = 4 },
	soul_pos = { x = 0, y = 5 },
	rarity = "zero_patron",
	blueprint_compat = true,
	cost = 20,
	unlocked = false,
	config = { extra = { xmult = 1.2, suit = 'Hearts' } },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.xmult, localize(card.ability.extra.suit, 'suits_plural'), colours = { G.C.SUITS[card.ability.extra.suit] } } }
	end,
	set_sprites = function(self, card, front)
		if card.children.floating_sprite and zero_config.sfw_orched then
			card.children.floating_sprite:set_sprite_pos({ x = 1, y = 5 })
		end
	end,
	calculate = function(self, card, context)
		local suit = card.ability.extra.suit
		if context.individual and context.cardarea == G.play and context.other_card:is_suit(suit) then
			local targets = {}
			for _, held in ipairs(G.hand.cards) do
				if not held:is_suit(suit) and not SMODS.has_no_suit(held) then
					targets[#targets + 1] = held
				end
			end
			if #targets > 0 then
				local target = pseudorandom_element(targets, pseudoseed('zero_orched'))
				SMODS.change_base(target, suit, nil, true)
				G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function() target:flip(); play_sound('card1', 1); target:juice_up(0.3, 0.3) return true end }))
				G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function() target:set_sprites(target.config.center, target.config.card) return true end }))
				G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function() target:flip(); play_sound('tarot2', 1); target:juice_up(0.3, 0.3) return true end }))
				return {
					message = localize('k_zero_seduced_ex'),
					colour = G.C.SUITS[suit],
					message_card = target
				}
			end
		end
		if context.individual and context.cardarea == G.hand and not context.end_of_round and context.other_card:is_suit(suit) then
			if context.other_card.debuff then
				return {
					message = localize('k_debuffed'),
					colour = G.C.RED
				}
			end
			return {
				xmult = card.ability.extra.xmult
			}
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_love_me_forever" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "any_all"
}


local zero_kana_sins = { "wrath", "greed", "gluttony", "lust", "envy", "sloth", "pride" }

local function zero_kana_roll_sin(card)
	local options = {}
	for _, sin in ipairs(zero_kana_sins) do
		if sin ~= card.ability.extra.sin then
			options[#options + 1] = sin
		end
	end
	card.ability.extra.sin = pseudorandom_element(options, pseudoseed('zero_kana_sin'))
end

SMODS.Joker {
	key = "kana",
	atlas = "zero_patrons",
	pos = { x = 2, y = 4 },
	soul_pos = { x = 2, y = 5 },
	rarity = "zero_patron",
	blueprint_compat = true,
	cost = 20,
	unlocked = false,
	config = { extra = { sin = "wrath", suit = "zero_Brights", xmult = 1.5, dollars = 2, odds = 4, chips = 10 } },
	loc_vars = function(self, info_queue, card)
		local extra = card.ability.extra
		local colours = { G.C.SUITS[extra.suit] }
		local numerator, denominator = SMODS.get_probability_vars(card, 1, extra.odds, 'zero_kana')
		info_queue[#info_queue + 1] = { set = "Other", key = "zero_kana_" .. extra.sin, vars = { extra.xmult, extra.dollars, numerator, denominator, extra.chips, colours = colours } }
		return { vars = { localize(extra.suit, 'suits_plural'), localize('k_zero_sin_' .. extra.sin), colours = colours } }
	end,
	add_to_deck = function(self, card, from_debuff)
		if not from_debuff then
			zero_kana_roll_sin(card)
		end
	end,
	calculate = function(self, card, context)
		local extra = card.ability.extra
		local sin = extra.sin
		if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
			zero_kana_roll_sin(card)
			return {
				message = localize('k_zero_sin_' .. extra.sin),
				colour = G.C.PATRON
			}
		end
		if sin == "envy" and context.repetition and context.cardarea == G.play and context.other_card:is_suit(extra.suit) then
			return {
				repetitions = 1
			}
		end
		if sin == "sloth" and context.individual and context.cardarea == G.hand and not context.end_of_round and context.other_card:is_suit(extra.suit) then
			if context.other_card.debuff then
				return {
					message = localize('k_debuffed'),
					colour = G.C.RED
				}
			end
			return {
				xmult = extra.xmult
			}
		end
		if context.individual and context.cardarea == G.play and context.other_card:is_suit(extra.suit) then
			if sin == "wrath" then
				return {
					xmult = extra.xmult
				}
			elseif sin == "greed" then
				return {
					dollars = extra.dollars
				}
			elseif sin == "gluttony" then
				if SMODS.pseudorandom_probability(card, 'zero_kana', 1, extra.odds, 'zero_kana') then
					G.E_MANAGER:add_event(Event({
						func = function()
							SMODS.add_card({ set = 'Food', area = G.jokers, edition = 'e_negative', key_append = 'zero_kana' })
							return true
						end
					}))
					return {
						message = localize('k_plus_joker'),
						colour = G.C.BLUE,
						message_card = context.blueprint_card or card
					}
				end
			elseif sin == "lust" then
				local targets = {}
				for _, held in ipairs(G.hand.cards) do
					if not held:is_suit(extra.suit) and not SMODS.has_no_suit(held) then
						targets[#targets + 1] = held
					end
				end
				if #targets > 0 then
					local target = pseudorandom_element(targets, pseudoseed('zero_kana_lust'))
					SMODS.change_base(target, extra.suit, nil, true)
					G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function() target:flip(); play_sound('card1', 1); target:juice_up(0.3, 0.3) return true end }))
					G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function() target:set_sprites(target.config.center, target.config.card) return true end }))
					G.E_MANAGER:add_event(Event({ trigger = 'after', delay = 0.1, func = function() target:flip(); play_sound('tarot2', 1); target:juice_up(0.3, 0.3) return true end }))
					return {
						message = localize('k_zero_seduced_ex'),
						colour = G.C.SUITS[extra.suit],
						message_card = target
					}
				end
			elseif sin == "pride" then
				context.other_card.ability.perma_bonus = (context.other_card.ability.perma_bonus or 0) + extra.chips
				return {
					message = localize('k_upgrade_ex'),
					colour = G.C.CHIPS,
					message_card = context.other_card
				}
			end
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_50000_shades_of_grey" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "they_he"
}


SMODS.Sticker {
	key = "dreaming",
	hide_badge = true,
	sets = { Joker = true },
	rate = 0,
	should_apply = false,
	no_collection = true,
	draw = function(self, card, layer) end,
	apply = function(self, card, val)
		card.ability[self.key] = val
		card:set_cost()
	end
}

function zero_wake_dreams()
	local dreams = {}
	for _, joker in ipairs(G.jokers.cards) do
		if joker.ability.zero_dreaming and not joker.getting_sliced then
			dreams[#dreams + 1] = joker
		end
	end
	if #dreams > 0 then
		SMODS.destroy_cards(dreams, true)
	end
end

local zero_mod_calculate = SMODS.current_mod.calculate
SMODS.current_mod.calculate = function(self, context)
	if context.end_of_round and not context.individual and not context.repetition and G.jokers then
		G.E_MANAGER:add_event(Event({
			func = function()
				zero_wake_dreams()
				return true
			end
		}))
	end
	if zero_mod_calculate then
		return zero_mod_calculate(self, context)
	end
end

local function zero_dream_targets()
	local targets = {}
	for _, joker in ipairs(G.jokers.cards) do
		local center = joker.config.center
		if center.set == "Joker" and center.key ~= "j_zero_suzerann" and center.rarity ~= "zero_secret"
			and not joker.ability.zero_dreaming and not joker.getting_sliced then
			targets[#targets + 1] = joker
		end
	end
	return targets
end

SMODS.Joker {
	key = "suzerann",
	atlas = "zero_patrons",
	pos = { x = 3, y = 4 },
	soul_pos = { x = 3, y = 5 },
	rarity = "zero_patron",
	blueprint_compat = true,
	cost = 20,
	unlocked = false,
	loc_vars = function(self, info_queue, card)
		info_queue[#info_queue + 1] = G.P_CENTERS.e_zero_dream
	end,
	calculate = function(self, card, context)
		if context.press_play and #zero_dream_targets() > 0 then
			G.E_MANAGER:add_event(Event({
				func = function()
					local targets = zero_dream_targets()
					if #targets == 0 then return true end
					local dream = copy_card(pseudorandom_element(targets, pseudoseed('zero_suzerann')), nil, nil, nil, true)
					for _, sticker in ipairs({ 'eternal', 'perishable', 'rental' }) do
						dream.ability[sticker] = nil
					end
					dream:set_edition('e_zero_dream', true, true)
					dream:add_sticker('zero_dreaming', true)
					dream:add_to_deck()
					G.jokers:emplace(dream)
					dream:start_materialize({ G.C.PATRON })
					return true
				end
			}))
			return {
				message = localize('k_zero_dreaming'),
				colour = G.C.PATRON
			}
		end
	end,
	check_for_unlock = function(self, args)
		if args.type == 'win_challenge' and G.GAME.challenge == "c_zero_another_time_another_place" then
			self.challenge_bypass = true
			unlock_card(self)
			discover_card(self)
		end
	end,
	pronouns = "they_it"
}

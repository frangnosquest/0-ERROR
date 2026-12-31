local function zero_credit_sections()
  return {
    {
      title = "Developers",
      colour = G.C.GREEN,
      text = G.C.WHITE,
      shader = "zero_matrix_badge",
      people = {
        { name = "Notmario" },
        { name = "AutumMood" },
        { name = "YouhWithAnH" },
        { name = "Freh", button = "zero_freh_click" },
      }
    },
    {
      title = "Bejeweled Mode",
      colour = G.C.RAINBOW,
      text = G.C.UI.TEXT_DARK,
      people = {
        { name = "pi_cubed" },
      }
    },
    {
      title = "Artists",
      colour = G.C.PATRON,
      text = G.C.WHITE,
      people = {
        { name = "missingnumber", role = "lead artist" },
        { name = "cassknows", role = "edition shaders" },
      }
    },
    {
      title = localize('b_music'),
      colour = G.C.BLUE,
      text = G.C.WHITE,
      people = {
        { name = "missingnumber", role = "lead composer" },
      }
    },
  }
end

local function zero_credit_chip(person)
  local nodes = {
    { n = G.UIT.R, config = { align = 'cm' }, nodes = {
      { n = G.UIT.T, config = { text = person.name, colour = G.C.WHITE, scale = 0.42, shadow = true } }
    } }
  }
  if person.role then
    nodes[#nodes + 1] = { n = G.UIT.R, config = { align = 'cm' }, nodes = {
      { n = G.UIT.T, config = { text = person.role, colour = G.C.UI.TEXT_INACTIVE, scale = 0.28 } }
    } }
  end
  local chip = {
    n = G.UIT.C,
    config = { align = 'cm', padding = 0.07, minw = 2.2, r = 0.08, colour = darken(G.C.BLACK, 0.2), emboss = 0.04, outline = 1, outline_colour = G.C.JOKER_GREY },
    nodes = nodes
  }
  if person.button then
    chip = { n = G.UIT.C, config = { align = 'cm', padding = 0, button = person.button, button_dist = 0 }, nodes = { chip } }
  end
  return chip
end

local ZERO_DEBUG_CLICKS = 10

local function zero_secret_centers()
  local list = {}
  for _, v in ipairs(G.P_CENTER_POOLS.Joker) do
    if v.rarity == "zero_secret" then
      list[#list + 1] = v
    end
  end
  return list
end

local function zero_debug_unlock(center)
  center.unlocked = true
  center.discovered = true
  center.no_collection = false
end

local function zero_debug_save()
  set_discover_tallies()
  G:save_progress()
  G.FILE_HANDLER.force = true
end

local function zero_debug_menu()
  local secrets = zero_secret_centers()
  G.zero_debug_index = math.max(1, math.min(G.zero_debug_index or 1, #secrets))
  local center = secrets[G.zero_debug_index]

  local selector = { n = G.UIT.R, config = { align = 'cm', padding = 0.1 }, nodes = {
    { n = G.UIT.T, config = { text = "No Secret Jokers found", scale = 0.4, colour = G.C.UI.TEXT_INACTIVE } }
  } }
  local unlock_one = nil

  if center then
    local area = CardArea(0, 0, G.CARD_W, G.CARD_H, { card_limit = 1, type = 'title', highlight_limit = 0, collection = true })
    local card = Card(0, 0, G.CARD_W, G.CARD_H, G.P_CARDS.empty, center, { bypass_discovery_center = true, bypass_discovery_ui = true, bypass_lock = true })
    if not center.unlocked then
      card:set_edition("e_zero_occult", true, true)
    end
    area:emplace(card)

    local status, status_colour = "Locked", G.C.RED
    if center.unlocked and center.discovered then
      status, status_colour = "Unlocked", G.C.GREEN
    elseif center.unlocked then
      status, status_colour = "Unlocked, not discovered", G.C.ORANGE
    end
    selector = { n = G.UIT.R, config = { align = 'cm', padding = 0.1 }, nodes = {
      UIBox_button({ button = 'zero_debug_prev', label = { "<" }, minw = 0.8, minh = 0.8, colour = G.C.RED, col = true }),
      { n = G.UIT.C, config = { align = 'cm', padding = 0.1, minw = 3.4 }, nodes = {
        { n = G.UIT.R, config = { align = 'cm' }, nodes = { { n = G.UIT.O, config = { object = area } } } },
        { n = G.UIT.R, config = { align = 'cm', padding = 0.05 }, nodes = {
          { n = G.UIT.T, config = { text = localize({ type = 'name_text', set = 'Joker', key = center.key }), scale = 0.4, colour = G.C.UI.TEXT_LIGHT, shadow = true } }
        } },
        { n = G.UIT.R, config = { align = 'cm' }, nodes = {
          { n = G.UIT.T, config = { text = status, scale = 0.32, colour = status_colour } }
        } },
        { n = G.UIT.R, config = { align = 'cm' }, nodes = {
          { n = G.UIT.T, config = { text = G.zero_debug_index .. " / " .. #secrets, scale = 0.3, colour = G.C.UI.TEXT_INACTIVE } }
        } },
      } },
      UIBox_button({ button = 'zero_debug_next', label = { ">" }, minw = 0.8, minh = 0.8, colour = G.C.RED, col = true }),
    } }
    unlock_one = { n = G.UIT.R, config = { align = 'cm', padding = 0.05 }, nodes = {
      UIBox_button({ button = 'zero_debug_unlock_one', label = { "Unlock this Secret Joker" }, minw = 4.6, colour = G.C.BLUE })
    } }
  end

  return create_UIBox_generic_options({ contents = {
    { n = G.UIT.R, config = { align = 'cm', padding = 0.1 }, nodes = {
      { n = G.UIT.T, config = { text = "Debug Menu", scale = 0.6, colour = G.C.UI.TEXT_LIGHT, shadow = true } }
    } },
    { n = G.UIT.R, config = { align = 'cm', padding = 0.05 }, nodes = {
      UIBox_button({ button = 'zero_debug_unlock_all', label = { "Unlock all Secret Jokers" }, minw = 4.6, colour = G.C.GREEN })
    } },
    { n = G.UIT.R, config = { align = 'cm', padding = 0.15, r = 0.1, colour = G.C.BLACK, emboss = 0.05 }, nodes = {
      { n = G.UIT.C, config = { align = 'cm' }, nodes = { selector, unlock_one } }
    } },
  } })
end

local function zero_debug_open()
  G.FUNCS.overlay_menu({ definition = zero_debug_menu() })
end

local ZERO_QUIZ_ANSWER = { "BLUE", "RED", "BLUE", "YELLOW" }

local function zero_quiz_option(word, text_colour)
  return { n = G.UIT.R, config = { align = 'cm', padding = 0.08 }, nodes = {
    UIBox_button({ button = 'zero_quiz_press', ref_table = { word = word }, label = { word }, minw = 3.4, minh = 1, scale = 0.65, colour = G.C.L_BLACK, text_colour = text_colour })
  } }
end

local function zero_quiz_menu()
  return create_UIBox_generic_options({ contents = {
    { n = G.UIT.R, config = { align = 'cm', padding = 0.1 }, nodes = {
      { n = G.UIT.C, config = { align = 'cm', padding = 0.1 }, nodes = {
        { n = G.UIT.R, config = { align = 'cm' }, nodes = {
          { n = G.UIT.T, config = { text = "CAN YOU ", scale = 0.7, colour = G.C.UI.TEXT_LIGHT, shadow = true } },
          { n = G.UIT.T, config = { text = "STILL", scale = 0.7, colour = G.C.RED, shadow = true } },
        } },
        { n = G.UIT.R, config = { align = 'cm' }, nodes = {
          { n = G.UIT.T, config = { text = "REMEMBER?", scale = 0.7, colour = G.C.UI.TEXT_LIGHT, shadow = true } },
        } },
      } },
    } },
    { n = G.UIT.R, config = { align = 'cm', padding = 0.15, r = 0.1, colour = G.C.BLACK, emboss = 0.05 }, nodes = {
      { n = G.UIT.C, config = { align = 'cm', padding = 0.1 }, nodes = {
        zero_quiz_option("RED", G.C.GREEN),
        zero_quiz_option("GREEN", G.C.RED),
        zero_quiz_option("ORANGE", G.C.BLUE),
      } },
      { n = G.UIT.C, config = { align = 'cm', padding = 0.1 }, nodes = {
        zero_quiz_option("YELLOW", HEX("FF4FD8")),
        zero_quiz_option("BLUE", G.C.ORANGE),
        zero_quiz_option("PINK", HEX("FFE14D")),
      } },
    } },
  } })
end

G.FUNCS.zero_freh_click = function(e)
  G.zero_freh_clicks = (G.zero_freh_clicks or 0) + 1
  if G.zero_freh_clicks >= ZERO_DEBUG_CLICKS then
    G.zero_freh_clicks = 0
    G.zero_quiz_progress = 0
    play_sound('tarot1')
    G.FUNCS.overlay_menu({ definition = zero_quiz_menu() })
  end
end

G.FUNCS.zero_quiz_press = function(e)
  local word = e.config.ref_table and e.config.ref_table.word
  local progress = (G.zero_quiz_progress or 0) + 1
  if word ~= ZERO_QUIZ_ANSWER[progress] then
    G.zero_quiz_progress = 0
    play_sound('cancel')
    G.FUNCS.exit_overlay_menu()
    return
  end
  G.zero_quiz_progress = progress
  if progress >= #ZERO_QUIZ_ANSWER then
    G.zero_quiz_progress = 0
    G.zero_debug_index = 1
    play_sound('tarot1')
    zero_debug_open()
  end
end

G.FUNCS.zero_debug_prev = function(e)
  local count = #zero_secret_centers()
  if count == 0 then return end
  G.zero_debug_index = (G.zero_debug_index or 1) - 1
  if G.zero_debug_index < 1 then G.zero_debug_index = count end
  zero_debug_open()
end

G.FUNCS.zero_debug_next = function(e)
  local count = #zero_secret_centers()
  if count == 0 then return end
  G.zero_debug_index = (G.zero_debug_index or 1) + 1
  if G.zero_debug_index > count then G.zero_debug_index = 1 end
  zero_debug_open()
end

G.FUNCS.zero_debug_unlock_one = function(e)
  local center = zero_secret_centers()[G.zero_debug_index or 1]
  if not center then return end
  zero_debug_unlock(center)
  zero_debug_save()
  play_sound('tarot1')
  zero_debug_open()
end

G.FUNCS.zero_debug_unlock_all = function(e)
  for _, center in ipairs(zero_secret_centers()) do
    zero_debug_unlock(center)
  end
  zero_debug_save()
  play_sound('tarot1')
  zero_debug_open()
end

local function zero_credit_card(section)
  local rows = {}
  local row
  for i, person in ipairs(section.people) do
    if i % 2 == 1 then
      row = { n = G.UIT.R, config = { align = 'cm', padding = 0.05 }, nodes = {} }
      rows[#rows + 1] = row
    end
    row.nodes[#row.nodes + 1] = { n = G.UIT.C, config = { padding = 0.04 }, nodes = { zero_credit_chip(person) } }
  end
  return {
    n = G.UIT.C,
    config = { align = 'tm', padding = 0.08, r = 0.12, minw = 5.2, minh = 2.3, colour = G.C.L_BLACK, emboss = 0.05 },
    nodes = {
      {
        n = G.UIT.R,
        config = { align = 'cm', padding = 0.07, r = 0.08, minw = 5, colour = section.colour, emboss = 0.04, shader = section.shader },
        nodes = { { n = G.UIT.T, config = { text = section.title, colour = section.text, scale = 0.55, shadow = section.text == G.C.WHITE } } }
      },
      { n = G.UIT.R, config = { align = 'cm', padding = 0.06 }, nodes = rows }
    }
  }
end

local function zero_credits_tab()
  local sections = zero_credit_sections()
  local nodes = {
    {
      n = G.UIT.R,
      config = { align = 'cm', padding = 0.1 },
      nodes = {
        { n = G.UIT.O, config = { object = DynaText({
          string = { "0 ERROR" },
          colours = { G.C.GREEN },
          scale = 0.9,
          float = true,
          shadow = true,
          bump = true,
          silent = true,
          pop_in = 0.4,
          pop_in_rate = 6
        }) } }
      }
    }
  }
  for i = 1, #sections, 2 do
    local pair = { zero_credit_card(sections[i]) }
    if sections[i + 1] then
      pair[#pair + 1] = zero_credit_card(sections[i + 1])
    end
    nodes[#nodes + 1] = { n = G.UIT.R, config = { align = 'cm', padding = 0.08 }, nodes = pair }
  end
  nodes[#nodes + 1] = {
    n = G.UIT.R,
    config = { align = 'cm', padding = 0.05 },
    nodes = { { n = G.UIT.T, config = { text = "Thank you for playing!", colour = G.C.UI.TEXT_INACTIVE, scale = 0.32 } } }
  }
  return {
    n = G.UIT.ROOT,
    config = { align = 'cm', padding = 0.1, emboss = 0.05, r = 0.1, colour = G.C.BLACK },
    nodes = nodes
  }
end

SMODS.current_mod.extra_tabs = function()
  return {
    {
      label = localize('b_credits'),
      tab_definition_function = zero_credits_tab
    },
    {
      label = '???',
      tab_definition_function = function()
        G.zero_soshi_page = 1
        G.zero_soshi_condition_met = false
        return G.UIDEF.zero_soshi_wrapper()
      end
    },
  }
end

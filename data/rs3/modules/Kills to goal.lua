-------------------------------------------------------------------------------
-- Module:Kills to goal
-- Backend for [[Calculator:Combat/Kills to goal]].
-- Computes how many kills of a monster are needed to reach XP/level goals in
-- one or more combat skills, honouring per-style XP splits and XP boosts.
-- The computation core is pure Lua; only p.main touches bucket/mw.
-------------------------------------------------------------------------------
local p = {}

-- ===========================================================================
-- XP table (standard skills, levels 1..120)
-- ===========================================================================
local MAX_LEVEL = 120
local MAX_XP = 200000000

local xpAtLevel = { 0 }
do
  local points = 0
  for lvl = 1, MAX_LEVEL - 1 do
    points = points + math.floor(lvl + 300 * 2 ^ (lvl / 7))
    xpAtLevel[lvl + 1] = math.floor(points / 4)
  end
end

function p._levelToXp(level)
  level = math.floor(tonumber(level) or 1)
  if level < 1 then level = 1 end
  if level > MAX_LEVEL then level = MAX_LEVEL end
  return xpAtLevel[level]
end

function p._levelFromXp(xp)
  xp = tonumber(xp) or 0
  for lvl = MAX_LEVEL, 2, -1 do
    if xpAtLevel[lvl] <= xp then return lvl end
  end
  return 1
end

-- XP still needed for one skill, or nil when no goal is set.
function p._xpNeeded(currentXp, goal, goalsAre)
  goal = tonumber(goal)
  if not goal or goal <= 0 then return nil end
  currentXp = tonumber(currentXp) or 0
  local goalXp
  if goalsAre == 'XP' then
    goalXp = math.min(math.floor(goal), MAX_XP)
  else
    goalXp = p._levelToXp(goal)
  end
  return math.max(0, goalXp - currentXp)
end

-- ===========================================================================
-- XP boosts — percentages verified against the wiki on 2026-07-14.
-- Editors: update values here when the game changes.
--   additive:       core burn buff (0-10%), free-form "other" %
--   multiplicative: clan avatar (3-6%), Torstol incense (0.5% x potency 0-4)
--   factors:        Bonus XP x2 (x2.5 with cinder core), Double XP event x2
-- ===========================================================================
function p._boostMultiplier(b)
  local additive = 1 + (tonumber(b.burn) or 0) / 100 + (tonumber(b.other) or 0) / 100
  local avatar = 1 + (tonumber(b.avatar) or 0) / 100
  local incense = 1 + (tonumber(b.incensePotency) or 0) * 0.5 / 100
  local bonus = 1
  if b.bonusXp then
    bonus = b.cinder and 2.5 or 2
  end
  local dxp = b.dxp and 2 or 1
  return additive * avatar * incense * bonus * dxp
end

-- ===========================================================================
-- Styles: which skills receive each style's combat XP, and kills per style
-- ===========================================================================
local SKILL_LABEL = {
  attack = 'Attack', strength = 'Strength', defence = 'Defence',
  magic = 'Magic', ranged = 'Ranged', necromancy = 'Necromancy',
  constitution = 'Constitution', slayer = 'Slayer',
}
local COMBAT_SKILLS = { 'attack', 'strength', 'defence', 'magic', 'ranged', 'necromancy' }
local STYLES = { 'Melee', 'Magic', 'Ranged', 'Necromancy' }

local function ceilSafe(x)
  return math.ceil(x - 1e-9)
end

function p._buildStyles(trains, defenceStyle)
  local sets = { Melee = {}, Magic = {}, Ranged = {}, Necromancy = {} }
  if trains.attack then table.insert(sets.Melee, 'attack') end
  if trains.strength then table.insert(sets.Melee, 'strength') end
  if trains.magic then table.insert(sets.Magic, 'magic') end
  if trains.ranged then table.insert(sets.Ranged, 'ranged') end
  if trains.necromancy then table.insert(sets.Necromancy, 'necromancy') end
  if sets[defenceStyle] then table.insert(sets[defenceStyle], 'defence') end
  return sets
end

-- Kills with one style so that every needy skill in its set reaches goal.
function p._styleKills(skillSet, needs, combatXpPerKill)
  local n = #skillSet
  if n == 0 or combatXpPerKill <= 0 then return 0, nil, 0 end
  local perSkill = combatXpPerKill / n
  local kills, binding = 0, nil
  for _, s in ipairs(skillSet) do
    local need = needs[s]
    if need and need > 0 then
      local k = ceilSafe(need / perSkill)
      if k > kills then kills, binding = k, s end
    end
  end
  return kills, binding, perSkill
end

-- ===========================================================================
-- Core computation (pure — no bucket/mw)
-- ===========================================================================
function p._compute(inputs, monster)
  local r = {
    monster = monster, styles = {}, warnings = {}, notes = {},
    combatKills = 0, extraKills = 0, extraFor = nil, totalKills = 0,
  }
  local mult = p._boostMultiplier(inputs.boosts or {})
  r.mult = mult

  -- XP needed per skill
  local needs, anyGoal = {}, false
  for skill, label in pairs(SKILL_LABEL) do
    local need = p._xpNeeded(inputs.current[skill], inputs.goal[skill], inputs.goalsAre)
    if need ~= nil then
      anyGoal = true
      if need == 0 then
        table.insert(r.notes, label .. ' goal already reached.')
      end
    end
    needs[skill] = need
  end
  r.needs = needs
  r.noGoals = not anyGoal
  if r.noGoals then return r end

  -- Per-kill XP (boosted); Constitution ratio matches the monster infobox
  local baseCxp = tonumber(monster.combatXp) or 0
  local conBase = math.floor(baseCxp * 3.3) / 10
  local cxp = baseCxp * mult
  local conPerKill = conBase * mult
  local slayPerKill, slayBase = 0, 0
  if inputs.onTask then
    -- slayer-only boosts (scrimshaws, codex) stack on top of the general multiplier
    local slayMult = 1 + (tonumber((inputs.boosts or {}).slayerExtra) or 0) / 100
    slayBase = (tonumber(monster.slayerXp) or 0) * slayMult
    slayPerKill = slayBase * mult
  end
  r.cxpPerKill, r.conPerKill, r.slayPerKill = cxp, conPerKill, slayPerKill
  r.baseCxpPerKill, r.baseConPerKill, r.baseSlayPerKill = baseCxp, conBase, slayBase

  -- Which skills receive XP; warn about orphaned goals
  local sets = p._buildStyles(inputs.trains, inputs.defenceStyle)
  local receiving = {}
  for _, st in ipairs(STYLES) do
    for _, s in ipairs(sets[st]) do receiving[s] = true end
  end
  for _, s in ipairs(COMBAT_SKILLS) do
    if needs[s] and needs[s] > 0 and not receiving[s] then
      table.insert(r.warnings, 'You have a ' .. SKILL_LABEL[s] .. ' goal, but ' ..
        SKILL_LABEL[s] .. ' is not receiving XP with the current training selections.')
    end
  end
  if needs.slayer and needs.slayer > 0 and not inputs.onTask then
    table.insert(r.warnings, 'You have a Slayer goal, but "On Slayer task" is not ' ..
      'ticked — Slayer XP only accrues on task.')
  end

  -- Kills per style
  for _, st in ipairs(STYLES) do
    local kills, binding, perSkill = p._styleKills(sets[st], needs, cxp)
    if kills > 0 then
      table.insert(r.styles, { style = st, skills = sets[st], kills = kills,
                               binding = binding, perSkillXp = perSkill })
      r.combatKills = r.combatKills + kills
    end
  end

  -- Constitution and Slayer accrue on every kill; extra kills if bottlenecked
  local extraCon, extraSlay = 0, 0
  if needs.constitution and needs.constitution > 0 and conPerKill > 0 then
    local shortfall = needs.constitution - r.combatKills * conPerKill
    if shortfall > 0 then extraCon = ceilSafe(shortfall / conPerKill) end
  end
  if needs.slayer and needs.slayer > 0 and slayPerKill > 0 then
    local shortfall = needs.slayer - r.combatKills * slayPerKill
    if shortfall > 0 then extraSlay = ceilSafe(shortfall / slayPerKill) end
  end
  r.extraKills = math.max(extraCon, extraSlay)
  if r.extraKills > 0 then
    if extraCon > 0 and extraSlay > 0 then
      r.extraFor = 'Constitution and Slayer'
    elseif extraCon > 0 then
      r.extraFor = 'Constitution'
    else
      r.extraFor = 'Slayer'
    end
  end
  r.totalKills = r.combatKills + r.extraKills
  return r
end

-- ===========================================================================
-- Rendering
-- ===========================================================================
local function commas(n)
  local s = tostring(math.floor(n + 0.5))
  local sign, digits = s:match('^(%-?)(%d+)$')
  digits = digits:reverse():gsub('(%d%d%d)', '%1,'):reverse():gsub('^,', '')
  return sign .. digits
end

local function fmt1(n)
  local rounded = math.floor(n * 10 + 0.5) / 10
  local int = math.floor(rounded)
  local frac = math.floor(rounded * 10 + 0.5) - int * 10
  return commas(int) .. '.' .. tostring(frac)
end

-- Renders the results: a goal sentence, then one table row per monster
-- version with its Slayer requirement (row red only when yours is too low),
-- per-kill XP broken down by skill (the selected style's skills — blank when
-- unchecked — Defence, Constitution, total combat XP, Slayer), and, when two
-- or more goals are set, a kills-per-individual-goal column group.
-- `results` is an array of { r = compute result, cb = combat level, slayReq = slayer level }.
function p._renderResults(inputs, results)
  local first = results[1].r
  if first.noGoals then
    return '<strong class="error">Set at least one goal to calculate kills.</strong>'
  end

  local out = {}
  local allDone = true
  for _, e in ipairs(results) do
    if e.r.totalKills > 0 then allDone = false end
  end

  if allDone then
    table.insert(out, "'''You need 0 kills.'''")
  else
    local sets = p._buildStyles(inputs.trains, inputs.defenceStyle)
    local needTotal = 0
    for _, st in ipairs(STYLES) do
      for _, s in ipairs(sets[st]) do
        needTotal = needTotal + (p._xpNeeded(inputs.current[s], inputs.goal[s], inputs.goalsAre) or 0)
      end
    end
    if needTotal > 0 then
      table.insert(out, "'''To reach your goals, " .. commas(needTotal) .. " XP is required.'''")
    end

    local slayerLvl = p._levelFromXp(inputs.current.slayer)

    -- XP-per-kill columns: the selected style's skills first, then Defence;
    -- a skill not receiving XP keeps its column but gets a blank cell.
    local style = inputs.style or 'Melee'
    local styleSkills
    if style == 'Magic' then styleSkills = { 'magic' }
    elseif style == 'Ranged' then styleSkills = { 'ranged' }
    elseif style == 'Necromancy' then styleSkills = { 'necromancy' }
    else styleSkills = { 'attack', 'strength' } end
    local skillCols = {}
    for _, s in ipairs(styleSkills) do table.insert(skillCols, s) end
    table.insert(skillCols, 'defence')
    local active = sets[style] or {}
    local receiving = {}
    for _, s in ipairs(active) do receiving[s] = true end

    local head = {}
    for _, s in ipairs(skillCols) do table.insert(head, SKILL_LABEL[s]) end
    table.insert(head, 'Constitution')
    table.insert(head, 'Total')
    table.insert(head, 'Slayer')

    -- Kills-per-goal columns: one per skill with a goal set, shown only when
    -- there are at least two (a single goal just duplicates the total).
    local goalCols = {}
    for _, s in ipairs(skillCols) do
      if receiving[s] and first.needs[s] then table.insert(goalCols, s) end
    end
    if first.needs.constitution then table.insert(goalCols, 'constitution') end
    if first.needs.slayer and inputs.onTask then table.insert(goalCols, 'slayer') end
    if #goalCols < 2 then goalCols = {} end

    -- per-kill XP that skill s receives from one kill of this row's monster
    local function perKillOf(r, s)
      if s == 'constitution' then return r.conPerKill end
      if s == 'slayer' then return r.slayPerKill end
      return receiving[s] and r.cxpPerKill / #active or 0
    end

    local h1 = '! rowspan="2" | Name !! rowspan="2" | Combat level !! rowspan="2" | Slayer req' ..
      ' !! colspan="' .. #head .. '" | XP per kill'
    if #goalCols > 0 then
      h1 = h1 .. ' !! colspan="' .. #goalCols .. '" | Kills to goal'
    end
    local h2 = {}
    for _, label in ipairs(head) do table.insert(h2, label) end
    for _, s in ipairs(goalCols) do table.insert(h2, SKILL_LABEL[s]) end

    table.insert(out, '{| class="wikitable' .. (#results > 1 and ' sortable' or '') .. '"')
    table.insert(out, h1 .. ' !! rowspan="2" | Kills needed')
    table.insert(out, '|-')
    table.insert(out, '! ' .. table.concat(h2, ' !! '))
    local anyRed = false
    for _, e in ipairs(results) do
      local r = e.r
      local label = r.monster.name or 'Unknown'
      if r.monster.version and r.monster.version ~= '' then
        label = label .. ' (' .. r.monster.version .. ')'
      end
      local cells = { '[[' .. (r.monster.page or r.monster.name) .. '|' .. label .. ']]',
                      tostring(e.cb or '?'), e.slayReq and tostring(e.slayReq) or '—' }
      for _, s in ipairs(skillCols) do
        table.insert(cells, receiving[s] and fmt1(r.cxpPerKill / #active) or '')
      end
      table.insert(cells, fmt1(r.conPerKill))
      table.insert(cells, fmt1(r.cxpPerKill))
      table.insert(cells, r.slayPerKill > 0 and fmt1(r.slayPerKill) or '')
      for _, s in ipairs(goalCols) do
        local pk = perKillOf(r, s)
        if pk > 0 then
          local need = r.needs[s] or 0
          local k = need > 0 and ceilSafe(need / pk) or 0
          table.insert(cells, 'data-sort-value="' .. k .. '" | ' .. commas(k))
        else
          table.insert(cells, '')
        end
      end
      table.insert(cells, 'data-sort-value="' .. r.totalKills .. '" | ' .. commas(r.totalKills))
      local meets = (not e.slayReq) or e.slayReq <= slayerLvl
      if not meets then anyRed = true end
      table.insert(out, meets and '|-' or '|- class="table-bg-red"')
      table.insert(out, '| ' .. table.concat(cells, ' || '))
    end
    table.insert(out, '|}')

    if anyRed then
      table.insert(out, "''Red rows require a higher Slayer level than your current level (" ..
        slayerLvl .. ").''")
    end
    if first.extraKills > 0 then
      table.insert(out, "''Includes " .. commas(first.extraKills) ..
        ' extra kills to finish the ' .. first.extraFor .. " goal.''")
    end
    if first.mult ~= 1 then
      table.insert(out, "''XP boost applied: +" .. fmt1((first.mult - 1) * 100) .. "%''")
    end
  end

  for _, w in ipairs(first.warnings) do
    table.insert(out, '<strong class="error">' .. w .. '</strong>')
  end
  for _, note in ipairs(first.notes) do
    table.insert(out, "''" .. note .. "''")
  end
  return table.concat(out, '\n\n')
end

-- ===========================================================================
-- Form argument parsing and wiki entry point (bucket/mw used ONLY below)
-- ===========================================================================
local function numArg(v)
  v = tostring(v or ''):gsub(',', '')
  return tonumber(v)
end

local function boolArg(v)
  return v == 'true'
end

function p._parseInputs(args)
  local current, goal = {}, {}
  for skill, label in pairs(SKILL_LABEL) do
    current[skill] = numArg(args['cur' .. label]) or 0
    goal[skill] = numArg(args['goal' .. label])
  end
  -- One style is fought at a time; melee subskills come from checkboxes,
  -- Defence share from defmode (Split with style / Only Defence / No Defence XP).
  local style = args.style or 'Melee'
  local defmode = args.defmode or 'Split with style'
  local defOnly = defmode == 'Only Defence'
  return {
    goalsAre = args.goalsare == 'XP' and 'XP' or 'Level',
    style = style,
    current = current,
    goal = goal,
    trains = {
      attack = style == 'Melee' and not defOnly and boolArg(args.trainAttack),
      strength = style == 'Melee' and not defOnly and boolArg(args.trainStrength),
      magic = style == 'Magic' and not defOnly,
      ranged = style == 'Ranged' and not defOnly,
      necromancy = style == 'Necromancy' and not defOnly,
    },
    defenceStyle = defmode == 'No Defence XP' and 'Not training' or style,
    onTask = boolArg(args.ontask),
    boosts = {
      avatar = numArg(args.avatar) or 0,
      incensePotency = numArg(args.incense) or 0,
      burn = numArg(args.burn) or 0,
      other = numArg(args.other) or 0,
      bonusXp = boolArg(args.bonusxp),
      cinder = boolArg(args.cinder),
      dxp = boolArg(args.dxp),
      slayerExtra = numArg(args.slayboost) or 0,
    },
  }
end

-- Smallest string that sorts after every string starting with s, for
-- prefix-range queries (bucket has no LIKE). nil when no such string exists.
function p._prefixUpper(s)
  local i = #s
  while i > 0 do
    local b = s:byte(i)
    if b < 255 then
      return s:sub(1, i - 1) .. string.char(b + 1)
    end
    i = i - 1
  end
  return nil
end

local function fetchMonsterRows(pageName)
  return bucket('infobox_monster')
    .select('name', 'version_anchor', 'combat_experience', 'slayer_experience',
            'combat_level', 'slayer_level')
    .where('page_name', pageName)
    .run()
end

-- All monsters whose page name starts with the given text; the wiki DB
-- collation makes this case-insensitive.
local function fetchMonstersByPrefix(prefix)
  local upper = p._prefixUpper(prefix)
  if not upper then return {} end
  return bucket('infobox_monster')
    .select('page_name', 'name', 'version_anchor', 'combat_experience',
            'slayer_experience', 'combat_level', 'slayer_level')
    .where('page_name', '>=', prefix)
    .where('page_name', '<', upper)
    .limit(60)
    .run()
end

-- Emits the jcConfig param line for the monster field: a combobox whose
-- dropdown lists every monster page with combat XP data, built live from the
-- bucket so it never goes stale. Names containing commas are omitted (commas
-- separate combobox options) — they stay reachable by typing, since main()
-- falls back to prefix search.
function p.monsterOptions(frame)
  local names, seen = {}, {}
  local off = 0
  repeat
    local batch = bucket('infobox_monster')
      .select('page_name')
      .where(bucket.Not({ 'combat_experience', bucket.Null() }))
      .limit(5000)
      .offset(off)
      .run()
    for _, row in ipairs(batch) do
      local pn = row.page_name
      if pn and not seen[pn] and not pn:find(',', 1, true) then
        seen[pn] = true
        table.insert(names, pn)
      end
    end
    off = off + 5000
  until #batch < 5000 or off >= 20000
  table.sort(names, function(a, b) return a:lower() < b:lower() end)
  return 'param = monster|Monster|Abyssal demon|combobox|' ..
    table.concat(names, ',') ..
    '||Suggestions are monsters only — partial names like "kalphite q" work too'
end

local MAX_MATCHES = 12

function p.main(frame)
  local args = frame.args
  local pageName = mw.text.trim(args.monster or '')
  if pageName == '' then
    return '<strong class="error">Enter a monster name.</strong>'
  end
  pageName = mw.getContentLanguage():ucfirst(pageName)

  -- Exact page first; otherwise treat the input as a name prefix so partial
  -- names like "kalphite q" or "abyssal" still find monsters.
  local note, usedPrefix
  local rows = fetchMonsterRows(pageName)
  if not rows or #rows == 0 then
    local prows = fetchMonstersByPrefix(pageName) or {}
    if #prows > 0 then
      usedPrefix = true
      local pages, seenPage = {}, {}
      for _, row in ipairs(prows) do
        local pn = row.page_name
        if pn and not seenPage[pn] then
          seenPage[pn] = true
          table.insert(pages, pn)
        end
      end
      table.sort(pages, function(a, b) return a:lower() < b:lower() end)
      rows = {}
      for i = 1, math.min(#pages, MAX_MATCHES) do
        for _, row in ipairs(prows) do
          if row.page_name == pages[i] then table.insert(rows, row) end
        end
      end
      if #pages > 1 then
        note = '\'\'No exact page match for "' .. pageName ..
          '" — showing monsters whose name starts with that'
        if #pages > MAX_MATCHES then
          note = note .. ' (first ' .. MAX_MATCHES .. ' of ' .. #pages ..
            ' — type more letters to narrow down)'
        end
        note = note .. ".''"
      end
    end
  end
  if not rows or #rows == 0 then
    local t = mw.title.new(pageName)
    if t and t.exists then
      return '<strong class="error">"' .. pageName ..
        '" is a wiki page, but not a monster — no combat data available.</strong>'
    end
    return '<strong class="error">No monster found matching "' .. pageName ..
      '" — try the first few letters of its name.</strong>'
  end

  local inputs = p._parseInputs(args)
  local results, seen = {}, {}
  for _, row in ipairs(rows) do
    local rowPage = row.page_name or pageName
    local key = rowPage .. '|' .. tostring(row.version_anchor or '') .. '|' ..
      tostring(row.combat_experience or '') .. '|' .. tostring(row.slayer_experience or '')
    local cxp = tonumber(row.combat_experience) or 0
    if cxp > 0 and not seen[key] then
      seen[key] = true
      table.insert(results, {
        r = p._compute(inputs, {
          -- prefix matches can span pages whose display names collide
          -- (e.g. Abyssal demon vs Abyssal demon (elite)) — label by page
          name = usedPrefix and rowPage or (row.name or rowPage),
          page = rowPage,
          version = row.version_anchor,
          combatXp = cxp,
          slayerXp = tonumber(row.slayer_experience) or 0,
        }),
        cb = tonumber(row.combat_level),
        slayReq = tonumber(row.slayer_level),
      })
    end
  end
  if #results == 0 then
    return "''" .. pageName ..
      " grants no combat experience — no kill estimate possible.''"
  end
  local out = p._renderResults(inputs, results)
  if note then out = note .. '\n\n' .. out end
  return out
end

return p
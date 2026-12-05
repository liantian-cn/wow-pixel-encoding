local addonName, addonTable    = ...

-- Lua 内置方法
local insert                   = table.insert
local random                   = math.random
local ipairs                   = ipairs

-- WoW API
local CreateFrame              = CreateFrame
local After                    = C_Timer.After
local IsSpellInSpellBook       = C_SpellBook.IsSpellInSpellBook
local GetSpellCooldownDuration = C_Spell.GetSpellCooldownDuration

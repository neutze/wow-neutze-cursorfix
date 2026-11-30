-- Neutze's Cursor Fix: brings the mouse cursor back when it is stuck or has vanished. It switches mouselook on and
-- straight off again one frame later, which makes the game take the mouse back (the "cursorfix" macro, Johannes).
--  * Key Bindings > AddOns > Neutze's Cursor Fix > "Fix cursor": no key is set, pick your own.
--  * By itself after every loading screen (on by default; /cursor auto to switch).
--  * /cursor: fix it now.
local PREFIX = "|cff66ccffNeutze's Cursor Fix|r: "

BINDING_HEADER_NEUTZECURSOR = "Neutze's Cursor Fix"
BINDING_NAME_NEUTZECURSOR_FIX = "Fix cursor"

local function DB()
  NeutzeCursorDB = NeutzeCursorDB or {}
  if NeutzeCursorDB.auto == nil then NeutzeCursorDB.auto = true end
  return NeutzeCursorDB
end

-- Not while a mouse button is held: that would end the camera turn you are doing.
function NeutzeCursor_Fix()
  if IsMouseButtonDown and IsMouseButtonDown() then return end
  MouselookStart()
  C_Timer.After(0, function() MouselookStop() end)
end

-- No clean-up of old macros or key bindings here: the one-time clean-up of the old "cursorfix" macro ran on one
-- account only, and an add-on others install must never delete their macros or unbind their keys (review, 2026-11-29).

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function()
  if DB().auto then C_Timer.After(0.5, NeutzeCursor_Fix) end
end)

-- A page below "Neutze's" in the options when Neutze's Core is installed (Cursor Fix itself does not need it).
local OpenPanel
if NeutzePantry and NeutzePantry.AddSubPage then
  local panel = CreateFrame("Frame")
  panel.name = "Neutze's Cursor Fix"
  panel:SetScript("OnShow", function(self)
    if self.made then return end
    self.made = true
    local t = self:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    t:SetPoint("TOPLEFT", 16, -16); t:SetText("Neutze's Cursor Fix")
    local s = self:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    s:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8); s:SetWidth(560); s:SetJustifyH("LEFT")
    s:SetText("Brings a stuck or vanished mouse cursor back. Type /cursor, or set a key in Key Bindings > AddOns > Neutze's Cursor Fix (no key is set for you).")
    local cb = CreateFrame("CheckButton", nil, self, "InterfaceOptionsCheckButtonTemplate")
    cb:SetPoint("TOPLEFT", s, "BOTTOMLEFT", -2, -10)
    local label = cb.Text or cb.text
    if label and label.SetText then label:SetText("Fix the cursor by itself after every loading screen") end
    cb:SetChecked(DB().auto)
    cb:SetScript("OnClick", function(b) DB().auto = b:GetChecked() and true or false end)
  end)
  OpenPanel = NeutzePantry.AddSubPage(panel)
end

SLASH_NEUTZECURSOR1 = "/cursor"
SlashCmdList.NEUTZECURSOR = function(msg)
  msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if msg == "auto" then
    local d = DB(); d.auto = not d.auto
    print(PREFIX .. "fix after loading screens " .. (d.auto and "on" or "off") .. ".")
  elseif msg == "options" and OpenPanel then
    OpenPanel()
  elseif msg == "help" then
    print(PREFIX .. "/cursor fixes the cursor now; /cursor auto switches the fix after loading screens ("
      .. (DB().auto and "on" or "off") .. "). Key: Key Bindings > AddOns > Neutze's Cursor Fix.")
  else
    NeutzeCursor_Fix()
  end
end

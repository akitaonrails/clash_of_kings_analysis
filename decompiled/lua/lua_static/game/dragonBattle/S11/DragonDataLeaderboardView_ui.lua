----------------------------
-- Author: Elex
-- Date: 2023-11-30 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local DragonDataLeaderboardView_ui = class("DragonDataLeaderboardView_ui")

--#ui propertys


--#function
function DragonDataLeaderboardView_ui:create(owner, viewType, paramTable)
	local ret = DragonDataLeaderboardView_ui.new()
	CustomUtility:LoadUi("DragonDataLeaderboardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonDataLeaderboardView_ui:initLang()
end

function DragonDataLeaderboardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonDataLeaderboardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonDataLeaderboardView_ui


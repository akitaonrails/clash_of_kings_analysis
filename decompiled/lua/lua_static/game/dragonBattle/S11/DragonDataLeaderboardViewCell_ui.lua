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
local DragonDataLeaderboardViewCell_ui = class("DragonDataLeaderboardViewCell_ui")

--#ui propertys


--#function
function DragonDataLeaderboardViewCell_ui:create(owner, viewType, paramTable)
	local ret = DragonDataLeaderboardViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonDataLeaderboardViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonDataLeaderboardViewCell_ui:initLang()
end

function DragonDataLeaderboardViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonDataLeaderboardViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonDataLeaderboardViewCell_ui


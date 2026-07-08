----------------------------
-- Author: Elex
-- Date: 2020-03-16 Monday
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
local FightDeathVoteListCell_ui = class("FightDeathVoteListCell_ui")

--#ui propertys


--#function
function FightDeathVoteListCell_ui:create(owner, viewType, paramTable)
	local ret = FightDeathVoteListCell_ui.new()
	CustomUtility:LoadUi("FightDeathVoteListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FightDeathVoteListCell_ui:initLang()
end

function FightDeathVoteListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FightDeathVoteListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FightDeathVoteListCell_ui


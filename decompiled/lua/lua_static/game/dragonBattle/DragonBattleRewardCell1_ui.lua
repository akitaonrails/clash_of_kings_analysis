----------------------------
-- Author: Elex
-- Date: 2024-11-08 Friday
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
local DragonBattleRewardCell1_ui = class("DragonBattleRewardCell1_ui")

--#ui propertys


--#function
function DragonBattleRewardCell1_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleRewardCell1_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleRewardCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleRewardCell1_ui:initLang()
	MarqueeSmoker:setText(self.m_lbTime3, "10200375")
	MarqueeSmoker:setText(self.m_nameLabel2, "140780")
end

function DragonBattleRewardCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleRewardCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleRewardCell1_ui


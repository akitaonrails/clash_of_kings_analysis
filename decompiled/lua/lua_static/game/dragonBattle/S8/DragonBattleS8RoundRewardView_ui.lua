----------------------------
-- Author: Elex
-- Date: 2021-11-12 Friday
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
local DragonBattleS8RoundRewardView_ui = class("DragonBattleS8RoundRewardView_ui")

--#ui propertys


--#function
function DragonBattleS8RoundRewardView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8RoundRewardView_ui.new()
	CustomUtility:LoadUi("DragonBattleS8RoundRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8RoundRewardView_ui:initLang()
	LabelSmoker:setText(self.m_lblDes, "52139113")
	LabelSmoker:setText(self.m_titleTxt, "10200569")
end

function DragonBattleS8RoundRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8RoundRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS8RoundRewardView_ui


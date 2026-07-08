----------------------------
-- Author: Elex
-- Date: 2024-11-04 Monday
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
local DragonBattleS12TeamPlayerRankViewCell_ui = class("DragonBattleS12TeamPlayerRankViewCell_ui")

--#ui propertys


--#function
function DragonBattleS12TeamPlayerRankViewCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS12TeamPlayerRankViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS12TeamPlayerRankViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS12TeamPlayerRankViewCell_ui:initLang()
	MarqueeSmoker:setText(self.m_nameTxt, "52665910")
end

function DragonBattleS12TeamPlayerRankViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS12TeamPlayerRankViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS12TeamPlayerRankViewCell_ui


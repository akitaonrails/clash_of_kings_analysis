----------------------------
-- Author: Elex
-- Date: 2025-12-02 Tuesday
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
local AbyssWarBattleMop_ui = class("AbyssWarBattleMop_ui")

--#ui propertys


--#function
function AbyssWarBattleMop_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarBattleMop_ui.new()
	CustomUtility:DoRes(777, true)
	CustomUtility:LoadUi("AbyssWarBattleMop.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarBattleMop_ui:initLang()
	LabelSmoker:setText(self.m_pLabelReward, "52793120")
	LabelSmoker:setText(self.m_pLabelTTF8, "52793124")
	LabelSmoker:setText(self.m_pLabelTTF9, "52793125")
	LabelSmoker:setText(self.m_pLabelTips, "52793126")
end

function AbyssWarBattleMop_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarBattleMop_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarBattleMop_ui


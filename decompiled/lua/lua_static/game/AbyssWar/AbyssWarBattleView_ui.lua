----------------------------
-- Author: Elex
-- Date: 2025-12-11 Thursday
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
local AbyssWarBattleView_ui = class("AbyssWarBattleView_ui")

--#ui propertys


--#function
function AbyssWarBattleView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarBattleView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("AbyssWarBattleView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarBattleView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF16, "682065")
	ButtonSmoker:setText(self.m_btnBack, "682655")
end

function AbyssWarBattleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarBattleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarBattleView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return AbyssWarBattleView_ui


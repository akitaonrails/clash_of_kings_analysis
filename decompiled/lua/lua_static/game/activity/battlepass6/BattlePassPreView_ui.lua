----------------------------
-- Author: Elex
-- Date: 2019-08-27 Tuesday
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
local BattlePassPreView_ui = class("BattlePassPreView_ui")

--#ui propertys


--#function
function BattlePassPreView_ui:create(owner, viewType, paramTable)
	local ret = BattlePassPreView_ui.new()
	CustomUtility:LoadUi("BattlePassPreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassPreView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "138572")
end

function BattlePassPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassPreView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return BattlePassPreView_ui


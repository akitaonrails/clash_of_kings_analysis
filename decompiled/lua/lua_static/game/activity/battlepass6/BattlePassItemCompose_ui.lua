----------------------------
-- Author: Elex
-- Date: 2025-02-11 Tuesday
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
local BattlePassItemCompose_ui = class("BattlePassItemCompose_ui")

--#ui propertys


--#function
function BattlePassItemCompose_ui:create(owner, viewType, paramTable)
	local ret = BattlePassItemCompose_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattlePassItemCompose.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassItemCompose_ui:initLang()
	LabelSmoker:setText(self.m_lbBtn1, "119028")
	LabelSmoker:setText(self.m_lbBtn, "119028")
end

function BattlePassItemCompose_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassItemCompose_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassItemCompose_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function BattlePassItemCompose_ui:onClickComposeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickComposeBtn", pSender, event)
end

return BattlePassItemCompose_ui


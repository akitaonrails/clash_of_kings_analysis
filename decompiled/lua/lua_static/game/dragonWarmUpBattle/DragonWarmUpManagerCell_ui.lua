----------------------------
-- Author: Elex
-- Date: 2019-05-30 Thursday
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
local DragonWarmUpManagerCell_ui = class("DragonWarmUpManagerCell_ui")

--#ui propertys


--#function
function DragonWarmUpManagerCell_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmUpManagerCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("DragonWarmUpManagerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWarmUpManagerCell_ui:initLang()
	ButtonSmoker:setText(self.m_battleBtn, "140049")
	ButtonSmoker:setText(self.m_cancelBtn, "140050")
end

function DragonWarmUpManagerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmUpManagerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWarmUpManagerCell_ui:onClickBatlle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBatlle", pSender, event)
end

function DragonWarmUpManagerCell_ui:onCancelBatlle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelBatlle", pSender, event)
end

return DragonWarmUpManagerCell_ui


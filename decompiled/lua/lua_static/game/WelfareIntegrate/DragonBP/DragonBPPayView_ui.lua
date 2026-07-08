----------------------------
-- Author: Elex
-- Date: 2025-04-14 Monday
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
local DragonBPPayView_ui = class("DragonBPPayView_ui")

--#ui propertys


--#function
function DragonBPPayView_ui:create(owner, viewType, paramTable)
	local ret = DragonBPPayView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBPPayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBPPayView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "664015")
	LabelSmoker:setText(self.m_pLabelTTF54, "102148")
end

function DragonBPPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBPPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBPPayView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function DragonBPPayView_ui:onClickBtnVip1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip1", pSender, event)
end

return DragonBPPayView_ui


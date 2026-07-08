----------------------------
-- Author: Elex
-- Date: 2023-07-25 Tuesday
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
local PVEChooseArmyTypeView_ui = class("PVEChooseArmyTypeView_ui")

--#ui propertys


--#function
function PVEChooseArmyTypeView_ui:create(owner, viewType, paramTable)
	local ret = PVEChooseArmyTypeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEChooseArmyTypeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEChooseArmyTypeView_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle1, "52630197")
	LabelSmoker:setText(self.m_lblTitle2, "52527258")
	LabelSmoker:setText(self.m_lblTitle3, "52226952")
	ButtonSmoker:setText(self.m_btnConfirm, "110031")
end

function PVEChooseArmyTypeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEChooseArmyTypeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEChooseArmyTypeView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function PVEChooseArmyTypeView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return PVEChooseArmyTypeView_ui


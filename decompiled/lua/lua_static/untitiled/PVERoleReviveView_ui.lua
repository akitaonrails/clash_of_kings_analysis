----------------------------
-- Author: Elex
-- Date: 2023-08-01 Tuesday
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
local PVERoleReviveView_ui = class("PVERoleReviveView_ui")

--#ui propertys


--#function
function PVERoleReviveView_ui:create(owner, viewType, paramTable)
	local ret = PVERoleReviveView_ui.new()
	CustomUtility:LoadUi("PVERoleReviveView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVERoleReviveView_ui:initLang()
	LabelSmoker:setText(self.m_lbDesc1, "52630467")
	LabelSmoker:setText(self.m_lbDesc2, "52630468")
	ButtonSmoker:setText(self.m_btnRevive1, "52630469")
	ButtonSmoker:setText(self.m_btnRevive2, "52630470")
	ButtonSmoker:setText(self.m_btnRevive3, "52630474")
	ButtonSmoker:setText(self.m_btnConfirm, "380109")
end

function PVERoleReviveView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVERoleReviveView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVERoleReviveView_ui:onClickBtnRevive1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRevive1", pSender, event)
end

function PVERoleReviveView_ui:onClickBtnRevive2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRevive2", pSender, event)
end

function PVERoleReviveView_ui:onClickBtnSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSend", pSender, event)
end

function PVERoleReviveView_ui:onClickBtnRevive3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRevive3", pSender, event)
end

function PVERoleReviveView_ui:onClickBtnConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnConfirm", pSender, event)
end

return PVERoleReviveView_ui


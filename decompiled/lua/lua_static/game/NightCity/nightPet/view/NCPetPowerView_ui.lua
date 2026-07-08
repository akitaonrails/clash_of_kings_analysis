----------------------------
-- Author: Elex
-- Date: 2026-03-30 Monday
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
local NCPetPowerView_ui = class("NCPetPowerView_ui")

--#ui propertys


--#function
function NCPetPowerView_ui:create(owner, viewType, paramTable)
	local ret = NCPetPowerView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetPowerView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetPowerView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "6000041")
	LabelSmoker:setText(self.m_lblEmpty, "52237450")
	ButtonSmoker:setText(self.m_btnOK, "9400630")
end

function NCPetPowerView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetPowerView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetPowerView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NCPetPowerView_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function NCPetPowerView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function NCPetPowerView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

return NCPetPowerView_ui


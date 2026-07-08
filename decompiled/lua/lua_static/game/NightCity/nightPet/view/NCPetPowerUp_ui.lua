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
local NCPetPowerUp_ui = class("NCPetPowerUp_ui")

--#ui propertys


--#function
function NCPetPowerUp_ui:create(owner, viewType, paramTable)
	local ret = NCPetPowerUp_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetPowerUp.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetPowerUp_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "6000041")
	ButtonSmoker:setText(self.m_btnOK, "9400630")
end

function NCPetPowerUp_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetPowerUp_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetPowerUp_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NCPetPowerUp_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

return NCPetPowerUp_ui


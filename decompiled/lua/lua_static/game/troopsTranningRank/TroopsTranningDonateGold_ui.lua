----------------------------
-- Author: Elex
-- Date: 2021-07-26 Monday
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
local TroopsTranningDonateGold_ui = class("TroopsTranningDonateGold_ui")

--#ui propertys


--#function
function TroopsTranningDonateGold_ui:create(owner, viewType, paramTable)
	local ret = TroopsTranningDonateGold_ui.new()
	CustomUtility:LoadUi("TroopsTranningDonateGold.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TroopsTranningDonateGold_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "52145744")
	ButtonSmoker:setText(self.m_btnCancel, "111732")
	ButtonSmoker:setText(self.m_btnDonate, "52052011")
end

function TroopsTranningDonateGold_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TroopsTranningDonateGold_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TroopsTranningDonateGold_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TroopsTranningDonateGold_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function TroopsTranningDonateGold_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function TroopsTranningDonateGold_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

return TroopsTranningDonateGold_ui


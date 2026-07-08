----------------------------
-- Author: Elex
-- Date: 2025-10-25 Saturday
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
local HolyLandBPView_ui = class("HolyLandBPView_ui")

--#ui propertys


--#function
function HolyLandBPView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandBPView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandBPView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandBPView_ui:initLang()
end

function HolyLandBPView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandBPView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandBPView_ui:onBtnHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnHelpClick", pSender, event)
end

function HolyLandBPView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function HolyLandBPView_ui:onBtnGiftBoxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGiftBoxClick", pSender, event)
end

function HolyLandBPView_ui:onBtnRechargeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRechargeClick", pSender, event)
end

function HolyLandBPView_ui:onBtnTab1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab1Click", pSender, event)
end

function HolyLandBPView_ui:onBtnDailyTaskClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnDailyTaskClicked", pSender, event)
end

function HolyLandBPView_ui:onBtnTab2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab2Click", pSender, event)
end

function HolyLandBPView_ui:onBtnGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetAllClick", pSender, event)
end

return HolyLandBPView_ui


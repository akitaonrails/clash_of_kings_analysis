----------------------------
-- Author: Elex
-- Date: 2026-06-30 Tuesday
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
local Anniversary12BPView_ui = class("Anniversary12BPView_ui")

--#ui propertys


--#function
function Anniversary12BPView_ui:create(owner, viewType, paramTable)
	local ret = Anniversary12BPView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("Anniversary12BPView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary12BPView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTime, "133106")
	LabelSmoker:setText(self.m_pLabelTTF7, "52661112")
	ButtonSmoker:setText(self.m_btnGetAll, "101313")
end

function Anniversary12BPView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary12BPView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary12BPView_ui:onBtnHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnHelpClick", pSender, event)
end

function Anniversary12BPView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function Anniversary12BPView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function Anniversary12BPView_ui:onBtnGiftBoxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGiftBoxClick", pSender, event)
end

function Anniversary12BPView_ui:onBtnRechargeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRechargeClick", pSender, event)
end

function Anniversary12BPView_ui:onBtnTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTabClick", pSender, event)
end

function Anniversary12BPView_ui:onBtnTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTabClick", pSender, event)
end

function Anniversary12BPView_ui:onBtnGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetAllClick", pSender, event)
end

return Anniversary12BPView_ui


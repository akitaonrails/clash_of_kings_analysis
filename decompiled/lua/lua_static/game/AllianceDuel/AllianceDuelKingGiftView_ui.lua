----------------------------
-- Author: Elex
-- Date: 2019-12-19 Thursday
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
local AllianceDuelKingGiftView_ui = class("AllianceDuelKingGiftView_ui")

--#ui propertys


--#function
function AllianceDuelKingGiftView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelKingGiftView_ui.new()
	CustomUtility:LoadUi("AllianceDuelKingGiftView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelKingGiftView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "623909")
	ButtonSmoker:setText(self.m_btnRecord, "623948")
	ButtonSmoker:setText(self.m_btnRule, "108730")
end

function AllianceDuelKingGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelKingGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelKingGiftView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceDuelKingGiftView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceDuelKingGiftView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function AllianceDuelKingGiftView_ui:onClickRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecord", pSender, event)
end

function AllianceDuelKingGiftView_ui:onClickRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRule", pSender, event)
end

return AllianceDuelKingGiftView_ui


----------------------------
-- Author: Elex
-- Date: 2025-06-27 Friday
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
local Anniversary11BPCell_ui = class("Anniversary11BPCell_ui")

--#ui propertys


--#function
function Anniversary11BPCell_ui:create(owner, viewType, paramTable)
	local ret = Anniversary11BPCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Anniversary11BPCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary11BPCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
	LabelSmoker:setText(self.m_pLabelTTF51, "164236")
	LabelSmoker:setText(self.m_pLabelTTF52, "164236")
	LabelSmoker:setText(self.m_pLabelTTF53, "164236")
end

function Anniversary11BPCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary11BPCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary11BPCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function Anniversary11BPCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function Anniversary11BPCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function Anniversary11BPCell_ui:onControlButton60(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton60", pSender, event)
end

function Anniversary11BPCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function Anniversary11BPCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function Anniversary11BPCell_ui:onControlButton60(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton60", pSender, event)
end

function Anniversary11BPCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function Anniversary11BPCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function Anniversary11BPCell_ui:onControlButton60(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton60", pSender, event)
end

return Anniversary11BPCell_ui


----------------------------
-- Author: Elex
-- Date: 2024-05-16 Thursday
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
local sky2024BPCell_ui = class("sky2024BPCell_ui")

--#ui propertys


--#function
function sky2024BPCell_ui:create(owner, viewType, paramTable)
	local ret = sky2024BPCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("sky2024BP.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function sky2024BPCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
	LabelSmoker:setText(self.m_pLabelTTF45, "164234")
	LabelSmoker:setText(self.m_pLabelTTF51, "164236")
	LabelSmoker:setText(self.m_pLabelTTF46, "164234")
	LabelSmoker:setText(self.m_pLabelTTF52, "164236")
	LabelSmoker:setText(self.m_pLabelTTF47, "164234")
	LabelSmoker:setText(self.m_pLabelTTF53, "164236")
	LabelSmoker:setText(self.m_pLabelTTF47, "164234")
end

function sky2024BPCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function sky2024BPCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function sky2024BPCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function sky2024BPCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function sky2024BPCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function sky2024BPCell_ui:onControlButton60(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton60", pSender, event)
end

function sky2024BPCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function sky2024BPCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function sky2024BPCell_ui:onControlButton60(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton60", pSender, event)
end

function sky2024BPCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function sky2024BPCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function sky2024BPCell_ui:onControlButton60(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton60", pSender, event)
end

return sky2024BPCell_ui


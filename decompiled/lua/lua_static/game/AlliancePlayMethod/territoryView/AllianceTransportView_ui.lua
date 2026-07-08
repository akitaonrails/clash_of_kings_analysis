----------------------------
-- Author: Elex
-- Date: 2023-07-10 Monday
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
local AllianceTransportView_ui = class("AllianceTransportView_ui")

--#ui propertys


--#function
function AllianceTransportView_ui:create(owner, viewType, paramTable)
	local ret = AllianceTransportView_ui.new()
	CustomUtility:LoadUi("AllianceTransportView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceTransportView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF3, "672234")
	ButtonSmoker:setText(self.m_pageBtn1, "672235")
	ButtonSmoker:setText(self.m_pageBtn2, "672236")
end

function AllianceTransportView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceTransportView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceTransportView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function AllianceTransportView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function AllianceTransportView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function AllianceTransportView_ui:onButtonTile(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonTile", pSender, event)
end

return AllianceTransportView_ui


----------------------------
-- Author: Elex
-- Date: 2025-06-13 Friday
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
local Anniversary11BoxInfoView_ui = class("Anniversary11BoxInfoView_ui")

--#ui propertys


--#function
function Anniversary11BoxInfoView_ui:create(owner, viewType, paramTable)
	local ret = Anniversary11BoxInfoView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("Anniversary11BoxInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary11BoxInfoView_ui:initLang()
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function Anniversary11BoxInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary11BoxInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary11BoxInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function Anniversary11BoxInfoView_ui:onOkClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkClick", pSender, event)
end

return Anniversary11BoxInfoView_ui


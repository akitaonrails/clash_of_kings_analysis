----------------------------
-- Author: Elex
-- Date: 2025-07-31 Thursday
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
local ActivityPreviewTips_ui = class("ActivityPreviewTips_ui")

--#ui propertys


--#function
function ActivityPreviewTips_ui:create(owner, viewType, paramTable)
	local ret = ActivityPreviewTips_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityPreviewTips.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityPreviewTips_ui:initLang()
	LabelSmoker:setText(self.m_ruleLabel, "52525637")
	ButtonSmoker:setText(self.m_btnOK, "101313")
end

function ActivityPreviewTips_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityPreviewTips_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityPreviewTips_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function ActivityPreviewTips_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function ActivityPreviewTips_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return ActivityPreviewTips_ui


----------------------------
-- Author: Elex
-- Date: 2024-07-14 Sunday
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
local SkyInnerCityUiNode_ui = class("SkyInnerCityUiNode_ui")

--#ui propertys


--#function
function SkyInnerCityUiNode_ui:create(owner, viewType, paramTable)
	local ret = SkyInnerCityUiNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyInnerCityUiNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyInnerCityUiNode_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "672596")
	LabelSmoker:setText(self.m_titleTxt1, "672596")
end

function SkyInnerCityUiNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyInnerCityUiNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyInnerCityUiNode_ui:onClickIntro(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickIntro", pSender, event)
end

function SkyInnerCityUiNode_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SkyInnerCityUiNode_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function SkyInnerCityUiNode_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SkyInnerCityUiNode_ui:onclickbtn11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onclickbtn11", pSender, event)
end

function SkyInnerCityUiNode_ui:onBtnClickTech(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickTech", pSender, event)
end

function SkyInnerCityUiNode_ui:onBtnClickBag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickBag", pSender, event)
end

function SkyInnerCityUiNode_ui:onBtnClickTrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickTrade", pSender, event)
end

return SkyInnerCityUiNode_ui


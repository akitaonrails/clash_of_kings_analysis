----------------------------
-- Author: Elex
-- Date: 2018-08-14 Tuesday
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
local FourthAnniversaryShareView_ui = class("FourthAnniversaryShareView_ui")

--#ui propertys


--#function
function FourthAnniversaryShareView_ui:create(owner, viewType, paramTable)
	local ret = FourthAnniversaryShareView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("FourthAnniversaryShareView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FourthAnniversaryShareView_ui:initLang()
	LabelSmoker:setText(self.m_popupTitleName, "107098")
end

function FourthAnniversaryShareView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FourthAnniversaryShareView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FourthAnniversaryShareView_ui:onFbClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFbClick", pSender, event)
end

function FourthAnniversaryShareView_ui:onWeixinChatClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWeixinChatClick", pSender, event)
end

function FourthAnniversaryShareView_ui:onWeixinClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWeixinClick", pSender, event)
end

function FourthAnniversaryShareView_ui:onWeiboClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWeiboClick", pSender, event)
end

function FourthAnniversaryShareView_ui:onVKClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onVKClick", pSender, event)
end

function FourthAnniversaryShareView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

return FourthAnniversaryShareView_ui


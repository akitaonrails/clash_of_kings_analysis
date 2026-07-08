----------------------------
-- Author: Elex
-- Date: 2025-10-27 Monday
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
local HolyLandSearchViewNew_ui = class("HolyLandSearchViewNew_ui")

--#ui propertys


--#function
function HolyLandSearchViewNew_ui:create(owner, viewType, paramTable)
	local ret = HolyLandSearchViewNew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandSearchViewNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandSearchViewNew_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function HolyLandSearchViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandSearchViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandSearchViewNew_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HolyLandSearchViewNew_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function HolyLandSearchViewNew_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

function HolyLandSearchViewNew_ui:onControlButton45(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton45", pSender, event)
end

function HolyLandSearchViewNew_ui:onControlButton65(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton65", pSender, event)
end

function HolyLandSearchViewNew_ui:onControlButton66(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton66", pSender, event)
end

function HolyLandSearchViewNew_ui:onMenuClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMenuClick", pSender, event)
end

function HolyLandSearchViewNew_ui:onControlButton67(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton67", pSender, event)
end

function HolyLandSearchViewNew_ui:onSearchSureClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchSureClick", pSender, event)
end

function HolyLandSearchViewNew_ui:onControlButton68(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton68", pSender, event)
end

function HolyLandSearchViewNew_ui:onSearchClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchClick", pSender, event)
end

return HolyLandSearchViewNew_ui


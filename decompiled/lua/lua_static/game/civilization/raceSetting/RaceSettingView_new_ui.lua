----------------------------
-- Author: Elex
-- Date: 2017-07-27 16:45:48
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
local RaceSettingView_new_ui = class("RaceSettingView_new_ui")

--#ui propertys


--#function
function RaceSettingView_new_ui:create(owner, viewType)
	local ret = RaceSettingView_new_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("RaceSettingView_new.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RaceSettingView_new_ui:initLang()
end

function RaceSettingView_new_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RaceSettingView_new_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RaceSettingView_new_ui:onLeftButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftButtonClick", pSender, event)
end

function RaceSettingView_new_ui:onRightButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightButtonClick", pSender, event)
end

function RaceSettingView_new_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function RaceSettingView_new_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

function RaceSettingView_new_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return RaceSettingView_new_ui


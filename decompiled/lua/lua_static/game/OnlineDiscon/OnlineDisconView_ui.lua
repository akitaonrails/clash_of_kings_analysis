----------------------------
-- Author: Elex
-- Date: 2024-06-03 Monday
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
local OnlineDisconView_ui = class("OnlineDisconView_ui")

--#ui propertys


--#function
function OnlineDisconView_ui:create(owner, viewType, paramTable)
	local ret = OnlineDisconView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OnlineDisconView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OnlineDisconView_ui:initLang()
end

function OnlineDisconView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OnlineDisconView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OnlineDisconView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function OnlineDisconView_ui:onButtonTalk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonTalk", pSender, event)
end

function OnlineDisconView_ui:onButtonMusic(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonMusic", pSender, event)
end

return OnlineDisconView_ui


----------------------------
-- Author: Elex
-- Date: 2017-04-27 10:58:54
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
local DragonExploreView_ui = class("DragonExploreView_ui")

--#ui propertys


--#function
function DragonExploreView_ui:create(owner, viewType)
	local ret = DragonExploreView_ui.new()
	CustomUtility:LoadUi("DragonExploreView_lua.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonExploreView_ui:initLang()
end

function DragonExploreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonExploreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonExploreView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function DragonExploreView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function DragonExploreView_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function DragonExploreView_ui:onClickBtn4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn4", pSender, event)
end

function DragonExploreView_ui:onClickCallback(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCallback", pSender, event)
end

function DragonExploreView_ui:onClickRightBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRightBack", pSender, event)
end

function DragonExploreView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function DragonExploreView_ui:onClickRestart(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRestart", pSender, event)
end

return DragonExploreView_ui


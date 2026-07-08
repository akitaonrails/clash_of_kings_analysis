----------------------------
-- Author: Elex
-- Date: 2017-07-26 17:40:24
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
local EggRhexisView_ui = class("EggRhexisView_ui")

--#ui propertys


--#function
function EggRhexisView_ui:create(owner, viewType)
	local ret = EggRhexisView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("EggRhexisView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EggRhexisView_ui:initLang()
end

function EggRhexisView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EggRhexisView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EggRhexisView_ui:onGoldButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoldButton", pSender, event)
end

function EggRhexisView_ui:onRefreshButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRefreshButtonClick", pSender, event)
end

function EggRhexisView_ui:onRankListButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankListButtonClick", pSender, event)
end

function EggRhexisView_ui:onRankSmashingAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankSmashingAllClick", pSender, event)
end

return EggRhexisView_ui


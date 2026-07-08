----------------------------
-- Author: Elex
-- Date: 2019-07-02 Tuesday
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
local FavorabilityTaskView_ui = class("FavorabilityTaskView_ui")

--#ui propertys


--#function
function FavorabilityTaskView_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityTaskView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("FavorabilityTaskView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FavorabilityTaskView_ui:initLang()
end

function FavorabilityTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavorabilityTaskView_ui:onClickNext(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNext", pSender, event)
end

function FavorabilityTaskView_ui:onClickCost(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCost", pSender, event)
end

function FavorabilityTaskView_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return FavorabilityTaskView_ui


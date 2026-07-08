----------------------------
-- Author: Elex
-- Date: 2025-06-03 Tuesday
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
local PropRecyclingSelectView_ui = class("PropRecyclingSelectView_ui")

--#ui propertys


--#function
function PropRecyclingSelectView_ui:create(owner, viewType, paramTable)
	local ret = PropRecyclingSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PropRecyclingSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecyclingSelectView_ui:initLang()
end

function PropRecyclingSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecyclingSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecyclingSelectView_ui:onClickBtnMax(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMax", pSender, event)
end

function PropRecyclingSelectView_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function PropRecyclingSelectView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function PropRecyclingSelectView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return PropRecyclingSelectView_ui


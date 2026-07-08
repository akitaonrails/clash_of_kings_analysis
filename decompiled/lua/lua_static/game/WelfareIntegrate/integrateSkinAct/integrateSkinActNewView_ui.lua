----------------------------
-- Author: Elex
-- Date: 2025-04-15 Tuesday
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
local integrateSkinActNewView_ui = class("integrateSkinActNewView_ui")

--#ui propertys


--#function
function integrateSkinActNewView_ui:create(owner, viewType, paramTable)
	local ret = integrateSkinActNewView_ui.new()
	CustomUtility:LoadUi("integrateSkinActNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateSkinActNewView_ui:initLang()
end

function integrateSkinActNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateSkinActNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateSkinActNewView_ui:onClickHall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHall", pSender, event)
end

function integrateSkinActNewView_ui:onClickExcahnge(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExcahnge", pSender, event)
end

function integrateSkinActNewView_ui:onRateHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRateHelp", pSender, event)
end

return integrateSkinActNewView_ui


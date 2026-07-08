----------------------------
-- Author: Elex
-- Date: 2025-04-16 Wednesday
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
local integrateSkinActNewView1_ui = class("integrateSkinActNewView1_ui")

--#ui propertys


--#function
function integrateSkinActNewView1_ui:create(owner, viewType, paramTable)
	local ret = integrateSkinActNewView1_ui.new()
	CustomUtility:LoadUi("integrateSkinActNewView1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateSkinActNewView1_ui:initLang()
end

function integrateSkinActNewView1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateSkinActNewView1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateSkinActNewView1_ui:onClickHall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHall", pSender, event)
end

function integrateSkinActNewView1_ui:(pSender, event)
	ButtonSmoker:forwardFunction(self, "", pSender, event)
end

function integrateSkinActNewView1_ui:onRateHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRateHelp", pSender, event)
end

return integrateSkinActNewView1_ui


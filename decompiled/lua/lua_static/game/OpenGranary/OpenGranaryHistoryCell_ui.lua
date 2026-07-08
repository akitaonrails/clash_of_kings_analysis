----------------------------
-- Author: Elex
-- Date: 2020-01-15 Wednesday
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
local OpenGranaryHistoryCell_ui = class("OpenGranaryHistoryCell_ui")

--#ui propertys


--#function
function OpenGranaryHistoryCell_ui:create(owner, viewType, paramTable)
	local ret = OpenGranaryHistoryCell_ui.new()
	CustomUtility:LoadUi("OpenGranaryHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OpenGranaryHistoryCell_ui:initLang()
end

function OpenGranaryHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OpenGranaryHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OpenGranaryHistoryCell_ui


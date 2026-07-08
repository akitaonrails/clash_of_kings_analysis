----------------------------
-- Author: Elex
-- Date: 2018-11-13 Tuesday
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
local KingReturnLevelCell_ui = class("KingReturnLevelCell_ui")

--#ui propertys


--#function
function KingReturnLevelCell_ui:create(owner, viewType, paramTable)
	local ret = KingReturnLevelCell_ui.new()
	CustomUtility:LoadUi("KingReturnLevelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnLevelCell_ui:initLang()
end

function KingReturnLevelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnLevelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnLevelCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

return KingReturnLevelCell_ui


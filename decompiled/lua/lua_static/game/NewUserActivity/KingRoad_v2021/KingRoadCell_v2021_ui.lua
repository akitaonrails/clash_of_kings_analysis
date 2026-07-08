----------------------------
-- Author: Elex
-- Date: 2021-09-18 Saturday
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
local KingRoadCell_v2021_ui = class("KingRoadCell_v2021_ui")

--#ui propertys


--#function
function KingRoadCell_v2021_ui:create(owner, viewType, paramTable)
	local ret = KingRoadCell_v2021_ui.new()
	CustomUtility:LoadUi("KingRoadCell_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingRoadCell_v2021_ui:initLang()
end

function KingRoadCell_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingRoadCell_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingRoadCell_v2021_ui:onClickCellBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCellBtn", pSender, event)
end

return KingRoadCell_v2021_ui


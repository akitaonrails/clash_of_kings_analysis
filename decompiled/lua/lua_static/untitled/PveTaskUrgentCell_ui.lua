----------------------------
-- Author: Elex
-- Date: 2023-12-22 Friday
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
local PveTaskUrgentCell_ui = class("PveTaskUrgentCell_ui")

--#ui propertys


--#function
function PveTaskUrgentCell_ui:create(owner, viewType, paramTable)
	local ret = PveTaskUrgentCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("PveTaskUrgentCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveTaskUrgentCell_ui:initLang()
end

function PveTaskUrgentCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveTaskUrgentCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveTaskUrgentCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return PveTaskUrgentCell_ui


----------------------------
-- Author: Elex
-- Date: 2019-02-20 Wednesday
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
local TacticalDepLvUpCell_ui = class("TacticalDepLvUpCell_ui")

--#ui propertys


--#function
function TacticalDepLvUpCell_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepLvUpCell_ui.new()
	CustomUtility:LoadUi("TacticalDepLvUpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TacticalDepLvUpCell_ui:initLang()
end

function TacticalDepLvUpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepLvUpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepLvUpCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return TacticalDepLvUpCell_ui


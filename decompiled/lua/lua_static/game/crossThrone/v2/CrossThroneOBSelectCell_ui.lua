----------------------------
-- Author: Elex
-- Date: 2021-08-19 Thursday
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
local CrossThroneOBSelectCell_ui = class("CrossThroneOBSelectCell_ui")

--#ui propertys


--#function
function CrossThroneOBSelectCell_ui:create(owner, viewType, paramTable)
	local ret = CrossThroneOBSelectCell_ui.new()
	CustomUtility:LoadUi("CrossThroneOBSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrossThroneOBSelectCell_ui:initLang()
end

function CrossThroneOBSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrossThroneOBSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrossThroneOBSelectCell_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function CrossThroneOBSelectCell_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

return CrossThroneOBSelectCell_ui


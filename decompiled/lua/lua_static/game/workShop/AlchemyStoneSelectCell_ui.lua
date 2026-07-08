----------------------------
-- Author: Elex
-- Date: 2019-08-08 Thursday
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
local AlchemyStoneSelectCell_ui = class("AlchemyStoneSelectCell_ui")

--#ui propertys


--#function
function AlchemyStoneSelectCell_ui:create(owner, viewType, paramTable)
	local ret = AlchemyStoneSelectCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("AlchemyStoneSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyStoneSelectCell_ui:initLang()
end

function AlchemyStoneSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyStoneSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyStoneSelectCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return AlchemyStoneSelectCell_ui


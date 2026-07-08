----------------------------
-- Author: Elex
-- Date: 2020-06-09 Tuesday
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
local FTMainTotalProsSCell_ui = class("FTMainTotalProsSCell_ui")

--#ui propertys


--#function
function FTMainTotalProsSCell_ui:create(owner, viewType, paramTable)
	local ret = FTMainTotalProsSCell_ui.new()
	CustomUtility:LoadUi("FTMainTotalProsScell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTMainTotalProsSCell_ui:initLang()
end

function FTMainTotalProsSCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTMainTotalProsSCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTMainTotalProsSCell_ui:onClickWhere(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWhere", pSender, event)
end

return FTMainTotalProsSCell_ui


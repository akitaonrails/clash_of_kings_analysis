----------------------------
-- Author: Elex
-- Date: 2019-06-26 Wednesday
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
local AllyApplyCell_ui = class("AllyApplyCell_ui")

--#ui propertys


--#function
function AllyApplyCell_ui:create(owner, viewType, paramTable)
	local ret = AllyApplyCell_ui.new()
	CustomUtility:LoadUi("AllyApplyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllyApplyCell_ui:initLang()
end

function AllyApplyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllyApplyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllyApplyCell_ui:onClickView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickView", pSender, event)
end

return AllyApplyCell_ui


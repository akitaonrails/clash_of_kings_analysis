----------------------------
-- Author: Elex
-- Date: 2018-12-21 Friday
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
local CivFortress2ResCell_ui = class("CivFortress2ResCell_ui")

--#ui propertys


--#function
function CivFortress2ResCell_ui:create(owner, viewType, paramTable)
	local ret = CivFortress2ResCell_ui.new()
	CustomUtility:LoadUi("CivFortress2ResCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortress2ResCell_ui:initLang()
end

function CivFortress2ResCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortress2ResCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortress2ResCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

return CivFortress2ResCell_ui


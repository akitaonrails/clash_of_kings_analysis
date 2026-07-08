----------------------------
-- Author: Elex
-- Date: 2017-07-21 Friday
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
local CivilizationCell_ui = class("CivilizationCell_ui")

--#ui propertys


--#function
function CivilizationCell_ui:create(owner, viewType)
	local ret = CivilizationCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("CivilizationCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationCell_ui:initLang()
end

function CivilizationCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationCell_ui:onClickBuffMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuffMore", pSender, event)
end

function CivilizationCell_ui:onGetMorePresClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetMorePresClick", pSender, event)
end

function CivilizationCell_ui:onChangeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeButtonClick", pSender, event)
end

return CivilizationCell_ui


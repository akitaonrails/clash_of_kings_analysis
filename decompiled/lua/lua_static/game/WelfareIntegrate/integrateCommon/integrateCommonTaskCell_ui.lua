----------------------------
-- Author: Elex
-- Date: 2019-05-30 Thursday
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
local integrateCommonTaskCell_ui = class("integrateCommonTaskCell_ui")

--#ui propertys


--#function
function integrateCommonTaskCell_ui:create(owner, viewType, paramTable)
	local ret = integrateCommonTaskCell_ui.new()
	CustomUtility:LoadUi("integrateCommonTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateCommonTaskCell_ui:initLang()
end

function integrateCommonTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateCommonTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateCommonTaskCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function integrateCommonTaskCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

return integrateCommonTaskCell_ui


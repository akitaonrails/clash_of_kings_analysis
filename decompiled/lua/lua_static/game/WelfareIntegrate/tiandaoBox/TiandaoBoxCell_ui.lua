----------------------------
-- Author: Elex
-- Date: 2019-12-05 Thursday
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
local TiandaoBoxCell_ui = class("TiandaoBoxCell_ui")

--#ui propertys


--#function
function TiandaoBoxCell_ui:create(owner, viewType, paramTable)
	local ret = TiandaoBoxCell_ui.new()
	CustomUtility:LoadUi("TiandaoBoxCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TiandaoBoxCell_ui:initLang()
end

function TiandaoBoxCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TiandaoBoxCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TiandaoBoxCell_ui:onClickGotoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoBtn", pSender, event)
end

function TiandaoBoxCell_ui:onClickGetBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBtn", pSender, event)
end

return TiandaoBoxCell_ui


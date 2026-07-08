----------------------------
-- Author: Elex
-- Date: 2019-04-18 Thursday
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
local AllianceResourceCell_ui = class("AllianceResourceCell_ui")

--#ui propertys


--#function
function AllianceResourceCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceResourceCell_ui.new()
	CustomUtility:DoRes(504, true)
	CustomUtility:LoadUi("AllianceResourceCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceResourceCell_ui:initLang()
end

function AllianceResourceCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceResourceCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceResourceCell_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return AllianceResourceCell_ui


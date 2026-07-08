----------------------------
-- Author: Elex
-- Date: 2018-02-26 Monday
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
local KingReturnConsumeCell_ui = class("KingReturnConsumeCell_ui")

--#ui propertys


--#function
function KingReturnConsumeCell_ui:create(owner, viewType)
	local ret = KingReturnConsumeCell_ui.new()
	CustomUtility:LoadUi("KingReturnConsumeCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnConsumeCell_ui:initLang()
end

function KingReturnConsumeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnConsumeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnConsumeCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

return KingReturnConsumeCell_ui


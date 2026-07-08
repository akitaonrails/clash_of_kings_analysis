----------------------------
-- Author: Elex
-- Date: 2019-03-23 Saturday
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
local KingReturnLoginCell_ui = class("KingReturnLoginCell_ui")

--#ui propertys


--#function
function KingReturnLoginCell_ui:create(owner, viewType, paramTable)
	local ret = KingReturnLoginCell_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingReturnLoginCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnLoginCell_ui:initLang()
end

function KingReturnLoginCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnLoginCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnLoginCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

return KingReturnLoginCell_ui


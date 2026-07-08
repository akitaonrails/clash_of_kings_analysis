----------------------------
-- Author: Elex
-- Date: 2018-11-01 Thursday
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
local CrossThronePointCell_ui = class("CrossThronePointCell_ui")

--#ui propertys


--#function
function CrossThronePointCell_ui:create(owner, viewType, paramTable)
	local ret = CrossThronePointCell_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("KingOfAllServerPointCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrossThronePointCell_ui:initLang()
end

function CrossThronePointCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrossThronePointCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrossThronePointCell_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

return CrossThronePointCell_ui


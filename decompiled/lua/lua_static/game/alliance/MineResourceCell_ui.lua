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
local MineResourceCell_ui = class("MineResourceCell_ui")

--#ui propertys


--#function
function MineResourceCell_ui:create(owner, viewType, paramTable)
	local ret = MineResourceCell_ui.new()
	CustomUtility:LoadUi("MineResourceCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MineResourceCell_ui:initLang()
end

function MineResourceCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MineResourceCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MineResourceCell_ui:onClickUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUse", pSender, event)
end

function MineResourceCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return MineResourceCell_ui


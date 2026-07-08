----------------------------
-- Author: Elex
-- Date: 2019-04-15 Monday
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
local MagicBookJumpCell_ui = class("MagicBookJumpCell_ui")

--#ui propertys


--#function
function MagicBookJumpCell_ui:create(owner, viewType, paramTable)
	local ret = MagicBookJumpCell_ui.new()
	CustomUtility:LoadUi("MagicBookJumpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicBookJumpCell_ui:initLang()
end

function MagicBookJumpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicBookJumpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicBookJumpCell_ui:onJumpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onJumpBtnClick", pSender, event)
end

return MagicBookJumpCell_ui


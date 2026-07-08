----------------------------
-- Author: Elex
-- Date: 2022-11-20 Sunday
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
local CarnivalPictureBookRewardNode_ui = class("CarnivalPictureBookRewardNode_ui")

--#ui propertys


--#function
function CarnivalPictureBookRewardNode_ui:create(owner, viewType, paramTable)
	local ret = CarnivalPictureBookRewardNode_ui.new()
	CustomUtility:LoadUi("CarnivalPictureBookRewardNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CarnivalPictureBookRewardNode_ui:initLang()
end

function CarnivalPictureBookRewardNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CarnivalPictureBookRewardNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CarnivalPictureBookRewardNode_ui


----------------------------
-- Author: Elex
-- Date: 2019-10-24 Thursday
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
local GodGiftChooseNode_ui = class("GodGiftChooseNode_ui")

--#ui propertys


--#function
function GodGiftChooseNode_ui:create(owner, viewType, paramTable)
	local ret = GodGiftChooseNode_ui.new()
	CustomUtility:LoadUi("GodGiftChooseNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GodGiftChooseNode_ui:initLang()
end

function GodGiftChooseNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GodGiftChooseNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GodGiftChooseNode_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

return GodGiftChooseNode_ui


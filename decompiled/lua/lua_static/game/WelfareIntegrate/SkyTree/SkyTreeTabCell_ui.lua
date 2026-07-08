----------------------------
-- Author: Elex
-- Date: 2024-04-11 Thursday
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
local SkyTreeTabCell_ui = class("SkyTreeTabCell_ui")

--#ui propertys


--#function
function SkyTreeTabCell_ui:create(owner, viewType, paramTable)
	local ret = SkyTreeTabCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyTreeTabCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyTreeTabCell_ui:initLang()
end

function SkyTreeTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyTreeTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyTreeTabCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return SkyTreeTabCell_ui


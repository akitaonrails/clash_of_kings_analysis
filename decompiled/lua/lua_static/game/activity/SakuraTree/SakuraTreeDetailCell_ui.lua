----------------------------
-- Author: Elex
-- Date: 2019-03-01 Friday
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
local SakuraTreeDetailCell_ui = class("SakuraTreeDetailCell_ui")

--#ui propertys


--#function
function SakuraTreeDetailCell_ui:create(owner, viewType, paramTable)
	local ret = SakuraTreeDetailCell_ui.new()
	CustomUtility:LoadUi("SakuraTreeDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SakuraTreeDetailCell_ui:initLang()
end

function SakuraTreeDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SakuraTreeDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SakuraTreeDetailCell_ui


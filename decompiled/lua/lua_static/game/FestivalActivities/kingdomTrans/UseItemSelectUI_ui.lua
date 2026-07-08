----------------------------
-- Author: Elex
-- Date: 2021-07-13 Tuesday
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
local UseItemSelectUI_ui = class("UseItemSelectUI_ui")

--#ui propertys


--#function
function UseItemSelectUI_ui:create(owner, viewType, paramTable)
	local ret = UseItemSelectUI_ui.new()
	CustomUtility:LoadUi("UseItemSelectUI.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function UseItemSelectUI_ui:initLang()
end

function UseItemSelectUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function UseItemSelectUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function UseItemSelectUI_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function UseItemSelectUI_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function UseItemSelectUI_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function UseItemSelectUI_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

return UseItemSelectUI_ui


----------------------------
-- Author: Elex
-- Date: 2024-04-07 Sunday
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
local SkyTreeUseItemSelectUI_ui = class("SkyTreeUseItemSelectUI_ui")

--#ui propertys


--#function
function SkyTreeUseItemSelectUI_ui:create(owner, viewType, paramTable)
	local ret = SkyTreeUseItemSelectUI_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyTreeUseItemSelectUI.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyTreeUseItemSelectUI_ui:initLang()
end

function SkyTreeUseItemSelectUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyTreeUseItemSelectUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyTreeUseItemSelectUI_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function SkyTreeUseItemSelectUI_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function SkyTreeUseItemSelectUI_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function SkyTreeUseItemSelectUI_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

return SkyTreeUseItemSelectUI_ui


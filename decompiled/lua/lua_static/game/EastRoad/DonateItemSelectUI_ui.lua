----------------------------
-- Author: Elex
-- Date: 2021-06-23 Wednesday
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
local DonateItemSelectUI_ui = class("DonateItemSelectUI_ui")

--#ui propertys


--#function
function DonateItemSelectUI_ui:create(owner, viewType, paramTable)
	local ret = DonateItemSelectUI_ui.new()
	CustomUtility:LoadUi("DonateItemSelectUI.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DonateItemSelectUI_ui:initLang()
end

function DonateItemSelectUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DonateItemSelectUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DonateItemSelectUI_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function DonateItemSelectUI_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function DonateItemSelectUI_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function DonateItemSelectUI_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

return DonateItemSelectUI_ui


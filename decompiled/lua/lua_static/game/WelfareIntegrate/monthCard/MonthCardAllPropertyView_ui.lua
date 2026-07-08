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
local MonthCardAllPropertyView_ui = class("MonthCardAllPropertyView_ui")

--#ui propertys


--#function
function MonthCardAllPropertyView_ui:create(owner, viewType, paramTable)
	local ret = MonthCardAllPropertyView_ui.new()
	CustomUtility:LoadUi("MonthCardAllPropertyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonthCardAllPropertyView_ui:initLang()
end

function MonthCardAllPropertyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthCardAllPropertyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonthCardAllPropertyView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function MonthCardAllPropertyView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return MonthCardAllPropertyView_ui


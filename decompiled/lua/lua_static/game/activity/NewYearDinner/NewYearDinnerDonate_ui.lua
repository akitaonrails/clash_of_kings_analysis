----------------------------
-- Author: Elex
-- Date: 2024-12-31 Tuesday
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
local NewYearDinnerDonate_ui = class("NewYearDinnerDonate_ui")

--#ui propertys


--#function
function NewYearDinnerDonate_ui:create(owner, viewType, paramTable)
	local ret = NewYearDinnerDonate_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewYearDinnerDonate.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewYearDinnerDonate_ui:initLang()
end

function NewYearDinnerDonate_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewYearDinnerDonate_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewYearDinnerDonate_ui:onClickMain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMain", pSender, event)
end

function NewYearDinnerDonate_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function NewYearDinnerDonate_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

return NewYearDinnerDonate_ui


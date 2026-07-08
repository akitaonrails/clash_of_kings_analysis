----------------------------
-- Author: Elex
-- Date: 2024-05-10 Friday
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
local SBFChangeCampName_ui = class("SBFChangeCampName_ui")

--#ui propertys


--#function
function SBFChangeCampName_ui:create(owner, viewType, paramTable)
	local ret = SBFChangeCampName_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFChangeCampName.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFChangeCampName_ui:initLang()
end

function SBFChangeCampName_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFChangeCampName_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFChangeCampName_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function SBFChangeCampName_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

return SBFChangeCampName_ui


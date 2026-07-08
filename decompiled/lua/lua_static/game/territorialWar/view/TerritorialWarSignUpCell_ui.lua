----------------------------
-- Author: Elex
-- Date: 2023-05-15 Monday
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
local TerritorialWarSignUpCell_ui = class("TerritorialWarSignUpCell_ui")

--#ui propertys


--#function
function TerritorialWarSignUpCell_ui:create(owner, viewType, paramTable)
	local ret = TerritorialWarSignUpCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarSignUpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritorialWarSignUpCell_ui:initLang()
end

function TerritorialWarSignUpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritorialWarSignUpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritorialWarSignUpCell_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

return TerritorialWarSignUpCell_ui


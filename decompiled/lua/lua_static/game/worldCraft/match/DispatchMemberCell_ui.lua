----------------------------
-- Author: Elex
-- Date: 2020-08-04 Tuesday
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
local DispatchMemberCell_ui = class("DispatchMemberCell_ui")

--#ui propertys


--#function
function DispatchMemberCell_ui:create(owner, viewType, paramTable)
	local ret = DispatchMemberCell_ui.new()
	CustomUtility:DoRes(307, true)
	CustomUtility:LoadUi("WorldCraftMemberCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DispatchMemberCell_ui:initLang()
end

function DispatchMemberCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DispatchMemberCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DispatchMemberCell_ui:onClickDispatch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDispatch", pSender, event)
end

return DispatchMemberCell_ui


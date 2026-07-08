----------------------------
-- Author: Elex
-- Date: 2020-07-13 Monday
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
local MyTeamCell_ui = class("MyTeamCell_ui")

--#ui propertys


--#function
function MyTeamCell_ui:create(owner, viewType, paramTable)
	local ret = MyTeamCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:LoadUi("WorldCraftMyTeamCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MyTeamCell_ui:initLang()
	ButtonSmoker:setText(self.m_expireBtn, "45000319")
end

function MyTeamCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MyTeamCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MyTeamCell_ui:onClickExpire(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExpire", pSender, event)
end

return MyTeamCell_ui


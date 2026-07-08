----------------------------
-- Author: Elex
-- Date: 2024-01-11 Thursday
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
local AvatarDuoBaoDrawMallViewNew_ui = class("AvatarDuoBaoDrawMallViewNew_ui")

--#ui propertys


--#function
function AvatarDuoBaoDrawMallViewNew_ui:create(owner, viewType, paramTable)
	local ret = AvatarDuoBaoDrawMallViewNew_ui.new()
	CustomUtility:LoadUi("AvatarDuoBaoDrawMallViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AvatarDuoBaoDrawMallViewNew_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "176823")
end

function AvatarDuoBaoDrawMallViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AvatarDuoBaoDrawMallViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AvatarDuoBaoDrawMallViewNew_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function AvatarDuoBaoDrawMallViewNew_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

function AvatarDuoBaoDrawMallViewNew_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function AvatarDuoBaoDrawMallViewNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.avatar.AvatarDuoBaoDrawMallCell", 1, 5, "AvatarDuoBaoDrawMallCell")
end

function AvatarDuoBaoDrawMallViewNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AvatarDuoBaoDrawMallViewNew_ui

